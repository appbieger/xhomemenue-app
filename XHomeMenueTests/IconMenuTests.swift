import AppKit
import Testing
@testable import XHomeMenue

@MainActor
struct IconMenuTests {
    @Test func everyItemHasATitleAndAWorkingAction() {
        let iconMenu = IconMenu()
        let items = iconMenu.makeMenu().items.filter { !$0.isSeparatorItem }
        #expect(items.count == 5)
        for item in items {
            // A missing translation shows the key.
            #expect(!item.title.hasPrefix("menu.") && !item.title.hasPrefix("popover."))
            #expect(item.action.map { iconMenu.responds(to: $0) && item.target === iconMenu } == true)
        }
    }

    @Test(arguments: [
        (NSEvent.EventType.rightMouseDown, NSEvent.ModifierFlags(), true),
        (.leftMouseDown, .control, true),
        (.leftMouseDown, NSEvent.ModifierFlags(), false),
        (.leftMouseDown, .command, false),
    ])
    func onlyRightClickAndControlClickOpenTheMenu(
        type: NSEvent.EventType, modifiers: NSEvent.ModifierFlags, opens: Bool
    ) throws {
        let event = try #require(NSEvent.mouseEvent(
            with: type, location: .zero, modifierFlags: modifiers, timestamp: 0, windowNumber: 0, context: nil,
            eventNumber: 0, clickCount: 1, pressure: 1))
        #expect(IconMenu.opensMenu(event) == opens)
    }
}
