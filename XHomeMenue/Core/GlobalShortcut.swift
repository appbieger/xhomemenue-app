import AppKit
import Carbon.HIToolbox

/// A keyboard shortcut that works in every app (ADR 0020).
struct GlobalShortcut: Codable, Equatable, Sendable {
    let keyCode: UInt16
    let modifiers: UInt
    let key: String

    static let allowedModifiers: NSEvent.ModifierFlags = [.command, .control, .option, .shift]

    /// `nil` without Command or Control: such a shortcut would take a normal key away from every app.
    init?(keyCode: UInt16, modifiers: NSEvent.ModifierFlags, characters: String?) {
        let modifiers = modifiers.intersection(Self.allowedModifiers)
        guard modifiers.contains(.command) || modifiers.contains(.control) else { return nil }
        guard let key = Self.symbols[Int(keyCode)] ?? characters?.uppercased(),
              !key.trimmingCharacters(in: .whitespacesAndNewlines.union(.controlCharacters)).isEmpty else { return nil }
        self.keyCode = keyCode
        self.modifiers = modifiers.rawValue
        self.key = key
    }

    init?(_ event: NSEvent) {
        self.init(
            keyCode: event.keyCode, modifiers: event.modifierFlags,
            characters: event.characters(byApplyingModifiers: []))
    }

    var flags: NSEvent.ModifierFlags { NSEvent.ModifierFlags(rawValue: modifiers) }

    /// In the order macOS menus use.
    var displayText: String {
        let symbols: [(NSEvent.ModifierFlags, String)] = [
            (.control, "⌃"), (.option, "⌥"), (.shift, "⇧"), (.command, "⌘"),
        ]
        return symbols.filter { flags.contains($0.0) }.map(\.1).joined() + key
    }

    var carbonModifiers: UInt32 {
        let masks: [(NSEvent.ModifierFlags, Int)] = [
            (.control, controlKey), (.option, optionKey), (.shift, shiftKey), (.command, cmdKey),
        ]
        return UInt32(masks.filter { flags.contains($0.0) }.reduce(0) { $0 | $1.1 })
    }

    private static let symbols: [Int: String] = [
        kVK_Space: "␣", kVK_Return: "↩", kVK_Tab: "⇥", kVK_Delete: "⌫", kVK_ForwardDelete: "⌦",
        kVK_LeftArrow: "←", kVK_RightArrow: "→", kVK_UpArrow: "↑", kVK_DownArrow: "↓",
        kVK_Home: "↖", kVK_End: "↘", kVK_PageUp: "⇞", kVK_PageDown: "⇟",
        kVK_F1: "F1", kVK_F2: "F2", kVK_F3: "F3", kVK_F4: "F4", kVK_F5: "F5", kVK_F6: "F6", kVK_F7: "F7",
        kVK_F8: "F8", kVK_F9: "F9", kVK_F10: "F10", kVK_F11: "F11", kVK_F12: "F12",
    ]
}
