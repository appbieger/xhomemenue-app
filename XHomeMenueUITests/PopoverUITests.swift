import XCTest

@MainActor
final class PopoverUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testMenuBarIconOpensPopover() {
        openPopover()

        XCTAssertTrue(app.staticTexts["popover.placeholder"].waitForExistence(timeout: 5))
    }

    func testQuitButtonQuitsApp() {
        openPopover()

        let quitButton = app.buttons["popover.quit"]
        XCTAssertTrue(quitButton.waitForExistence(timeout: 5))
        quitButton.click()

        XCTAssertTrue(app.wait(for: .notRunning, timeout: 5))
    }

    private func openPopover() {
        app.launch()
        app.menuBars.statusItems.firstMatch.click()
    }
}
