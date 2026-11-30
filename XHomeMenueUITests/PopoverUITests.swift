import XCTest

@MainActor
final class PopoverUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        // Always test the demo, even if the scheme sets a private dashboard.
        app.launchEnvironment["XHOMEMENUE_DASHBOARD_URL"] = ""
    }

    func testMenuBarIconOpensDemoDashboard() {
        launch(language: "de")
        clickMenuBarIcon()

        XCTAssertTrue(app.webViews.staticTexts["Zuhause"].waitForExistence(timeout: 15))
    }

    func testDemoDashboardIsEnglishInEnglishApp() {
        launch(language: "en")
        clickMenuBarIcon()

        XCTAssertTrue(app.webViews.staticTexts["Home"].waitForExistence(timeout: 15))
        XCTAssertFalse(app.webViews.staticTexts["Zuhause"].exists)
    }

    func testDashboardKeepsStateWhilePopoverIsClosed() {
        launch(language: "de")
        clickMenuBarIcon()
        let lamp = app.webViews.checkBoxes["Stehlampe umschalten"]
        XCTAssertTrue(lamp.waitForExistence(timeout: 15))
        let initialValue = lamp.value as? Int
        lamp.click()
        XCTAssertNotEqual(lamp.value as? Int, initialValue)

        clickMenuBarIcon()
        XCTAssertTrue(lamp.waitForNonExistence(timeout: 5))
        clickMenuBarIcon()

        XCTAssertTrue(lamp.waitForExistence(timeout: 5))
        XCTAssertNotEqual(lamp.value as? Int, initialValue)
    }

    func testQuitButtonQuitsApp() {
        launch(language: "de")
        clickMenuBarIcon()

        let quitButton = app.buttons["popover.quit"]
        XCTAssertTrue(quitButton.waitForExistence(timeout: 5))
        quitButton.click()

        XCTAssertTrue(app.wait(for: .notRunning, timeout: 5))
    }

    private func launch(language: String) {
        app.launchArguments = ["-AppleLanguages", "(\(language))"]
        app.launch()
    }

    private func clickMenuBarIcon() {
        app.menuBars.statusItems.firstMatch.click()
    }
}
