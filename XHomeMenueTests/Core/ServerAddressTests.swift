import Foundation
import Testing
@testable import XHomeMenue

struct ServerAddressTests {
    @Test(arguments: [
        ("  http://ha.test:8123 \n", "http://ha.test:8123"),
        ("homeassistant.local:8123", "http://homeassistant.local:8123"),
        ("homeassistant.local", "http://homeassistant.local"),
        ("https://ha.test/lovelace/0?kiosk#top", "https://ha.test"),
        ("http://ha.test:8123/", "http://ha.test:8123"),
        ("HTTPS://HA.Test", "https://ha.test"),
        ("192.168.1.10:8123", "http://192.168.1.10:8123"),
        ("http://[fd00::10]:8123", "http://[fd00::10]:8123"),
        ("https://user:secret@ha.test", "https://ha.test"),
    ])
    func normalizes(input: String, expected: String) throws {
        #expect(try ServerAddress(input).url.absoluteString == expected)
    }

    @Test(arguments: [
        "", "   ", "ftp://ha.test", "file:///etc/hosts", "http://", "ha test", "http://ha_$.test",
        "ha.test:0", "ha.test:70000", "ha.test:abc", "http://[zz", "javascript:alert(1)",
    ])
    func rejects(input: String) {
        #expect(throws: ConnectionError.invalidAddress) { try ServerAddress(input) }
    }

    @Test func appliesPath() throws {
        #expect(try ServerAddress("ha.test:8123").url(path: "/lovelace/0").absoluteString
            == "http://ha.test:8123/lovelace/0")
    }

    @Test func comparesHostAndPort() throws {
        let address = try ServerAddress("https://ha.test")
        #expect(address.isSameServer(as: URL(string: "https://HA.test:443/lovelace")!))
        #expect(!address.isSameServer(as: URL(string: "https://ha.test:8123/")!))
        #expect(!address.isSameServer(as: URL(string: "https://evil.test/ha.test")!))
        #expect(!address.isSameServer(as: URL(string: "about:blank")!))
    }
}
