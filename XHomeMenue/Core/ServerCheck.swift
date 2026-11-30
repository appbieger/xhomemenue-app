import Foundation

/// Checks that an address answers and is Home Assistant.
struct ServerCheck: @unchecked Sendable { // Metatypes are immutable.
    var trust = CertificateTrust()
    var timeout: TimeInterval = 10
    /// Lets tests answer requests without a network.
    var protocolClasses: [AnyClass]?

    /// Returns the address to use: the given one, or its HTTPS version if the server redirects there.
    func run(_ address: ServerAddress) async throws(ConnectionError) -> ServerAddress {
        let delegate = Delegate(trust: trust)
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = timeout
        configuration.timeoutIntervalForResource = timeout
        if let protocolClasses { configuration.protocolClasses = protocolClasses }
        let session = URLSession(configuration: configuration, delegate: delegate, delegateQueue: nil)
        defer { session.finishTasksAndInvalidate() }
        do {
            let (data, response) = try await session.data(from: address.url(path: "/manifest.json"))
            if let target = delegate.foreignRedirect { throw ConnectionError.redirected(target) }
            try Self.validateManifest(data, status: (response as? HTTPURLResponse)?.statusCode ?? 0)
            let final = try response.url.map { try ServerAddress($0.absoluteString) } ?? address

            // Not every version offers this endpoint, so only a clear answer counts.
            if let (data, response) = try? await session.data(from: final.url(path: "/api/onboarding")),
               (response as? HTTPURLResponse)?.statusCode == 200, Self.isOnboardingOpen(data) {
                throw ConnectionError.onboardingNotFinished
            }
            return final
        } catch {
            if let issue = delegate.issue { throw .certificate(issue) }
            throw ConnectionError(error)
        }
    }

    static func validateManifest(_ data: Data, status: Int) throws {
        if status == 502 || status == 503 { throw ConnectionError.starting }
        struct Manifest: Decodable { let name: String }
        guard status == 200, let manifest = try? JSONDecoder().decode(Manifest.self, from: data),
              manifest.name == "Home Assistant"
        else { throw ConnectionError.notHomeAssistant }
    }

    static func isOnboardingOpen(_ data: Data) -> Bool {
        struct Step: Decodable { let step: String; let done: Bool }
        let steps = (try? JSONDecoder().decode([Step].self, from: data)) ?? []
        return steps.contains { $0.step == "user" && !$0.done }
    }

    /// Only a switch from HTTP to HTTPS on the same host is followed without asking.
    static func followsRedirect(from source: URL, to target: URL) -> Bool {
        guard source.host()?.lowercased() == target.host()?.lowercased() else { return false }
        return target.scheme == "https" || (source.scheme == target.scheme && source.port == target.port)
    }

    private final class Delegate: NSObject, URLSessionTaskDelegate, @unchecked Sendable {
        private let trust: CertificateTrust
        private let lock = NSLock()
        private var _issue: CertificateIssue?
        private var _foreignRedirect: URL?

        var issue: CertificateIssue? { lock.withLock { _issue } }
        var foreignRedirect: URL? { lock.withLock { _foreignRedirect } }

        init(trust: CertificateTrust) {
            self.trust = trust
        }

        func urlSession(_ session: URLSession, task: URLSessionTask, didReceive challenge: URLAuthenticationChallenge)
            async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
            let (disposition, credential, issue) = trust.answer(challenge)
            if let issue { lock.withLock { _issue = issue } }
            return (disposition, credential)
        }

        func urlSession(_ session: URLSession, task: URLSessionTask,
                        willPerformHTTPRedirection response: HTTPURLResponse, newRequest request: URLRequest)
            async -> URLRequest? {
            guard let source = response.url, let target = request.url else { return nil }
            if ServerCheck.followsRedirect(from: source, to: target) { return request }
            lock.withLock { _foreignRedirect = target }
            return nil
        }
    }
}
