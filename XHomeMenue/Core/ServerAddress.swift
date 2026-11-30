import Foundation

/// A Home Assistant address, reduced to scheme, host, and port.
struct ServerAddress: Hashable, Sendable {
    let url: URL

    var host: String { url.host() ?? "" }
    var port: Int { url.port ?? (url.scheme == "https" ? 443 : 80) }

    /// Normalizes what the user typed (ADR 0012).
    init(_ input: String) throws {
        var text = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if !text.contains("://") { text = "http://" + text }
        guard let parts = URLComponents(string: text, encodingInvalidCharacters: false),
              let scheme = parts.scheme?.lowercased(), ["http", "https"].contains(scheme),
              let host = parts.host?.lowercased(), Self.isValid(host: host),
              parts.port.map({ (1...65535).contains($0) }) ?? true
        else { throw ConnectionError.invalidAddress }

        var result = URLComponents()
        result.scheme = scheme
        result.host = host
        result.port = parts.port
        guard let url = result.url else { throw ConnectionError.invalidAddress }
        self.url = url
    }

    /// The same path under this address.
    func url(path: String) -> URL {
        URL(string: path, relativeTo: url)?.absoluteURL ?? url
    }

    func isSameServer(as other: URL) -> Bool {
        guard let other = try? ServerAddress(other.absoluteString) else { return false }
        return host == other.host && port == other.port
    }

    /// Whether the address looks like one that only works at home.
    var isLocal: Bool {
        let host = host
        if host.contains(":") {
            return ["fc", "fd", "fe8"].contains { host.trimmingPrefix("[").hasPrefix($0) }
        }
        let parts = host.split(separator: ".")
        let bytes = parts.compactMap { UInt8($0) }
        if parts.count == 4, bytes.count == 4 {
            return bytes[0] == 10 || bytes[0] == 127 || (bytes[0] == 172 && (16...31).contains(bytes[1]))
                || (bytes[0] == 192 && bytes[1] == 168) || (bytes[0] == 169 && bytes[1] == 254)
        }
        return parts.count == 1
            || ["local", "lan", "home", "internal", "box"].contains { parts.last == $0 }
            || host.hasSuffix(".home.arpa")
    }

    private static func isValid(host: String) -> Bool {
        if host.hasPrefix("[") {
            return host.hasSuffix("]") && host.dropFirst().dropLast().contains(":")
        }
        return host.wholeMatch(of: /[a-z0-9_]([a-z0-9_.-]*[a-z0-9_])?\.?/) != nil
    }
}
