import AppKit
import Carbon.HIToolbox
import Testing
@testable import XHomeMenue

struct GlobalShortcutTests {
    @Test func showsModifiersInMenuOrder() throws {
        let shortcut = try #require(GlobalShortcut(
            keyCode: 4, modifiers: [.command, .shift, .option, .control, .capsLock], characters: "h"))
        #expect(shortcut.displayText == "⌃⌥⇧⌘H")
        #expect(shortcut.carbonModifiers == UInt32(controlKey | optionKey | shiftKey | cmdKey))
    }

    @Test func showsSymbolsForSpecialKeys() {
        let space = GlobalShortcut(keyCode: UInt16(kVK_Space), modifiers: .control, characters: " ")
        #expect(space?.displayText == "⌃␣")
    }

    @Test(arguments: [NSEvent.ModifierFlags(), .shift, .option, [.option, .shift]])
    func needsCommandOrControl(modifiers: NSEvent.ModifierFlags) {
        #expect(GlobalShortcut(keyCode: 4, modifiers: modifiers, characters: "h") == nil)
    }

    @Test(arguments: [nil, "", " ", "\u{1b}"])
    func needsAVisibleKey(characters: String?) {
        #expect(GlobalShortcut(keyCode: 200, modifiers: .command, characters: characters) == nil)
    }

    @MainActor @Test func panelStaysOnTheScreen() {
        let visible = CGRect(x: 0, y: 50, width: 1000, height: 800)
        let size = CGSize(width: 400, height: 600)
        #expect(ShortcutPanel.frame(size: size, iconX: 300, visible: visible).origin == CGPoint(x: 300, y: 246))
        #expect(ShortcutPanel.frame(size: size, iconX: 900, visible: visible).minX == 600)
    }
}
