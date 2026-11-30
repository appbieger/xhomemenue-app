import XCTest

/// Captures the screens of the user guide (ADR 0015).
@MainActor
final class ScreenshotUITests: XCTestCase {
    func testGermanLight() { captureAll(language: "de", appearance: "light") }
    func testGermanDark() { captureAll(language: "de", appearance: "dark") }
    func testEnglishLight() { captureAll(language: "en", appearance: "light") }
    func testEnglishDark() { captureAll(language: "en", appearance: "dark") }

    private func captureAll(language: String, appearance: String) {
        let capture = { (name: String, steps: (XCUIApplication) -> XCUIElement) in
            let app = XCUIApplication()
            app.launchArguments = ["-AppleLanguages", "(\(language))", "-AppleLocale", language]
            app.launchEnvironment = ["XHM_SCREEN": String(name.dropFirst(3)), "XHM_APPEARANCE": appearance]
            app.launch()
            let element = steps(app)
            XCTAssertTrue(element.waitForExistence(timeout: 10), name)
            // Lets animations and fonts settle.
            Thread.sleep(forTimeInterval: 0.7)
            let attachment = XCTAttachment(screenshot: element.screenshot())
            attachment.name = "\(language)-\(appearance)-\(name)"
            attachment.lifetime = .keepAlways
            self.add(attachment)
            app.terminate()
        }
        let setup = { (app: XCUIApplication) in app.windows.firstMatch }

        capture("01-popover") { app in
            let popover = self.openPopover(app)
            _ = app.webViews.staticTexts[language == "de" ? "Zuhause" : "Home"].waitForExistence(timeout: 15)
            self.waitForDrawing()
            return popover
        }
        capture("02-setup-welcome", setup)
        capture("03-setup-find", setup)
        capture("04-setup-certificate") { app in app.dialogs.firstMatch }
        capture("05-setup-dashboard", setup)
        capture("06-setup-done", setup)
        capture("07-dashboard-picker") { app in
            let popover = self.openPopover(app)
            _ = popover.waitForExistence(timeout: 5)
            app.descendants(matching: .any)["popover.dashboardPicker"].firstMatch.click()
            self.waitForDrawing()
            return popover
        }
        capture("08-settings") { app in
            _ = self.openPopover(app).waitForExistence(timeout: 5)
            app.descendants(matching: .any)["popover.settings"].firstMatch.click()
            _ = app.windows.firstMatch.waitForExistence(timeout: 5)
            // A click into the window closes the popover, which would cover the settings on a small screen.
            app.windows.firstMatch.coordinate(withNormalizedOffset: CGVector(dx: 0.2, dy: 0.03)).click()
            return app.windows.firstMatch
        }
        capture("09-error-unreachable", openPopover)
        capture("10-error-sign-in-expired", openPopover)
        capture("11-empty-state", openPopover)
    }

    /// The web view draws its first frame late on the CI runner.
    private func waitForDrawing() {
        Thread.sleep(forTimeInterval: 3)
    }

    private func openPopover(_ app: XCUIApplication) -> XCUIElement {
        app.menuBars.statusItems.firstMatch.click()
        return app.dialogs.firstMatch
    }
}
