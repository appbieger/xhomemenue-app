import SwiftUI

@main
struct XHomeMenueApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            PopoverView(controller: delegate.controller, openSetup: delegate.openSetup)
                .background(WindowVisibility { delegate.controller.popoverDidOpen() })
                .background(DismissReader { delegate.shortcutPanel.dismissPopover = $0 })
        } label: {
            MenuBarLabel { delegate.iconMenu.openSettings = $0 }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(controller: delegate.controller, openSetup: delegate.openSetup)
        }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let controller: DashboardController = {
        #if DEBUG
        if ScreenshotMode.screen != nil { return DashboardController(settings: ScreenshotMode.makeSettings()) }
        #endif
        return DashboardController(settings: AppSettings())
    }()
    private lazy var setupWindow = SetupWindow(controller: controller)
    private(set) lazy var shortcutPanel = ShortcutPanel(controller: controller) { [weak self] in self?.openSetup() }

    let iconMenu = IconMenu()

    func applicationDidFinishLaunching(_ notification: Notification) {
        iconMenu.install { [weak self] in self?.shortcutPanel.close() }
        HotKey.shared.action = { [weak self] in self?.shortcutPanel.toggle() }
        HotKey.shared.register(controller.settings.shortcut)
        #if DEBUG
        if ScreenshotMode.screen != nil {
            return ScreenshotMode.apply(to: controller, setup: setupWindow.model, showSetup: openSetup)
        }
        #endif
        let isTesting = ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil
        let settings = controller.settings
        let isSetupOpen = !settings.isSetUp || settings.setupProgress != nil
        if isSetupOpen, !settings.isDemo, !isTesting { openSetup() }
    }

    func openSetup() {
        setupWindow.show()
    }
}

/// The menu bar icon. It exists from the start, so it hands out the action that opens the settings.
private struct MenuBarLabel: View {
    @Environment(\.openSettings) private var openSettings
    let onRead: (OpenSettingsAction) -> Void

    var body: some View {
        // The label gives VoiceOver the app name instead of the image name.
        Image("MenuBarIcon", label: Text("menuBar.title"))
            .onAppear { onRead(openSettings) }
    }
}

/// Hands out the action that closes the popover of the menu bar icon.
private struct DismissReader: View {
    @Environment(\.dismiss) private var dismiss
    let onRead: (DismissAction) -> Void

    var body: some View {
        Color.clear.onAppear { onRead(dismiss) }
    }
}

/// Calls back every time its window becomes key. `onAppear` only runs when the popover opens for the first time.
struct WindowVisibility: NSViewRepresentable {
    let onOpen: () -> Void

    func makeNSView(context: Context) -> NSView { ObserverView(onOpen: onOpen) }
    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class ObserverView: NSView {
        private let onOpen: () -> Void

        init(onOpen: @escaping () -> Void) {
            self.onOpen = onOpen
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) { nil }

        override func viewDidMoveToWindow() {
            NotificationCenter.default.removeObserver(self)
            guard let window else { return }
            NotificationCenter.default.addObserver(
                self, selector: #selector(windowDidBecomeKey), name: NSWindow.didBecomeKeyNotification, object: window)
            onOpen()
        }

        @objc private func windowDidBecomeKey() { onOpen() }
    }
}
