import SwiftUI

/// Records the global shortcut (ADR 0020).
struct ShortcutField: View {
    @Binding var shortcut: GlobalShortcut?

    @State private var monitor: Any?
    @State private var error: LocalizedStringKey?

    var body: some View {
        VStack(alignment: .leading) {
            LabeledContent("settings.shortcut") {
                Button {
                    if monitor == nil { startRecording() } else { stopRecording() }
                } label: {
                    if monitor != nil {
                        Text("settings.shortcut.recording")
                    } else if let shortcut {
                        Text(verbatim: shortcut.displayText)
                    } else {
                        Text("settings.shortcut.record")
                    }
                }
                .accessibilityIdentifier("settings.shortcut")
                if shortcut != nil, monitor == nil {
                    Button("settings.shortcut.remove", systemImage: "xmark.circle.fill") {
                        shortcut = nil
                        HotKey.shared.register(nil)
                    }
                    .labelStyle(.iconOnly)
                    .buttonStyle(.borderless)
                }
            }
            if let error {
                Text(error).font(.callout).foregroundStyle(.red)
            }
        }
        .onDisappear(perform: stopRecording)
        .onReceive(NotificationCenter.default.publisher(for: NSWindow.didResignKeyNotification)) { _ in stopRecording() }
    }

    private func startRecording() {
        error = nil
        // Otherwise the current shortcut would open the popover instead of being recorded.
        HotKey.shared.register(nil)
        monitor = NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
            MainActor.assumeIsolated { record(event) }
            return nil
        }
    }

    private func record(_ event: NSEvent) {
        if event.keyCode == 53, event.modifierFlags.isDisjoint(with: GlobalShortcut.allowedModifiers) { // Escape
            return stopRecording()
        }
        guard let new = GlobalShortcut(event) else {
            error = "settings.shortcut.invalid"
            return
        }
        if HotKey.shared.register(new) {
            shortcut = new
            error = nil
        } else {
            error = "settings.shortcut.refused"
        }
        stopRecording()
    }

    private func stopRecording() {
        guard let monitor else { return }
        NSEvent.removeMonitor(monitor)
        self.monitor = nil
        HotKey.shared.register(shortcut)
    }
}
