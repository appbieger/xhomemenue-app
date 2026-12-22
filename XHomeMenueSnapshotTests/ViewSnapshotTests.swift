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
        try assertSettingsSnapshots(\.generalTab)
    }

    func testSettingsConnection() throws {
        controller.settings.homeNetworks = [
            HomeNetwork(kind: .wired, identifier: "00:00:5e:00:53:01", name: "Ethernet"),
        ]
        try assertSettingsSnapshots(\.connectionTab)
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

    /// Leaves out the tab bar, which AppKit draws differently on the CI runner's 1x display.
    private func assertSettingsSnapshots(
        _ tab: KeyPath<SettingsView, some View>, testName: String = #function
    ) throws {
        let settings = SettingsView(controller: controller, isLoginItem: { false })
        try assertSnapshots(
            settings[keyPath: tab].frame(width: 520).fixedSize(horizontal: false, vertical: true),
            testName: testName)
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
