import Foundation

/// Everything that can go wrong while connecting, each with its own message (ADR 0012).
enum ConnectionError: Error, Equatable, Sendable {
    case invalidAddress
    case hostNotFound
    case noAnswer
    case offline
    case localNetworkDenied
    /// Outside the home network, without an external address (ADR 0019).
    case notAtHome
    case insecureConnection
    case notHomeAssistant
    case starting
    case onboardingNotFinished
    case redirected(URL)
    case certificate(CertificateIssue)

    init(_ error: any Error) {
        switch error {
        case let error as ConnectionError:
            self = error
        case let error as URLError:
            switch error.code {
            case .badURL, .unsupportedURL:
                self = .invalidAddress
            case .cannotFindHost, .dnsLookupFailed:
                self = .hostNotFound
            case .notConnectedToInternet, .dataNotAllowed:
                // The only public hint that macOS blocks local network access.
                let details = String(describing: (error as NSError).userInfo)
                self = details.contains("Local network prohibited") ? .localNetworkDenied : .offline
            case .appTransportSecurityRequiresSecureConnection:
                self = .insecureConnection
            case .badServerResponse, .cannotParseResponse, .cannotDecodeContentData:
                self = .notHomeAssistant
            default:
                self = .noAnswer
            }
        default:
            self = .noAnswer
        }
    }

    /// Whether trying again later can help without any change by the user.
    var isTemporary: Bool {
        switch self {
        case .noAnswer, .offline, .starting, .hostNotFound: true
        default: false
        }
    }

    var message: String {
        switch self {
        case .invalidAddress: String(localized: "error.invalidAddress")
        case .hostNotFound: String(localized: "error.hostNotFound")
        case .noAnswer: String(localized: "error.noAnswer")
        case .offline: String(localized: "error.offline")
        case .localNetworkDenied: String(localized: "error.localNetworkDenied")
        case .notAtHome: String(localized: "error.notAtHome")
        case .insecureConnection: String(localized: "error.insecureConnection")
        case .notHomeAssistant: String(localized: "error.notHomeAssistant")
        case .starting: String(localized: "error.starting")
        case .onboardingNotFinished: String(localized: "error.onboardingNotFinished")
        case .redirected(let url): String(localized: "error.redirected \(url.host() ?? url.absoluteString)")
        case .certificate(let issue): issue.message
        }
    }
}
