import Foundation
import Testing
@testable import XHomeMenue

struct DashboardURLTests {
    @Test func demoIsBundled() {
        #expect(FileManager.default.fileExists(atPath: DashboardURL.demo().path()))
    }

    @Test(arguments: [("de", "lang=de"), ("en", "lang=en"), ("fr", "lang=en"), (nil, "lang=en")] as [(String?, String)])
    func demoUsesLanguage(language: String?, query: String) {
        #expect(DashboardURL.demo(language: language).query() == query)
    }

    @Test func usesDemoWithoutOverride() {
        #expect(DashboardURL.current(environment: [:]) == DashboardURL.demo())
    }

    @Test(arguments: ["https://ha.example.com/lovelace/0", "http://ha.local:8123/"])
    func usesWebAddressFromEnvironment(address: String) {
        #expect(DashboardURL.current(environment: [DashboardURL.environmentKey: address]) == URL(string: address))
    }

    @Test(arguments: ["", "ha.example.com", "https://", "file:///etc/hosts", "javascript:alert(1)"])
    func usesDemoForInvalidOverride(address: String) {
        #expect(DashboardURL.current(environment: [DashboardURL.environmentKey: address]) == DashboardURL.demo())
    }
}
