import Foundation

enum ConnectionKind: Sendable {
    case local, external, demo
}

/// Chooses between the internal and external address (ADRs 0005, 0019).
enum AddressSwitch {
    typealias Check = @Sendable (ServerAddress) async throws(ConnectionError) -> ServerAddress

    /// Internal if it answers, otherwise external. Throws the error the user can act on.
    /// - Parameter isHome: `false` never contacts the internal address, `nil` means no home network is defined.
    static func choose(
        internal internalServer: ServerAddress?, external: ServerAddress?, isHome: Bool? = nil, check: Check
    ) async throws(ConnectionError) -> (address: ServerAddress, kind: ConnectionKind) {
        if isHome == false, internalServer != nil, external == nil { throw .notAtHome }
        guard let internalServer, isHome != false else {
            guard let external else { throw .invalidAddress }
            return (try await check(external), .external)
        }
        do {
            return (try await check(internalServer), .local)
        } catch {
            // A certificate problem needs a decision by the user, also when the external address would work.
            if case .certificate = error { throw error }
            guard let external else { throw error }
            return (try await check(external), .external)
        }
    }
}
