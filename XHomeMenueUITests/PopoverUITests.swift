import XCTest

@MainActor
final class PopoverUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testMenuBarIconOpensDemoDashboard() {
        launch(language: "de")
        app.openPopover()

        XCTAssertTrue(app.webViews.staticTexts["Zuhause"].waitForExistence(timeout: 15))
    }

    func testDemoDashboardIsEnglishInEnglishApp() {
        launch(language: "en")
        app.openPopover()

        XCTAssertTrue(app.webViews.staticTexts["Home"].waitForExistence(timeout: 15))
        XCTAssertFalse(app.webViews.staticTexts["Zuhause"].exists)
    }

    func testDashboardKeepsStateWhilePopoverIsClosed() {
        launch(language: "de")
        app.openPopover()
        let lamp = app.webViews.checkBoxes["Stehlampe umschalten"]
        XCTAssertTrue(lamp.waitForExistence(timeout: 15))
        let initialValue = lamp.value as? Int
        lamp.click()
        XCTAssertNotEqual(lamp.value as? Int, initialValue)

        clickMenuBarIcon()
        XCTAssertTrue(lamp.waitForNonExistence(timeout: 5))
        app.openPopover()

        XCTAssertTrue(lamp.waitForExistence(timeout: 5))
        XCTAssertNotEqual(lamp.value as? Int, initialValue)
    }

    func testQuitButtonQuitsApp() {
        launch(language: "de")
        app.openPopover()

        let moreMenu = app.descendants(matching: .any)["popover.more"].firstMatch
        XCTAssertTrue(moreMenu.waitForExistence(timeout: 5))
        moreMenu.click()
        app.menuItems["Beenden"].firstMatch.click()

        XCTAssertTrue(app.wait(for: .notRunning, timeout: 5))
    }

    private func launch(language: String) {
        app.launchArguments = ["-AppleLanguages", "(\(language))", "-isDemo", "YES"]
        app.launch()
    }

    private func clickMenuBarIcon() {
        app.menuBars.statusItems.firstMatch.click()
    }
}

extension XCUIApplication {
    /// Opens the popover. The CI runner sometimes drops the first click on the menu bar.
    @MainActor
    func openPopover() {
        for _ in 0..<3 {
            menuBars.statusItems.firstMatch.click()
            if dialogs.firstMatch.waitForExistence(timeout: 5) { return }
        }
    }
}
