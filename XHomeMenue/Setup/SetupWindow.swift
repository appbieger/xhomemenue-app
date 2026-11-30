import AppKit
import SwiftUI

/// An AppKit window, because a SwiftUI `Window` scene would open at every launch on macOS 14.
@MainActor
final class SetupWindow {
    let model: SetupModel
    private var window: NSWindow?

    init(controller: DashboardController) {
        model = SetupModel(controller: controller)
        model.onFinish = { [weak self] in self?.window?.close() }
    }

    func show() {
        let window = window ?? {
            let window = NSWindow(contentViewController: NSHostingController(rootView: SetupView(model: model)))
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.title = String(localized: "menuBar.title")
            window.isReleasedWhenClosed = false
            // SwiftUI sizes the window later, but centering needs the final size.
            window.setContentSize(window.contentViewController?.view.fittingSize ?? window.frame.size)
            window.center()
            return window
        }()
        self.window = window
        model.resume()
        NSApp.activate()
        window.makeKeyAndOrderFront(nil)
        // At launch, the app isn't active yet, and the window would open behind other apps.
        window.orderFrontRegardless()
    }
}
