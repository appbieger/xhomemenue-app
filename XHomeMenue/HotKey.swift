import AppKit
import Carbon.HIToolbox

/// Registers the global shortcut. Carbon is the only public API for this that needs no permission (ADR 0020).
@MainActor
final class HotKey {
    static let shared = HotKey()

    var action: () -> Void = {}
    private var hotKey: EventHotKeyRef?
    private var handler: EventHandlerRef?

    /// Replaces the registered shortcut. Returns false if macOS refuses it.
    @discardableResult
    func register(_ shortcut: GlobalShortcut?) -> Bool {
        if let hotKey { UnregisterEventHotKey(hotKey) }
        hotKey = nil
        guard let shortcut else { return true }
        installHandler()
        let id = EventHotKeyID(signature: 0x5848_4D65, id: 1)
        return RegisterEventHotKey(
            UInt32(shortcut.keyCode), shortcut.carbonModifiers, id, GetApplicationEventTarget(), 0, &hotKey) == noErr
    }

    private func installHandler() {
        guard handler == nil else { return }
        var type = EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        InstallEventHandler(GetApplicationEventTarget(), { _, _, _ in
            // Carbon delivers hot keys on the main thread.
            MainActor.assumeIsolated { HotKey.shared.action() }
            return noErr
        }, 1, &type, nil, &handler)
    }
}
