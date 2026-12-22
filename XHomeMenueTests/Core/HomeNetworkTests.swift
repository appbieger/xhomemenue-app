import Foundation
import Testing
@testable import XHomeMenue

@MainActor
struct HomeNetworkTests {
    private let wifi = HomeNetwork(kind: .wifi, identifier: "Home", name: "Home")
    private let cable = HomeNetwork(kind: .wired, identifier: "00:00:5e:00:53:01", name: "LAN")

    @Test func undefinedWithoutHomeNetwork() {
        #expect(HomeNetwork.isHome(saved: [], current: [wifi]) == nil)
    }

    @Test func recognizesHome() {
        #expect(HomeNetwork.isHome(saved: [wifi, cable], current: [cable]) == true)
        #expect(HomeNetwork.isHome(saved: [wifi], current: [cable]) == false)
        #expect(HomeNetwork.isHome(saved: [wifi], current: []) == false)
    }

    @Test func wifiNamedLikeAnAdapterIsNotHome() {
        let fake = HomeNetwork(kind: .wifi, identifier: cable.identifier, name: "Fake")
        #expect(HomeNetwork.isHome(saved: [cable], current: [fake]) == false)
    }

    @Test func recognizesRenamedAdapter() {
        let renamed = HomeNetwork(kind: .wired, identifier: cable.identifier, name: "Dock")
        #expect(HomeNetwork.isHome(saved: [cable], current: [renamed]) == true)
    }

    @Test func controllerStaysOffTheLocalAddressAwayFromHome() async throws {
        let settings = AppSettings(defaults: UserDefaults(suiteName: UUID().uuidString)!)
        settings.internalAddress = "http://home.test:8123"
        settings.homeNetworks = [wifi]
        let controller = DashboardController(settings: settings)
        controller.currentNetworks = { [] }
        controller.open()
        for _ in 0..<50 where controller.state != .failed(.unreachable(.notAtHome)) {
            try await Task.sleep(for: .milliseconds(100))
        }
        #expect(controller.state == .failed(.unreachable(.notAtHome)))
        #expect(controller.webView.url == nil)
    }
}
