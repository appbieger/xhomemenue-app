import Foundation

/// A dashboard or one of its views, identified by its path (ADR 0013).
struct Dashboard: Codable, Hashable, Identifiable, Sendable {
    struct View: Codable, Hashable, Identifiable, Sendable {
        let path: String
        let title: String
        var id: String { path }
    }

    static let defaultPath = "/lovelace"

    let path: String
    let title: String
    let views: [View]
    var id: String { path }
}

enum DashboardPath {
    /// The path to remember for a URL, or `nil` if it isn't a dashboard or view.
    static func remembered(_ url: URL, dashboards: [Dashboard]) -> String? {
        let path = url.path()
        return exists(path, in: dashboards) ? path : nil
    }

    /// Whether the path belongs to a known dashboard. Views aren't checked: dashboards can generate them.
    static func exists(_ path: String, in dashboards: [Dashboard]) -> Bool {
        guard let first = path.split(separator: "/").first else { return false }
        return "/" + first == Dashboard.defaultPath || dashboards.contains { $0.path == "/" + first }
    }

    /// The dashboard or view to save as a favorite for a shown path. The first page inside a dashboard without several
    /// views counts as the dashboard.
    static func favorite(for path: String?, in dashboards: [Dashboard]) -> String? {
        guard let path, let dashboard = dashboards.first(where: { shows($0.path, in: path) }) else { return nil }
        return dashboard.views.count > 1 && dashboard.views.contains { $0.path == path } ? path : dashboard.path
    }

    /// The favorites that still exist, with their titles.
    static func favorites(_ paths: [String], in dashboards: [Dashboard]) -> [Dashboard.View] {
        paths.compactMap { path in
            let title = dashboards.first { $0.path == path }?.title
                ?? dashboards.flatMap(\.views).first { $0.path == path }?.title
            return title.map { Dashboard.View(path: path, title: $0) }
        }
    }

    /// Whether the shown path is the given dashboard or one of its views.
    static func shows(_ path: String, in shown: String?) -> Bool {
        guard let shown else { return false }
        return shown == path || shown.hasPrefix(path + "/")
    }

    /// The path to open, and whether a saved dashboard no longer exists. An empty list means it isn't loaded yet.
    static func start(saved: String?, dashboards: [Dashboard]) -> (path: String, isFallback: Bool) {
        guard let saved else { return (Dashboard.defaultPath, false) }
        guard dashboards.isEmpty || exists(saved, in: dashboards) else { return (Dashboard.defaultPath, true) }
        return (saved, false)
    }
}
