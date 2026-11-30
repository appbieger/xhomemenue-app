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
    var popoverSize: PopoverSize { didSet { defaults.set(popoverSize.rawValue, forKey: "popoverSize") } }
    var openMode: OpenMode { didSet { defaults.set(openMode.rawValue, forKey: "openMode") } }
    var lastPath: String? { didSet { defaults.set(lastPath, forKey: "lastPath") } }
    var fixedPath: String? { didSet { defaults.set(fixedPath, forKey: "fixedPath") } }
    var dashboards: [Dashboard] {
        didSet { defaults.set(try? JSONEncoder().encode(dashboards), forKey: "dashboards") }
    }

    var setupProgress: SetupProgress? {
        didSet { defaults.set(setupProgress.flatMap { try? JSONEncoder().encode($0) }, forKey: "setupProgress") }
    }

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        internalAddress = defaults.string(forKey: "internalAddress")
        externalAddress = defaults.string(forKey: "externalAddress")
        isDemo = defaults.bool(forKey: "isDemo")
        popoverSize = defaults.string(forKey: "popoverSize").flatMap(PopoverSize.init) ?? .medium
        openMode = defaults.string(forKey: "openMode").flatMap(OpenMode.init) ?? .last
        lastPath = defaults.string(forKey: "lastPath")
        fixedPath = defaults.string(forKey: "fixedPath")
        dashboards = defaults.data(forKey: "dashboards")
            .flatMap { try? JSONDecoder().decode([Dashboard].self, from: $0) } ?? []
        setupProgress = defaults.data(forKey: "setupProgress")
            .flatMap { try? JSONDecoder().decode(SetupProgress.self, from: $0) }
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
        setupProgress = nil
    }
}
