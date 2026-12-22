import Foundation
import Testing
@testable import XHomeMenue

struct ConnectionTests {
    @Test(arguments: [
        (URLError.Code.badURL, ConnectionError.invalidAddress),
        (.cannotFindHost, .hostNotFound),
        (.dnsLookupFailed, .hostNotFound),
        (.cannotConnectToHost, .noAnswer),
        (.timedOut, .noAnswer),
        (.networkConnectionLost, .noAnswer),
        (.notConnectedToInternet, .offline),
        (.appTransportSecurityRequiresSecureConnection, .insecureConnection),
        (.badServerResponse, .notHomeAssistant),
    ])
    func classifies(code: URLError.Code, expected: ConnectionError) {
        #expect(ConnectionError(URLError(code)) == expected)
    }

    @Test func detectsDeniedLocalNetwork() {
        let error = URLError(.notConnectedToInternet, userInfo: ["_NSURLErrorNWPathKey": "Local network prohibited"])
        #expect(ConnectionError(error) == .localNetworkDenied)
    }

    @Test func acceptsHomeAssistantManifest() throws {
        try ServerCheck.validateManifest(Data(#"{"name": "Home Assistant"}"#.utf8), status: 200)
    }

    @Test(arguments: [
        (#"{"name": "Router"}"#, 200, ConnectionError.notHomeAssistant),
        ("<html>Hotel Wi-Fi</html>", 200, .notHomeAssistant),
        ("", 404, .notHomeAssistant),
        ("", 502, .starting),
        ("", 503, .starting),
    ])
    func rejectsOtherAnswers(body: String, status: Int, expected: ConnectionError) {
        #expect(throws: expected) { try ServerCheck.validateManifest(Data(body.utf8), status: status) }
    }

    @Test func detectsOpenOnboarding() {
        #expect(ServerCheck.isOnboardingOpen(Data(#"[{"step":"user","done":false}]"#.utf8)))
        #expect(!ServerCheck.isOnboardingOpen(Data(#"[{"step":"user","done":true}]"#.utf8)))
        #expect(!ServerCheck.isOnboardingOpen(Data("404: Not Found".utf8)))
    }

    @Test(arguments: [
        ("http://ha.test:8123/", "https://ha.test/", true),
        ("http://ha.test:8123/", "http://ha.test:8123/x", true),
        ("https://ha.test/", "http://ha.test/", false),
        ("http://ha.test/", "http://ha.test:8080/", false),
        ("http://ha.test/", "https://login.test/", false),
    ])
    func followsOnlySafeRedirects(source: String, target: String, expected: Bool) {
        #expect(ServerCheck.followsRedirect(from: URL(string: source)!, to: URL(string: target)!) == expected)
    }

    private let home = try! ServerAddress("http://home.test:8123")
    private let away = try! ServerAddress("https://away.test")

    @Test func prefersInternalAddress() async throws {
        let choice = try await AddressSwitch.choose(internal: home, external: away) { $0 }
        #expect(choice.address == home)
        #expect(choice.kind == .local)
    }

    @Test func fallsBackToExternalAddress() async throws {
        let home = home
        let choice = try await AddressSwitch.choose(internal: home, external: away) {
            (address) async throws(ConnectionError) in
            if address == home { throw .noAnswer }
            return address
        }
        #expect(choice.address == away)
        #expect(choice.kind == .external)
    }

    @Test func reportsInternalErrorWithoutExternalAddress() async {
        await #expect(throws: ConnectionError.hostNotFound) {
            try await AddressSwitch.choose(internal: home, external: nil) {
                (_) async throws(ConnectionError) in throw .hostNotFound
            }
        }
    }

    @Test func certificateProblemIsNotSkipped() async {
        let issue = CertificateIssue(
            problem: .changed, host: "home.test", port: 8123, subject: "", validFrom: nil, validUntil: nil,
            fingerprint: "")
        await #expect(throws: ConnectionError.certificate(issue)) {
            try await AddressSwitch.choose(internal: home, external: away) {
                (_) async throws(ConnectionError) in throw .certificate(issue)
            }
        }
    }

    @Test func neverContactsInternalAddressAwayFromHome() async throws {
        let away = away
        let choice = try await AddressSwitch.choose(internal: home, external: away, isHome: false) {
            (address) async throws(ConnectionError) in
            #expect(address == away)
            return address
        }
        #expect(choice.kind == .external)
    }

    @Test func reportsMissingExternalAddressAwayFromHome() async {
        await #expect(throws: ConnectionError.notAtHome) {
            try await AddressSwitch.choose(internal: home, external: nil, isHome: false) { $0 }
        }
    }

    @Test func prefersInternalAddressAtHome() async throws {
        let choice = try await AddressSwitch.choose(internal: home, external: away, isHome: true) { $0 }
        #expect(choice.kind == .local)
    }
}
