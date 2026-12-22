import ServiceManagement
import SwiftUI
import WebKit

struct SettingsView: View {
    let controller: DashboardController
    var openSetup: () -> Void = {}
    var isLoginItem = { SMAppService.mainApp.status == .enabled }

    enum Tab { case connection, general }

    @State var tab = Tab.connection
    @State private var internalText = ""
    @State private var externalText = ""
    @State private var internalCheck = AddressCheck()
    @State private var externalCheck = AddressCheck()
    @State private var launchesAtLogin = false
    @State private var fingerprints: [String: String] = [:]
    @State private var confirmsSignOut = false

    private var settings: AppSettings { controller.settings }

    var body: some View {
        TabView(selection: $tab) {
            connectionTab
                .tabItem { Label("settings.tab.connection", systemImage: "network") }
                .tag(Tab.connection)
            generalTab
                .tabItem { Label("settings.tab.general", systemImage: "gearshape") }
                .tag(Tab.general)
        }
        .frame(width: 520)
        .fixedSize(horizontal: false, vertical: true)
        .onAppear(perform: refresh)
        .confirmationDialog("settings.signOut.question", isPresented: $confirmsSignOut) {
            Button("settings.signOut", role: .destructive) { Task { await signOut() } }
            Button("button.cancel", role: .cancel) {}
        }
    }

    private var connectionTab: some View {
        Form {
            Section("settings.addresses") {
                AddressField(title: "settings.internal", check: internalCheck, text: $internalText) {
                    save(internalText, check: internalCheck, to: \.internalAddress)
                }
                AddressField(title: "settings.external", prompt: "https://home.example.com", check: externalCheck, text: $externalText) {
                    save(externalText, check: externalCheck, to: \.externalAddress)
                }
                Button("settings.saveAddresses") {
                    save(internalText, check: internalCheck, to: \.internalAddress)
                    save(externalText, check: externalCheck, to: \.externalAddress)
                }
                .disabled(!hasChanges || internalCheck.isRunning || externalCheck.isRunning)
            }
            HomeNetworkSection(controller: controller)
            if !fingerprints.isEmpty {
                Section("settings.certificates") {
                    ForEach(fingerprints.sorted(by: <), id: \.key) { name, fingerprint in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(name)
                                Text(fingerprint).font(.caption.monospaced()).foregroundStyle(.secondary)
                            }
                            Spacer()
                            Button("settings.removeCertificate") {
                                controller.trust.remove(name)
                                fingerprints = controller.trust.fingerprints
                                controller.restart()
                            }
                        }
                    }
                }
            }
        }
        .formStyle(.grouped)
    }

    private var generalTab: some View {
        @Bindable var settings = controller.settings
        return Form {
            Section("settings.popover") {
                Picker("settings.openMode", selection: $settings.openMode) {
                    Text("settings.openMode.last").tag(OpenMode.last)
                    Text("settings.openMode.fixed").tag(OpenMode.fixed)
                }
                if settings.openMode == .fixed {
                    DashboardPicker(dashboards: settings.dashboards, selection: $settings.fixedPath)
                }
                Picker("settings.size", selection: size) {
                    Text("settings.size.small").tag(PopoverSize?.some(.small))
                    Text("settings.size.medium").tag(PopoverSize?.some(.medium))
                    Text("settings.size.large").tag(PopoverSize?.some(.large))
                    if settings.customSize != nil {
                        Text("settings.size.custom").tag(PopoverSize?.none)
                    }
                }
                ShortcutField(shortcut: $settings.shortcut)
                Toggle("settings.launchAtLogin", isOn: $launchesAtLogin)
                    .onChange(of: launchesAtLogin) { _, isOn in setLaunchAtLogin(isOn) }
            }
            Section {
                Button("settings.openSetup", action: openSetup)
                if settings.isDemo {
                    Button("settings.leaveDemo") {
                        settings.isDemo = false
                        controller.restart()
                    }
                }
                Button("settings.signOut", role: .destructive) { confirmsSignOut = true }
                    .disabled(!settings.isSetUp || settings.isDemo)
            }
        }
        .formStyle(.grouped)
    }

    /// `nil` stands for the custom size.
    private var size: Binding<PopoverSize?> {
        Binding {
            settings.customSize == nil ? settings.popoverSize : nil
        } set: {
            if let size = $0 { settings.popoverSize = size }
        }
    }

    private var hasChanges: Bool {
        internalText != (settings.internalAddress ?? "") || externalText != (settings.externalAddress ?? "")
    }

    private func refresh() {
        internalText = settings.internalAddress ?? ""
        externalText = settings.externalAddress ?? ""
        launchesAtLogin = isLoginItem()
        fingerprints = controller.trust.fingerprints
    }

    private func save(_ text: String, check: AddressCheck, to keyPath: ReferenceWritableKeyPath<AppSettings, String?>) {
        let old = settings[keyPath: keyPath]
        guard text != (old ?? "") else { return }
        Task {
            var new: String?
            if !text.trimmingCharacters(in: .whitespaces).isEmpty {
                guard let address = await check.run(text) else { return }
                new = address.url.absoluteString
            }
            settings[keyPath: keyPath] = new
            if new != nil { settings.isDemo = false }
            // The session of the old address must not be reused.
            if let old, old != new, let server = try? ServerAddress(old) {
                await WebSession.remove(hosts: [server.host])
            }
            refresh()
            controller.restart()
        }
    }

    private func setLaunchAtLogin(_ isOn: Bool) {
        guard isOn != isLoginItem() else { return }
        do {
            if isOn { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
        } catch {
            launchesAtLogin = isLoginItem()
        }
    }

    private func signOut() async {
        let servers = [settings.internalServer, settings.externalServer].compactMap(\.self)
        settings.reset()
        for server in servers { controller.trust.remove("\(server.host):\(server.port)") }
        controller.restart()
        await WebSession.remove(hosts: servers.map(\.host))
        refresh()
    }
}

struct DashboardPicker: View {
    let dashboards: [Dashboard]
    @Binding var selection: String?

    var body: some View {
        Picker("settings.dashboard", selection: $selection) {
            Text("settings.dashboard.none").tag(String?.none)
            ForEach(dashboards) { dashboard in
                Text(dashboard.title).tag(String?.some(dashboard.path))
                ForEach(dashboard.views.count > 1 ? dashboard.views : []) { view in
                    Text(verbatim: "\(dashboard.title) – \(view.title)").tag(String?.some(view.path))
                }
            }
        }
    }
}

enum WebSession {
    /// Removes everything the web view stored for these hosts.
    @MainActor
    static func remove(hosts: [String]) async {
        let store = WKWebsiteDataStore.default()
        let types = WKWebsiteDataStore.allWebsiteDataTypes()
        let records = await store.dataRecords(ofTypes: types).filter { record in
            hosts.contains { belongs($0, to: record.displayName) }
        }
        await store.removeData(ofTypes: types, for: records)
    }

    /// WebKit groups website data by registrable domain, for example `example.com` for `home.example.com`.
    nonisolated static func belongs(_ host: String, to domain: String) -> Bool {
        host == domain || host.hasSuffix("." + domain)
    }
}
