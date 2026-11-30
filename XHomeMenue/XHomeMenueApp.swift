import SwiftUI

@main
struct XHomeMenueApp: App {
    var body: some Scene {
        MenuBarExtra("menuBar.title", systemImage: "house.fill") {
            PopoverView()
        }
        .menuBarExtraStyle(.window)
    }
}
