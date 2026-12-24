import AppKit
import SwiftUI

/// The menu for a right-click or Control-click on the menu bar icon. `MenuBarExtra` has none of its own (ADR 0021).
@MainActor
final class IconMenu: NSObject {
    /// The page in the Mac App Store. It offers the update if there is one.
    static let appStoreURL = URL(string: "macappstore://apps.apple.com/app/id6739231166")!

    var openSettings: OpenSettingsAction?
    private var monitor: Any?

    /// Watches the clicks on the icon. Calls `willOpen` before the menu opens.
    func install(willOpen: @escaping @MainActor () -> Void) {
        monitor = NSEvent.addLocalMonitorForEvents(matching: [.rightMouseDown, .leftMouseDown]) { [weak self] event in
            // AppKit calls event monitors on the main thread.
            nonisolated(unsafe) let event = event
            let isHandled = MainActor.assumeIsolated {
                guard let self, Self.opensMenu(event), let button = event.window?.statusBarButton else { return false }
                willOpen()
                let bottom = button.isFlipped ? button.bounds.maxY + 4 : button.bounds.minY - 4
                button.highlight(true)
                self.makeMenu().popUp(positioning: nil, at: NSPoint(x: 0, y: bottom), in: button)
                button.highlight(false)
                return true
            }
            return isHandled ? nil : event
        }
    }

    static func opensMenu(_ event: NSEvent) -> Bool {
        event.type == .rightMouseDown || event.type == .leftMouseDown && event.modifierFlags.contains(.control)
    }

    func makeMenu() -> NSMenu {
        let menu = NSMenu()
        // Only the screenshots set an appearance. Otherwise this is nil, and the menu follows the menu bar.
        menu.appearance = NSApp.appearance
        menu.items = [
            item(String(localized: "menu.about"), #selector(showAbout)),
            item(String(localized: "menu.checkForUpdates"), #selector(checkForUpdates)),
            .separator(),
            item(String(localized: "popover.settings"), #selector(showSettings), key: ","),
            item(String(localized: "popover.feedback"), #selector(giveFeedback)),
            .separator(),
            item(String(localized: "popover.quit"), #selector(quit), key: "q"),
        ]
        return menu
    }

    private func item(_ title: String, _ action: Selector, key: String = "") -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: key)
        item.target = self
        return item
    }

    @objc private func showAbout() {
        NSApp.activate()
        NSApp.orderFrontStandardAboutPanel(nil)
    }

    @objc private func checkForUpdates() { NSWorkspace.shared.open(Self.appStoreURL) }

    @objc private func showSettings() {
        NSApp.activate()
        openSettings?()
    }

    @objc private func giveFeedback() { NSWorkspace.shared.open(Feedback.url()) }

    @objc private func quit() { NSApp.terminate(nil) }
}

extension NSWindow {
    /// The button of the menu bar icon, if this is the window of the icon.
    var statusBarButton: NSStatusBarButton? {
        func find(in view: NSView) -> NSStatusBarButton? {
            view as? NSStatusBarButton ?? view.subviews.lazy.compactMap(find).first
        }
        return contentView.flatMap(find)
    }
}
