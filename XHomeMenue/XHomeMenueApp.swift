import SwiftUI

@main
struct XHomeMenueApp: App {
    @State private var dashboard = DashboardModel(
        url: DashboardURL.current(environment: ProcessInfo.processInfo.environment))

    var body: some Scene {
        MenuBarExtra("menuBar.title", image: "MenuBarIcon") {
            PopoverView {
                DashboardWebView(model: dashboard)
            }
        }
        .menuBarExtraStyle(.window)
    }
}
