import AppKit
import SwiftUI

/// Shows the popover for the global shortcut. No public API opens the window of a `MenuBarExtra` (ADR 0020).
@MainActor
final class ShortcutPanel {
    /// Closes the popover of the menu bar icon.
    var dismissPopover: DismissAction?
    private let controller: DashboardController
    private let openSetup: @MainActor () -> Void
    private lazy var panel = makePanel()

    init(controller: DashboardController, openSetup: @escaping @MainActor () -> Void) {
        self.controller = controller
        self.openSetup = openSetup
    }

    func toggle() {
        if close() { return }
        place(panel.frame.size)
        panel.makeKeyAndOrderFront(nil)
    }

    /// Closes the panel or the popover. Returns false if nothing was open.
    @discardableResult
    func close() -> Bool {
        if panel.isVisible {
            panel.orderOut(nil)
            return true
        }
        // The popover of the menu bar icon, or a dialog that needs an answer first. Only the About panel is closable.
        guard let window = NSApp.keyWindow as? NSPanel, !window.styleMask.contains(.closable) else { return false }
        dismissPopover?()
        return true
    }

    private func makePanel() -> NSPanel {
        let panel = KeyPanel(
            contentRect: CGRect(origin: .zero, size: controller.settings.popoverSize.size),
            styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: true)
        panel.title = String(localized: "menuBar.title")
        panel.setAccessibilitySubrole(.dialog)
        panel.level = .popUpMenu
        panel.collectionBehavior = [.moveToActiveSpace, .fullScreenAuxiliary]
        panel.isOpaque = false
        panel.backgroundColor = .clear
        panel.hasShadow = true
        panel.isReleasedWhenClosed = false

        let background = NSVisualEffectView()
        background.material = .popover
        background.state = .active
        background.wantsLayer = true
        background.layer?.cornerRadius = 16
        background.layer?.masksToBounds = true
        panel.contentView = background

        let content = NSHostingView(rootView: PopoverView(controller: controller, openSetup: { [openSetup] in openSetup() })
            .background(WindowVisibility { [controller] in controller.popoverDidOpen() })
            .onGeometryChange(for: CGSize.self) { $0.size } action: { [weak self] in self?.place($0) })
        content.sizingOptions = []
        content.frame = background.bounds
        content.autoresizingMask = [.width, .height]
        background.addSubview(content)
        return panel
    }

    /// Puts the panel under the menu bar icon, on the screen in use.
    private func place(_ size: CGSize) {
        guard let screen = (panel.isVisible ? panel.screen : nil) ?? NSScreen.main else { return }
        let icon = NSApp.windows.first { $0.statusBarButton != nil }
        // Menu bar icons keep their distance to the right edge on every screen.
        let inset = icon.flatMap { icon in icon.screen.map { $0.frame.maxX - icon.frame.minX } } ?? size.width
        panel.setFrame(
            Self.frame(size: size, iconX: screen.frame.maxX - inset, visible: screen.visibleFrame), display: true)
    }

    static func frame(size: CGSize, iconX: CGFloat, visible: CGRect) -> CGRect {
        let x = max(visible.minX, min(iconX, visible.maxX - size.width))
        // The same gap to the menu bar as the popover.
        return CGRect(x: x, y: visible.maxY - 4 - size.height, width: size.width, height: size.height)
    }
}

/// Closes on Escape and on a click outside, like the popover.
private final class KeyPanel: NSPanel {
    override var canBecomeKey: Bool { true }

    override func resignKey() {
        super.resignKey()
        orderOut(nil)
    }

    override func cancelOperation(_ sender: Any?) { orderOut(nil) }
}
