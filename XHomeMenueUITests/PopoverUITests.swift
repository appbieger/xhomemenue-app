import XCTest

@MainActor
final class PopoverUITests: XCTestCase {
    override func setUp() async throws {
        continueAfterFailure = false
    }

    func testMenuBarIconOpensPopover() {
        let app = XCUIApplication()
        app.launch()

        app.menuBars.statusItems.firstMatch.click()

        XCTAssertTrue(app.staticTexts["popover.placeholder"].waitForExistence(timeout: 5))
    }
}
