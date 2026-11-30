import XCTest

@MainActor
final class SetupUITests: XCTestCase {
    private let app = XCUIApplication()

    override func setUp() async throws {
        continueAfterFailure = false
        app.launchArguments = ["-AppleLanguages", "(en)"]
        app.launchEnvironment["XHM_SCREEN"] = "setup-welcome"
        app.launch()
    }

    func testInvalidAddressShowsAnErrorAndBackReturns() {
        let next = app.buttons["setup.continue"]
        XCTAssertTrue(next.waitForExistence(timeout: 15))
        next.click()

        let address = app.textFields.firstMatch
        XCTAssertTrue(address.waitForExistence(timeout: 15))
        XCTAssertFalse(next.isEnabled)
        address.click()
        address.typeText("ftp://home")
        next.click()
        let error = app.staticTexts.matching(NSPredicate(format: "value BEGINSWITH 'This address'")).firstMatch
        XCTAssertTrue(error.waitForExistence(timeout: 15))

        app.buttons["Back"].click()
        XCTAssertTrue(app.staticTexts["Welcome"].waitForExistence(timeout: 15))
    }

    func testTryTheDemoClosesTheAssistant() {
        let demo = app.buttons["Try the demo"]
        XCTAssertTrue(demo.waitForExistence(timeout: 15))
        demo.click()

        XCTAssertTrue(demo.waitForNonExistence(timeout: 15))
    }
}
