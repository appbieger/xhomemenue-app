import ServiceManagement
import SwiftUI

struct SetupView: View {
    @Bindable var model: SetupModel
    @State private var launchesAtLogin: Bool
    private let isLoginItem: () -> Bool

    init(model: SetupModel, isLoginItem: @escaping () -> Bool = { SMAppService.mainApp.status == .enabled }) {
        self.model = model
        self.isLoginItem = isLoginItem
        _launchesAtLogin = State(initialValue: isLoginItem())
    }

    var body: some View {
        VStack(spacing: 0) {
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .padding(model.step == .signIn || model.step == .externalSignIn ? 0 : 24)
            Divider()
            HStack {
                Button("setup.back") { model.back() }
                    .disabled(!model.canGoBack)
                Spacer()
                if model.step == .welcome {
                    Button("empty.tryDemo") { model.tryDemo() }
                }
                if model.step == .external {
                    Button("setup.skip") { model.skipExternal() }
                }
                Button(model.step == .done ? "setup.finish" : "setup.continue") {
                    Task { await model.next() }
                }
                .keyboardShortcut(.defaultAction)
                .disabled(!model.canContinue)
                .accessibilityIdentifier("setup.continue")
            }
            .padding()
        }
        .frame(width: 560, height: 600)
    }

    @ViewBuilder private var content: some View {
        switch model.step {
        case .welcome:
            VStack(spacing: 16) {
                Image("SetupIcon")
                    .resizable()
                    .frame(width: 64, height: 64)
                    .accessibilityHidden(true)
                Text("setup.welcome.title").font(.largeTitle.bold())
                Text("setup.welcome.text").multilineTextAlignment(.center)
                WelcomePicture()
            }
        case .find:
            VStack(alignment: .leading, spacing: 16) {
                Text("setup.find.title").font(.title.bold())
                Text("setup.find.text")
                List(model.discovery.instances) { instance in
                    Button {
                        model.addressText = instance.address
                    } label: {
                        VStack(alignment: .leading) {
                            Text(instance.name)
                            Text(instance.address).font(.caption).foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
                .overlay {
                    if model.discovery.instances.isEmpty {
                        if model.discovery.foundNothing {
                            Text("setup.find.nothing").multilineTextAlignment(.center).padding()
                        } else {
                            ProgressView("setup.find.searching")
                        }
                    }
                }
                AddressField(title: "setup.find.address", check: model.check, text: $model.addressText) {
                    Task { await model.next() }
                }
            }
            .onAppear { model.discovery.start() }
            .onDisappear { model.discovery.stop() }
        case .signIn, .externalSignIn:
            VStack(spacing: 0) {
                Text(model.signIn.isReady ? "setup.signIn.done" : "setup.signIn.text")
                    .padding(12)
                if case .failed(let error) = model.signIn.state {
                    MessageView(symbol: "exclamationmark.triangle", text: Text(error.message)) {
                        Button("action.retry") { model.signIn.signIn() }
                    }
                    .frame(maxHeight: .infinity)
                } else {
                    WebView(webView: model.signIn.webView)
                }
            }
        case .external:
            VStack(alignment: .leading, spacing: 16) {
                Text("setup.external.title").font(.title.bold())
                Text("setup.external.text")
                AddressField(title: "settings.external", prompt: "https://home.example.com", check: model.check, text: $model.externalText) {
                    Task { await model.next() }
                }
                Spacer()
            }
        case .dashboard:
            VStack(alignment: .leading, spacing: 16) {
                Text("setup.dashboard.title").font(.title.bold())
                Text("setup.dashboard.text")
                DashboardPicker(dashboards: model.controller.settings.dashboards, selection: $model.selectedPath)
                Spacer()
            }
        case .done:
            VStack(spacing: 16) {
                Image("MenuBarIcon").resizable().frame(width: 64, height: 64).accessibilityHidden(true)
                Text("setup.done.title").font(.largeTitle.bold())
                Text("setup.done.text").multilineTextAlignment(.center)
                Toggle("settings.launchAtLogin", isOn: $launchesAtLogin)
                    .onChange(of: launchesAtLogin) { _, isOn in
                        try? isOn ? SMAppService.mainApp.register() : SMAppService.mainApp.unregister()
                        launchesAtLogin = isLoginItem()
                    }
            }
        }
    }
}

/// The popover under the menu bar.
private struct WelcomePicture: View {
    @Environment(\.locale) private var locale

    var body: some View {
        VStack(spacing: 4) {
            HStack {
                Spacer()
                Image("MenuBarIcon")
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 2)
            .background(.quaternary, in: .rect(cornerRadius: 4))
            // ponytail: a copy of docs/screenshots/*/01-popover.png, update it when the popover changes.
            Image(locale.language.languageCode == "de" ? "WelcomePopover-de" : "WelcomePopover-en")
                .resizable()
                .scaledToFit()
                .frame(height: 270)
                .clipShape(.rect(cornerRadius: 8))
                .overlay { RoundedRectangle(cornerRadius: 8).stroke(.separator) }
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .frame(width: 280)
        .accessibilityHidden(true)
    }
}
