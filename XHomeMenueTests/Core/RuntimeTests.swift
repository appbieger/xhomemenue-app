import Foundation
import Testing
@testable import XHomeMenue

struct RuntimeTests {
    private let server = try! ServerAddress("http://ha.test:8123")

    @Test(arguments: [
        ("http://ha.test:8123/lovelace/0", PageKind.dashboard),
        ("http://ha.test:8123/auth/authorize?client_id=x", .signIn),
        ("http://portal.hotel.test/login", .foreign),
        ("http://ha.test/lovelace/0", .foreign),
    ])
    func classifiesPages(url: String, expected: PageKind) {
        #expect(PageKind(URL(string: url)!, server: server) == expected)
    }

    @Test(arguments: [
        ("http://ha.test:8123/lovelace/0", true), ("http://ha.test:8123/auth/authorize", false),
        ("https://away.test/lovelace/0", false), ("file:///demo.html", false), (nil, false),
    ] as [(String?, Bool)])
    func historyStaysInsideHomeAssistant(url: String?, expected: Bool) {
        #expect(PageKind.isNavigable(url.flatMap { URL(string: $0) }, server: server) == expected)
        #expect(!PageKind.isNavigable(URL(string: "http://ha.test:8123/"), server: nil))
    }

    @Test(arguments: [
        (RuntimeError.signInExpired, RuntimeError.Action.signIn),
        (.unreachable(.noAnswer), .retry),
        (.unreachable(.starting), .retry),
        (.unreachable(.offline), .retry),
        (.unreachable(.invalidAddress), .openSettings),
        (.blank, .reload),
        (.crashed, .reload),
        (.unexpectedPage, .openSettings),
    ])
    func offersOneAction(error: RuntimeError, expected: RuntimeError.Action) {
        #expect(error.action == expected)
        #expect(!error.message.isEmpty)
    }

    @Test func captivePortalIsAnUnexpectedPage() {
        #expect(RuntimeError(ConnectionError.notHomeAssistant) == .unexpectedPage)
    }

    @Test(arguments: [
        ("homeassistant.local:8123", true), ("homeassistant:8123", true), ("192.168.1.10", true), ("10.0.0.2", true),
        ("172.16.0.1", true), ("172.32.0.1", false), ("8.8.8.8", false), ("http://[fd00::10]:8123", true),
        ("http://[2001:db8::1]", false), ("ha.fritz.box", true), ("https://ha.example.com", false),
    ])
    func detectsLocalAddresses(input: String, expected: Bool) throws {
        #expect(try ServerAddress(input).isLocal == expected)
    }

    @Test func decodesDashboards() throws {
        let json = """
            {"dashboards": [{"path": "/lovelace", "title": null, "views": [{"path": "/lovelace/0", "title": "Home"}]},
            {"path": "/a-b", "title": "Cameras", "views": []}], "externalURL": "https://away.test"}
            """
        let info = try #require(HomeAssistantPage.decode(json))
        #expect(info.dashboards.map(\.path) == ["/lovelace", "/a-b"])
        #expect(info.dashboards[0].views[0].title == "Home")
        #expect(info.dashboards[1].title == "Cameras")
        #expect(info.externalURL == "https://away.test")
        #expect(HomeAssistantPage.decode("nope") == nil)
    }

    @Test func discoveryPrefersTheInternalAddress() {
        let instance = Discovery.instance(name: "Home", record: [
            "location_name": "My home", "internal_url": "http://192.168.1.10:8123", "external_url": "https://away.test",
        ])
        #expect(instance == .init(name: "My home", address: "http://192.168.1.10:8123"))
        #expect(Discovery.instance(name: "Home", record: ["base_url": "", "internal_url": "ftp://x"]) == nil)
    }

    @Test func feedbackContainsVersions() {
        let url = Feedback.url(
            appVersion: "1.2", system: OperatingSystemVersion(majorVersion: 14, minorVersion: 5, patchVersion: 0))
        #expect(url.query()?.contains("app-version=1.2") == true)
        #expect(url.query()?.contains("macos-version=14.5.0") == true)
    }
}
