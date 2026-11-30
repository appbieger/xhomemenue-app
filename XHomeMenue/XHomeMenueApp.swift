import SwiftUI

@main
struct XHomeMenueApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate

    var body: some Scene {
        MenuBarExtra {
            PopoverView(controller: delegate.controller, openSetup: delegate.openSetup)
                .background(WindowVisibility { delegate.controller.popoverDidOpen() })
        } label: {
            // The label gives VoiceOver the app name instead of the image name.
            Image("MenuBarIcon", label: Text("menuBar.title"))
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

    func applicationDidFinishLaunching(_ notification: Notification) {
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

/// Calls back every time its window becomes key. `onAppear` only runs when the popover opens for the first time.
private struct WindowVisibility: NSViewRepresentable {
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
