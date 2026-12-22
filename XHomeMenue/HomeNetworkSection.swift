import SwiftUI

/// The networks in which the app may use the local address (ADR 0019).
struct HomeNetworkSection: View {
    let controller: DashboardController
    var location = LocationAccess.shared

    @State private var error: LocalizedStringKey?

    private var settings: AppSettings { controller.settings }

    var body: some View {
        Section {
            ForEach(settings.homeNetworks) { network in
                HStack {
                    Label {
                        VStack(alignment: .leading) {
                            Text(network.name)
                            if network.kind == .wired {
                                Text(network.identifier).font(.caption.monospaced()).foregroundStyle(.secondary)
                            }
                        }
                    } icon: {
                        Image(systemName: network.kind == .wifi ? "wifi" : "cable.connector")
                    }
                    Spacer()
                    Button("settings.removeCertificate") {
                        settings.homeNetworks.removeAll { $0.id == network.id }
                        controller.open()
                    }
                }
            }
            Button("settings.homeNetwork.add", action: add)
            if let error {
                Text(error).font(.callout).foregroundStyle(.red)
            }
            if needsLocation {
                VStack(alignment: .leading) {
                    Text("settings.homeNetwork.locationDenied").font(.callout).foregroundStyle(.red)
                    Button("settings.homeNetwork.openLocationSettings") {
                        NSWorkspace.shared.open(
                            URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_LocationServices")!)
                    }
                }
            }
        } header: {
            Text("settings.homeNetwork")
        } footer: {
            Text("settings.homeNetwork.text")
                .font(.callout)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }

    /// Without the permission, the app can't recognize a saved Wi-Fi and never uses the local address.
    private var needsLocation: Bool {
        location.isDenied || (!location.isAllowed && settings.homeNetworks.contains { $0.kind == .wifi })
    }

    private func add() {
        error = nil
        // A cable needs no permission.
        guard HomeNetwork.isOnWiFi else { return addCurrent() }
        location.request { addCurrent() }
    }

    private func addCurrent() {
        let current = controller.currentNetworks()
        if current.isEmpty, !needsLocation { error = "settings.homeNetwork.none" }
        settings.homeNetworks += current.filter { !settings.homeNetworks.map(\.id).contains($0.id) }
        controller.open()
    }
}
