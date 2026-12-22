import Foundation
import Testing
@testable import XHomeMenue

struct DashboardPathTests {
    private let dashboards = [Dashboard(path: "/dashboard-cameras", title: "Cameras", views: [])]

    @Test(arguments: [
        ("https://ha.test/lovelace/0", "/lovelace/0"),
        ("https://ha.test/dashboard-cameras/front?edit=1", "/dashboard-cameras/front"),
        ("https://ha.test/config/integrations", nil),
        ("https://ha.test/profile", nil),
        ("https://ha.test/auth/authorize?client_id=x", nil),
        ("https://ha.test/", nil),
        ("https://ha.test/dashboard-unknown/0", nil),
    ])
    func remembersOnlyDashboards(url: String, expected: String?) {
        #expect(DashboardPath.remembered(URL(string: url)!, dashboards: dashboards) == expected)
    }

    @Test func opensSavedDashboard() {
        let start = DashboardPath.start(saved: "/dashboard-cameras/front", dashboards: dashboards)
        #expect(start == ("/dashboard-cameras/front", false))
    }

    @Test func fallsBackForDeletedDashboard() {
        #expect(DashboardPath.start(saved: "/dashboard-old/0", dashboards: dashboards) == ("/lovelace", true))
    }

    @Test func keepsSavedDashboardWhileListIsUnknown() {
        #expect(DashboardPath.start(saved: "/dashboard-old/0", dashboards: []) == ("/dashboard-old/0", false))
    }

    @Test(arguments: [
        ("/a-b", "/a-b", true), ("/a-b", "/a-b/0", true), ("/a-b", "/a-bc", false), ("/a-b/0", "/a-b/1", false),
        ("/a-b", nil, false),
    ])
    func recognizesShownDashboard(path: String, shown: String?, expected: Bool) {
        #expect(DashboardPath.shows(path, in: shown) == expected)
    }

    @Test func opensDefaultWithoutSavedDashboard() {
        #expect(DashboardPath.start(saved: nil, dashboards: dashboards) == ("/lovelace", false))
    }

    private let withViews = [
        Dashboard(path: "/a-b", title: "A", views: [
            .init(path: "/a-b/0", title: "First"), .init(path: "/a-b/1", title: "Second"),
        ]),
        Dashboard(path: "/c-d", title: "C", views: [.init(path: "/c-d/0", title: "Only")]),
    ]

    @Test(arguments: [
        ("/a-b/1", "/a-b/1"), ("/a-b", "/a-b"), ("/a-b/subview", "/a-b"), ("/c-d/0", "/c-d"), ("/x-y", nil), (nil, nil),
    ])
    func findsFavoriteForShownPath(shown: String?, expected: String?) {
        #expect(DashboardPath.favorite(for: shown, in: withViews) == expected)
    }

    @Test func hidesDeletedFavoritesAndKeepsTheOrder() {
        let favorites = DashboardPath.favorites(["/c-d", "/deleted/0", "/a-b/1"], in: withViews)
        #expect(favorites.map(\.title) == ["C", "Second"])
    }
}

@MainActor
struct AppSettingsTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!

    @Test func persists() {
        let settings = AppSettings(defaults: defaults)
        settings.internalAddress = "http://home.test:8123"
        settings.popoverSize = .large
        settings.lastPath = "/lovelace/1"
        settings.dashboards = [Dashboard(path: "/a-b", title: "A", views: [.init(path: "/a-b/0", title: "V")])]

        let loaded = AppSettings(defaults: defaults)
        #expect(loaded.internalServer?.port == 8123)
        #expect(loaded.popoverSize == .large)
        #expect(loaded.lastPath == "/lovelace/1")
        #expect(loaded.dashboards == settings.dashboards)
        #expect(loaded.isSetUp)
    }

    @Test func openModeSelectsSavedPath() {
        let settings = AppSettings(defaults: defaults)
        settings.lastPath = "/lovelace/1"
        settings.fixedPath = "/lovelace/2"
        #expect(settings.savedPath == "/lovelace/1")
        settings.openMode = .fixed
        #expect(settings.savedPath == "/lovelace/2")
    }

    @Test func resetForgetsInstanceButKeepsPreferences() {
        let settings = AppSettings(defaults: defaults)
        settings.externalAddress = "https://away.test"
        settings.lastPath = "/lovelace/1"
        settings.popoverSize = .small
        settings.reset()

        #expect(!AppSettings(defaults: defaults).isSetUp)
        #expect(settings.lastPath == nil)
        #expect(settings.popoverSize == .small)
    }

    @Test func persistsStageTwoSettings() throws {
        let settings = AppSettings(defaults: defaults)
        settings.favorites = ["/a-b"]
        settings.customSize = CGSize(width: 444, height: 555)
        settings.homeNetworks = [HomeNetwork(kind: .wifi, identifier: "Test", name: "Test")]
        settings.shortcut = try #require(GlobalShortcut(keyCode: 4, modifiers: [.command, .shift], characters: "h"))

        let loaded = AppSettings(defaults: defaults)
        #expect(loaded.favorites == ["/a-b"])
        #expect(loaded.customSize == CGSize(width: 444, height: 555))
        #expect(loaded.homeNetworks == settings.homeNetworks)
        #expect(loaded.shortcut == settings.shortcut)

        settings.reset()
        let reset = AppSettings(defaults: defaults)
        #expect(reset.favorites.isEmpty)
        #expect(reset.homeNetworks.isEmpty)
        #expect(reset.customSize != nil)
        #expect(reset.shortcut != nil)
    }

    @Test func presetDiscardsCustomSize() {
        let settings = AppSettings(defaults: defaults)
        settings.customSize = CGSize(width: 444, height: 555)
        settings.popoverSize = .medium
        #expect(AppSettings(defaults: defaults).customSize == nil)
    }

    @Test(arguments: [
        (CGSize(width: 500, height: 500), CGSize(width: 500, height: 500)),
        (CGSize(width: 10, height: -5), PopoverSize.minimum),
        (CGSize(width: 9999, height: 9999), CGSize(width: 1280, height: 720)),
    ])
    func clampsSize(size: CGSize, expected: CGSize) {
        #expect(PopoverSize.clamp(size, to: CGSize(width: 1280, height: 720)) == expected)
    }
}
