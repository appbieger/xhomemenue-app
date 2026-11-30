import Foundation

/// What can go wrong while the dashboard is in use (ADR 0013).
enum RuntimeError: Equatable, Sendable {
    case signInExpired
    case unreachable(ConnectionError)
    case blank
    case crashed
    case unexpectedPage
    case certificate(CertificateIssue)

    enum Action: Sendable { case signIn, retry, reload, openSettings, reviewCertificate }

    init(_ error: ConnectionError) {
        switch error {
        case .certificate(let issue): self = .certificate(issue)
        case .notHomeAssistant, .redirected: self = .unexpectedPage
        default: self = .unreachable(error)
        }
    }

    var action: Action {
        switch self {
        case .signInExpired: .signIn
        case .unreachable(let error): error.isTemporary ? .retry : .openSettings
        case .blank, .crashed: .reload
        case .unexpectedPage: .openSettings
        case .certificate: .reviewCertificate
        }
    }

    var message: String {
        switch self {
        case .signInExpired: String(localized: "runtime.signInExpired")
        case .unreachable(let error): String(localized: "runtime.unreachable") + " " + error.message
        case .blank: String(localized: "runtime.blank")
        case .crashed: String(localized: "runtime.crashed")
        case .unexpectedPage: String(localized: "runtime.unexpectedPage")
        case .certificate(let issue): issue.message
        }
    }
}

/// What kind of page the web view shows.
enum PageKind: Equatable {
    case dashboard, signIn, foreign

    init(_ url: URL, server: ServerAddress) {
        if !server.isSameServer(as: url) {
            self = .foreign
        } else if url.path().hasPrefix("/auth/") {
            self = .signIn
        } else {
            self = .dashboard
        }
    }

    /// Whether the back and forward buttons may lead to a page: not to the sign-in page, and not to another server,
    /// such as the internal address after a switch to the external one.
    static func isNavigable(_ url: URL?, server: ServerAddress?) -> Bool {
        guard let url, let server else { return false }
        return PageKind(url, server: server) == .dashboard
    }
}
