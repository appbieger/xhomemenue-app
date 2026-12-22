import XCTest

/// Captures the app for the App Store screenshots. Runs only through `fastlane/store-screenshots.sh` on a Retina Mac.
@MainActor
final class StoreScreenshotUITests: XCTestCase {
    func testGerman() throws { try captureAll(language: "de") }
    func testEnglish() throws { try captureAll(language: "en") }

    private func captureAll(language: String) throws {
        try XCTSkipIf(ProcessInfo.processInfo.environment["STORE_SCREENSHOTS"] == nil, "Not requested.")
        capture("popover-light", screen: "store-popover", language) { self.openPopover($0) }
        capture("popover-dark", screen: "store-popover", language, appearance: "dark") { self.openPopover($0) }
        capture("picker-light", screen: "dashboard-picker", language) { app in
            let popover = self.openPopover(app)
            app.descendants(matching: .any)["popover.dashboardPicker"].firstMatch.click()
            return popover
        }
        capture("setup-light", screen: "setup-find", language) { app in
            app.activate()
            return app.windows.matching(self.titled).firstMatch
        }
        capture("settings-light", screen: "settings", language) { app in
            app.openPopover()
            app.descendants(matching: .any)["popover.settings"].firstMatch.click()
            // Its title is the name of the open tab.
            return app.windows.firstMatch
        }
    }

    private let titled = NSPredicate(format: "title CONTAINS 'XHome'")

    private func openPopover(_ app: XCUIApplication) -> XCUIElement {
        app.openPopover()
        // The app needs a moment to draw the web view, see `ScreenshotMode.drawWebView`.
        Thread.sleep(forTimeInterval: 3)
        return app.dialogs.firstMatch
    }

    private func capture(
        _ name: String, screen: String, _ language: String, appearance: String = "light",
        element: (XCUIApplication) -> XCUIElement
    ) {
        let app = XCUIApplication()
        app.launchArguments = ["-AppleLanguages", "(\(language))", "-AppleLocale", language]
        app.launchEnvironment = ["XHM_SCREEN": screen, "XHM_APPEARANCE": appearance, "XHM_STORE": "1"]
        app.launch()
        let element = element(app)
        XCTAssertTrue(element.waitForExistence(timeout: 10), name)
        Thread.sleep(forTimeInterval: 1)
        let attachment = XCTAttachment(screenshot: element.screenshot())
        attachment.name = "store-\(language)-\(name)"
        attachment.lifetime = .keepAlways
        add(attachment)
        app.terminate()
    }
}
