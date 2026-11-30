import Foundation
import Testing
@testable import XHomeMenue

struct DemoDashboardTests {
    @Test func isBundled() {
        #expect(FileManager.default.fileExists(atPath: DemoDashboard.url().path()))
    }

    @Test(arguments: [("de", "lang=de"), ("en", "lang=en"), ("fr", "lang=en"), (nil, "lang=en")] as [(String?, String)])
    func usesLanguage(language: String?, query: String) {
        #expect(DemoDashboard.url(language: language).query() == query)
    }
}
