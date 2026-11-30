import SwiftUI

@main
struct XHomeMenueApp: App {
    @State private var dashboard = DashboardModel(
        url: DashboardURL.current(environment: ProcessInfo.processInfo.environment))

    var body: some Scene {
        MenuBarExtra {
            PopoverView {
                DashboardWebView(model: dashboard)
            }
        } label: {
            // The label gives VoiceOver the app name instead of the image name.
            Image("MenuBarIcon", label: Text("menuBar.title"))
        }
        .menuBarExtraStyle(.window)
    }
}
