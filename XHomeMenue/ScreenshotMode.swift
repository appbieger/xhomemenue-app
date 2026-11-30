#if DEBUG
import AppKit

/// Forces app states that only the UI tests use for the user guide (ADR 0015). Not part of release builds.
@MainActor
enum ScreenshotMode {
    static let screen = ProcessInfo.processInfo.environment["XHM_SCREEN"]

    /// Settings that never touch the user's own.
    static func makeSettings() -> AppSettings {
        let suite = "ScreenshotMode"
        let defaults = UserDefaults(suiteName: suite)!
        defaults.removePersistentDomain(forName: suite)
        let settings = AppSettings(defaults: defaults)
        switch screen {
        case "popover":
            settings.isDemo = true
        case "empty-state", "setup-welcome", "setup-find", "setup-certificate":
            break
        default:
            settings.internalAddress = "http://homeassistant.local:8123"
            settings.externalAddress = "https://home.example.com"
            settings.dashboards = [
                Dashboard(path: "/lovelace", title: String(localized: "dashboard.default"), views: []),
                Dashboard(path: "/dashboard-cameras", title: "Cameras", views: []),
                Dashboard(path: "/dashboard-energy", title: "Energy", views: []),
            ]
        }
        return settings
    }

    static func apply(to controller: DashboardController, setup: SetupModel, showSetup: () -> Void) {
        switch ProcessInfo.processInfo.environment["XHM_APPEARANCE"] {
        case "light": NSApp.appearance = NSAppearance(named: .aqua)
        case "dark": NSApp.appearance = NSAppearance(named: .darkAqua)
        default: break
        }
        switch screen {
        case "setup-welcome": showSetup()
        case "setup-find":
            setup.step = .find
            setup.discovery.showSample()
            showSetup()
        case "setup-dashboard":
            setup.step = .dashboard
            showSetup()
        case "setup-done":
            setup.step = .done
            showSetup()
        case "setup-certificate":
            Task {
                _ = CertificatePrompt.userTrusts(CertificateIssue(
                    problem: .untrusted, host: "homeassistant.local", port: 8123, subject: "homeassistant.local",
                    validFrom: Date(timeIntervalSince1970: 1_796_000_000),
                    validUntil: Date(timeIntervalSince1970: 1_827_500_000),
                    fingerprint: Array(repeating: "AB:CD:EF:12", count: 8).joined(separator: ":")))
            }
        case "error-unreachable": controller.force(.failed(.unreachable(.noAnswer)))
        case "error-sign-in-expired": controller.force(.failed(.signInExpired), connection: .local)
        case "dashboard-picker", "settings": controller.force(.showing, connection: .local)
        default: break
        }
    }
}
#endif
