import CryptoKit
import Foundation
import Security

struct CertificateIssue: Error, Equatable, Sendable {
    enum Problem: Sendable { case untrusted, expired, hostMismatch, changed }

    let problem: Problem
    let host: String
    let port: Int
    let subject: String
    let validFrom: Date?
    let validUntil: Date?
    let fingerprint: String

    var message: String {
        switch problem {
        case .untrusted: String(localized: "error.certificate.untrusted")
        case .expired: String(localized: "error.certificate.expired")
        case .hostMismatch: String(localized: "error.certificate.hostMismatch")
        case .changed: String(localized: "error.certificate.changed")
        }
    }
}

/// Fingerprints the user trusts, one per host and port (ADR 0012).
struct CertificateTrust: @unchecked Sendable { // UserDefaults is thread-safe.
    private static let key = "trustedCertificates"
    private let defaults: UserDefaults

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
    }

    /// Trusted fingerprints by `host:port`.
    var fingerprints: [String: String] {
        defaults.dictionary(forKey: Self.key) as? [String: String] ?? [:]
    }

    func trust(_ issue: CertificateIssue) {
        var all = fingerprints
        all[Self.name(issue.host, issue.port)] = issue.fingerprint
        defaults.set(all, forKey: Self.key)
    }

    func remove(_ name: String) {
        var all = fingerprints
        all[name] = nil
        defaults.set(all, forKey: Self.key)
    }

    /// Returns `nil` if the certificate is accepted. Accepts a certificate the system doesn't trust only if its
    /// fingerprint is the one stored for exactly this host and port.
    func evaluate(_ trust: SecTrust, host: String, port: Int) -> CertificateIssue? {
        var error: CFError?
        let isTrusted = SecTrustEvaluateWithError(trust, &error)
        guard let certificate = (SecTrustCopyCertificateChain(trust) as? [SecCertificate])?.first else {
            return CertificateIssue(
                problem: .untrusted, host: host, port: port, subject: "", validFrom: nil, validUntil: nil,
                fingerprint: "")
        }
        let fingerprint = Self.fingerprint(of: certificate)
        let problem: CertificateIssue.Problem
        if let stored = fingerprints[Self.name(host, port)] {
            if stored == fingerprint { return nil }
            problem = .changed
        } else if isTrusted {
            return nil
        } else {
            problem = Self.problem(for: error)
        }
        return CertificateIssue(
            problem: problem, host: host, port: port,
            subject: SecCertificateCopySubjectSummary(certificate) as String? ?? "",
            validFrom: Self.date(kSecOIDX509V1ValidityNotBefore, in: certificate),
            validUntil: Self.date(kSecOIDX509V1ValidityNotAfter, in: certificate),
            fingerprint: fingerprint)
    }

    /// Answers a TLS challenge of `URLSession` or `WKWebView`.
    func answer(_ challenge: URLAuthenticationChallenge)
        -> (URLSession.AuthChallengeDisposition, URLCredential?, CertificateIssue?) {
        let space = challenge.protectionSpace
        guard space.authenticationMethod == NSURLAuthenticationMethodServerTrust, let trust = space.serverTrust else {
            return (.performDefaultHandling, nil, nil)
        }
        if let issue = evaluate(trust, host: space.host, port: space.port) {
            return (.cancelAuthenticationChallenge, nil, issue)
        }
        return (.useCredential, URLCredential(trust: trust), nil)
    }

    static func fingerprint(of certificate: SecCertificate) -> String {
        SHA256.hash(data: SecCertificateCopyData(certificate) as Data)
            .map { String(format: "%02X", $0) }
            .joined(separator: ":")
    }

    private static func name(_ host: String, _ port: Int) -> String {
        "\(host.lowercased()):\(port)"
    }

    private static func problem(for error: CFError?) -> CertificateIssue.Problem {
        switch error.map({ OSStatus(CFErrorGetCode($0)) }) {
        case errSecCertificateExpired: .expired
        case errSecHostNameMismatch: .hostMismatch
        default: .untrusted
        }
    }

    private static func date(_ oid: CFString, in certificate: SecCertificate) -> Date? {
        let values = SecCertificateCopyValues(certificate, [oid] as CFArray, nil) as? [CFString: [CFString: Any]]
        guard let seconds = values?[oid]?[kSecPropertyKeyValue] as? Double else { return nil }
        return Date(timeIntervalSinceReferenceDate: seconds)
    }
}
