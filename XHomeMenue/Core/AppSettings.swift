import Foundation
import Observation

enum PopoverSize: String, CaseIterable, Identifiable, Sendable {
    case small, medium, large
    var id: Self { self }

    var size: CGSize {
        switch self {
        case .small: CGSize(width: 340, height: 480)
        case .medium: CGSize(width: 400, height: 600)
        case .large: CGSize(width: 520, height: 760)
        }
    }

    static let minimum = CGSize(width: 320, height: 320)

    /// Keeps a size usable and on the screen.
    static func clamp(_ size: CGSize, to screen: CGSize) -> CGSize {
        CGSize(
            width: max(minimum.width, min(size.width, screen.width)).rounded(),
            height: max(minimum.height, min(size.height, screen.height)).rounded())
    }
}

enum OpenMode: String, CaseIterable, Identifiable, Sendable {
    case last, fixed
    var id: Self { self }
}

/// Where the user left the setup assistant (ADR 0014).
struct SetupProgress: Codable, Equatable, Sendable {
    var step: SetupModel.Step
    var server: String?
    var externalText: String
    var selectedPath: String?
}

/// The user's settings. Contains no credentials: the web view keeps the session.
@MainActor
@Observable
final class AppSettings {
    @ObservationIgnored private let defaults: UserDefaults

    var internalAddress: String? { didSet { defaults.set(internalAddress, forKey: "internalAddress") } }
    var externalAddress: String? { didSet { defaults.set(externalAddress, forKey: "externalAddress") } }
    var isDemo: Bool { didSet { defaults.set(isDemo, forKey: "isDemo") } }
    /// Choosing a preset discards the custom size.
    var popoverSize: PopoverSize {
        didSet {
            defaults.set(popoverSize.rawValue, forKey: "popoverSize")
            customSize = nil
        }
    }
    /// Set when the user dragged the popover to a size of their own.
    var customSize: CGSize? { didSet { save(customSize, forKey: "customSize") } }
    var shortcut: GlobalShortcut? { didSet { save(shortcut, forKey: "shortcut") } }
    /// Where the internal address may be used. Empty means everywhere (ADR 0019).
    var homeNetworks: [HomeNetwork] { didSet { save(homeNetworks, forKey: "homeNetworks") } }
    /// Paths of dashboards or views, in the order the user added them.
    var favorites: [String] { didSet { defaults.set(favorites, forKey: "favorites") } }
    var openMode: OpenMode { didSet { defaults.set(openMode.rawValue, forKey: "openMode") } }
    var lastPath: String? { didSet { defaults.set(lastPath, forKey: "lastPath") } }
    var fixedPath: String? { didSet { defaults.set(fixedPath, forKey: "fixedPath") } }
    var dashboards: [Dashboard] { didSet { save(dashboards, forKey: "dashboards") } }
    var setupProgress: SetupProgress? { didSet { save(setupProgress, forKey: "setupProgress") } }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        internalAddress = defaults.string(forKey: "internalAddress")
        externalAddress = defaults.string(forKey: "externalAddress")
        isDemo = defaults.bool(forKey: "isDemo")
        popoverSize = defaults.string(forKey: "popoverSize").flatMap(PopoverSize.init) ?? .medium
        openMode = defaults.string(forKey: "openMode").flatMap(OpenMode.init) ?? .last
        lastPath = defaults.string(forKey: "lastPath")
        fixedPath = defaults.string(forKey: "fixedPath")
        favorites = defaults.stringArray(forKey: "favorites") ?? []
        customSize = Self.load("customSize", from: defaults)
        shortcut = Self.load("shortcut", from: defaults)
        homeNetworks = Self.load("homeNetworks", from: defaults) ?? []
        dashboards = Self.load("dashboards", from: defaults) ?? []
        setupProgress = Self.load("setupProgress", from: defaults)
    }

    private func save(_ value: (some Encodable)?, forKey key: String) {
        defaults.set(value.flatMap { try? JSONEncoder().encode($0) }, forKey: key)
    }

    private static func load<Value: Decodable>(_ key: String, from defaults: UserDefaults) -> Value? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }

    var internalServer: ServerAddress? { internalAddress.flatMap { try? ServerAddress($0) } }
    var externalServer: ServerAddress? { externalAddress.flatMap { try? ServerAddress($0) } }
    var isSetUp: Bool { isDemo || internalServer != nil || externalServer != nil }
    var savedPath: String? { openMode == .fixed ? fixedPath : lastPath }

    /// Forgets the instance but keeps preferences such as the popover size.
    func reset() {
        internalAddress = nil
        externalAddress = nil
        isDemo = false
        openMode = .last
        lastPath = nil
        fixedPath = nil
        dashboards = []
        favorites = []
        homeNetworks = []
        setupProgress = nil
    }
}
