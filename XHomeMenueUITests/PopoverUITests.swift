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

    /// The shortcut in `ScreenshotMode` is ⌃⌥H.
    func testGlobalShortcutOpensAndClosesPopover() {
        launchScreen("popover")
        let popover = app.descendants(matching: .any)["popover.more"].firstMatch
        XCTAssertTrue(app.menuBars.statusItems.firstMatch.waitForExistence(timeout: 15))
        XCTAssertFalse(popover.exists)

        app.typeKey("h", modifierFlags: [.control, .option])
        XCTAssertTrue(popover.waitForExistence(timeout: 5))
        app.typeKey("h", modifierFlags: [.control, .option])
        XCTAssertTrue(popover.waitForNonExistence(timeout: 5))

        // It also closes the popover of the menu bar icon.
        app.openPopover()
        app.typeKey("h", modifierFlags: [.control, .option])
        XCTAssertTrue(popover.waitForNonExistence(timeout: 5))
    }

    func testDraggingTheHandleResizesPopover() {
        launchScreen("popover")
        app.openPopover()
        let popover = app.dialogs.firstMatch
        let before = popover.frame
        let handle = app.descendants(matching: .any)["popover.resize"].firstMatch
            .coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5))
        handle.click()
        XCTAssertEqual(popover.frame, before)
        handle.click(forDuration: 0.2, thenDragTo: handle.withOffset(CGVector(dx: -40, dy: -80)))

        XCTAssertEqual(popover.frame.width, before.width - 40, accuracy: 6)
        XCTAssertEqual(popover.frame.height, before.height - 80, accuracy: 6)
        XCTAssertEqual(popover.frame.minY, before.minY, accuracy: 1)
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

    func testRightClickMenuOpensSettingsAndAbout() {
        launchScreen("popover")
        app.openIconMenu()
        for title in ["About XHome Menue", "Check for updates…", "Settings", "Give feedback", "Quit"] {
            XCTAssertTrue(app.iconMenu.menuItems[title].exists, title)
        }
        XCTAssertFalse(app.descendants(matching: .any)["popover.more"].firstMatch.exists)
        // The popover was never open, so this also checks that the icon hands out the action for the settings.
        app.iconMenu.menuItems["Settings"].click()
        XCTAssertTrue(app.toolbars.buttons["General"].firstMatch.waitForExistence(timeout: 5))

        app.openIconMenu()
        app.iconMenu.menuItems["About XHome Menue"].click()
        XCTAssertTrue(app.dialogs.firstMatch.waitForExistence(timeout: 5))
    }

    func testControlClickMenuClosesPopoverAndQuits() {
        launchScreen("popover")
        app.openPopover()
        let popover = app.descendants(matching: .any)["popover.more"].firstMatch
        XCTAssertTrue(popover.waitForExistence(timeout: 5))
        XCUIElement.perform(withKeyModifiers: .control) { clickMenuBarIcon() }
        XCTAssertTrue(app.iconMenu.waitForExistence(timeout: 5))
        app.typeKey(.escape, modifierFlags: [])
        XCTAssertTrue(popover.waitForNonExistence(timeout: 5))

        // A normal click still opens the popover.
        app.openPopover()
        XCTAssertTrue(popover.waitForExistence(timeout: 5))

        app.openIconMenu()
        app.iconMenu.menuItems["Quit"].click()
        XCTAssertTrue(app.wait(for: .notRunning, timeout: 5))
    }

    private func launch(language: String) {
        app.launchArguments = ["-AppleLanguages", "(\(language))", "-isDemo", "YES"]
        app.launch()
    }

    /// Uses settings of its own, so the test doesn't change the user's.
    private func launchScreen(_ name: String) {
        app.launchArguments = ["-AppleLanguages", "(en)"]
        app.launchEnvironment["XHM_SCREEN"] = name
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

    /// The menu for a right-click on the icon. By default, a menu item is identified by its action.
    var iconMenu: XCUIElement {
        menus.containing(.menuItem, identifier: "checkForUpdates").firstMatch
    }

    @MainActor
    func openIconMenu() {
        XCTAssertTrue(menuBars.statusItems.firstMatch.waitForExistence(timeout: 15))
        for _ in 0..<3 {
            menuBars.statusItems.firstMatch.rightClick()
            if iconMenu.waitForExistence(timeout: 5) { return }
        }
    }
}
