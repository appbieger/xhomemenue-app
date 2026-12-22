import AppKit
import SnapshotTesting
import SwiftUI
import XCTest
@testable import XHomeMenue

// To record reference images, see "Tests" in README.md.
@MainActor
final class ViewSnapshotTests: XCTestCase {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!
    private lazy var controller = DashboardController(
        settings: AppSettings(defaults: defaults), trust: CertificateTrust(defaults: defaults))

    func testPopoverEmpty() throws {
        try assertSnapshots(PopoverView(controller: controller))
    }

    func testSettings() throws {
        controller.settings.openMode = .fixed
        controller.settings.customSize = CGSize(width: 450, height: 700)
        controller.settings.shortcut = GlobalShortcut(keyCode: 4, modifiers: [.control, .option], characters: "h")
        try assertSnapshots(SettingsView(controller: controller, isLoginItem: { false }, tab: .general))
    }

    func testSettingsConnection() throws {
        controller.settings.homeNetworks = [
            HomeNetwork(kind: .wired, identifier: "00:00:5e:00:53:01", name: "Ethernet"),
        ]
        try assertSnapshots(SettingsView(controller: controller, isLoginItem: { false }))
    }

    func testPopoverFavorites() throws {
        controller.settings.internalAddress = "http://homeassistant.local:8123"
        controller.settings.dashboards = [
            Dashboard(path: "/lovelace", title: "Home", views: []),
            Dashboard(path: "/dashboard-cameras", title: "Cameras", views: []),
        ]
        controller.settings.favorites = ["/lovelace", "/dashboard-cameras"]
        controller.force(.failed(.unreachable(.notAtHome)))
        try assertSnapshots(PopoverView(controller: controller))
    }

    func testSetupWelcome() throws {
        try assertSnapshots(SetupView(model: SetupModel(controller: controller), isLoginItem: { false }))
    }

    func testSetupFind() throws {
        let model = SetupModel(controller: controller)
        model.step = .find
        model.discovery.showSample()
        try assertSnapshots(SetupView(model: model, isLoginItem: { false }))
    }

    func testSetupExternal() throws {
        let model = SetupModel(controller: controller)
        model.step = .external
        try assertSnapshots(SetupView(model: model, isLoginItem: { false }))
    }

    func testSetupDashboard() throws {
        let model = SetupModel(controller: controller)
        model.step = .dashboard
        try assertSnapshots(SetupView(model: model, isLoginItem: { false }))
    }

    func testSetupDone() throws {
        let model = SetupModel(controller: controller)
        model.step = .done
        try assertSnapshots(SetupView(model: model, isLoginItem: { false }))
    }

    private func assertSnapshots(_ content: some View, testName: String = #function) throws {
        for language in ["de", "en"] {
            for (name, appearance) in [("light", NSAppearance.Name.aqua), ("dark", .darkAqua)] {
                let view = NSHostingView(rootView: content
                    .background(Color(nsColor: .windowBackgroundColor))
                    .environment(\.locale, Locale(identifier: language)))
                view.appearance = NSAppearance(named: appearance)
                view.frame.size = view.fittingSize

                // System controls such as switches render slightly differently on the CI runner's 1x display.
                assertSnapshot(
                    of: try render(view), as: .image(precision: 0.999), named: "\(language)-\(name)",
                    testName: testName)
            }
        }
    }

    /// Renders at a fixed 2x scale in sRGB, so images don't depend on the display of the machine.
    private func render(_ view: NSView) throws -> NSImage {
        let size = view.bounds.size
        let bitmap = try XCTUnwrap(NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: Int(size.width) * 2, pixelsHigh: Int(size.height) * 2,
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)?
            .retagging(with: .sRGB))
        bitmap.size = size
        view.layoutSubtreeIfNeeded()
        view.cacheDisplay(in: view.bounds, to: bitmap)
        let image = NSImage(size: size)
        image.addRepresentation(bitmap)
        return image
    }
}
