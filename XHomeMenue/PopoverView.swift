import SwiftUI

struct PopoverView: View {
    let controller: DashboardController
    var openSetup: () -> Void = {}

    /// The size while the user drags the handle, and where the drag started.
    @State private var draggedSize: CGSize?
    @State private var dragStart: (mouse: CGPoint, size: CGSize)?

    private var settings: AppSettings { controller.settings }

    private var size: CGSize {
        PopoverSize.clamp(
            draggedSize ?? settings.customSize ?? settings.popoverSize.size, to: controller.screenSize)
    }

    private var favorites: [Dashboard.View] {
        settings.isDemo ? [] : DashboardPath.favorites(settings.favorites, in: settings.dashboards)
    }

    var body: some View {
        VStack(spacing: 0) {
            header
            if !favorites.isEmpty { favoritesBar }
            Divider()
            content
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            Divider()
            footer
        }
        .frame(width: size.width, height: size.height)
    }

    private var header: some View {
        HStack {
            Button("popover.back", systemImage: "chevron.backward") { controller.goBack() }
                .keyboardShortcut("[")
                .disabled(!controller.canGoBack || controller.state != .showing)
                .accessibilityIdentifier("popover.back")
            Button("popover.forward", systemImage: "chevron.forward") { controller.goForward() }
                .keyboardShortcut("]")
                .disabled(!controller.canGoForward || controller.state != .showing)
                .accessibilityIdentifier("popover.forward")
            if settings.isDemo || !settings.isSetUp {
                Text("menuBar.title").font(.headline)
            } else {
                dashboardPicker
            }
            Spacer()
            Button("popover.reload", systemImage: "arrow.clockwise") { controller.reload() }
                .disabled(!settings.isSetUp)
            Button("popover.openInBrowser", systemImage: "arrow.up.forward.square") {
                if let url = controller.webView.url { NSWorkspace.shared.open(url) }
            }
            .disabled(settings.isDemo || controller.state != .showing)
            SettingsLink { Label("popover.settings", systemImage: "gearshape") }
                .simultaneousGesture(TapGesture().onEnded { NSApp.activate() })
                .accessibilityIdentifier("popover.settings")
            Menu("popover.more", systemImage: "ellipsis.circle") {
                Button("popover.feedback") { NSWorkspace.shared.open(Feedback.url()) }
                Divider()
                Button("popover.quit") { NSApplication.shared.terminate(nil) }
                    .keyboardShortcut("q")
            }
            .menuStyle(.borderlessButton)
            .menuIndicator(.hidden)
            .fixedSize()
            .accessibilityIdentifier("popover.more")
        }
        .labelStyle(.iconOnly)
        .buttonStyle(.borderless)
        .padding(8)
    }

    private var favoritesBar: some View {
        let current = DashboardPath.favorite(for: controller.currentPath, in: settings.dashboards)
        return ScrollView(.horizontal) {
            HStack(spacing: 4) {
                ForEach(Array(favorites.enumerated()), id: \.element.id) { index, favorite in
                    let isCurrent = favorite.path == current
                    Button(favorite.title) { controller.show(path: favorite.path) }
                        .keyboardShortcut(index < 9 ? KeyboardShortcut(KeyEquivalent(Character("\(index + 1)"))) : nil)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 3)
                        .background(isCurrent ? AnyShapeStyle(.selection) : AnyShapeStyle(.quaternary), in: .capsule)
                        .accessibilityAddTraits(isCurrent ? .isSelected : [])
                }
            }
            .padding(.horizontal, 8)
        }
        .scrollIndicators(.never)
        .buttonStyle(.plain)
        .padding(.bottom, 8)
        .accessibilityIdentifier("popover.favorites")
    }

    private var dashboardPicker: some View {
        Menu(title(of: controller.currentPath)) {
            ForEach(settings.dashboards) { dashboard in
                if dashboard.views.count > 1 {
                    Menu(dashboard.title) {
                        ForEach(dashboard.views) { view in
                            Button(view.title) { controller.show(path: view.path) }
                        }
                    }
                } else {
                    Button(dashboard.title) { controller.show(path: dashboard.path) }
                }
            }
            if let path = DashboardPath.favorite(for: controller.currentPath, in: settings.dashboards) {
                Divider()
                if settings.favorites.contains(path) {
                    Button("popover.removeFavorite") { settings.favorites.removeAll { $0 == path } }
                } else {
                    Button("popover.addFavorite") { settings.favorites.append(path) }
                }
            }
        }
        .menuStyle(.borderlessButton)
        .fixedSize()
        .disabled(settings.dashboards.isEmpty)
        .accessibilityLabel(Text("popover.dashboard"))
        .accessibilityIdentifier("popover.dashboardPicker")
    }

    @ViewBuilder private var content: some View {
        switch controller.state {
        case .empty:
            MessageView(symbol: "house", text: Text("empty.message")) {
                SettingsLink { Text("empty.openSettings") }
                    .simultaneousGesture(TapGesture().onEnded { NSApp.activate() })
                Button("empty.tryDemo") {
                    settings.isDemo = true
                    controller.restart()
                }
                Button("empty.setUp") { openSetup() }
                    .buttonStyle(.borderedProminent)
            }
        case .connecting:
            ProgressView("popover.connecting")
        case .showing:
            VStack(spacing: 0) {
                if controller.showsFallbackNotice {
                    HStack {
                        Text("popover.fallbackNotice").font(.callout)
                        Spacer()
                        Button("button.ok") { controller.showsFallbackNotice = false }
                    }
                    .padding(8)
                }
                WebView(webView: controller.webView)
            }
        case .failed(let error):
            MessageView(symbol: "exclamationmark.triangle", text: Text(error.message)) {
                action(for: error)
            }
        }
    }

    @ViewBuilder private func action(for error: RuntimeError) -> some View {
        switch error.action {
        case .signIn:
            Button("action.signIn") { controller.signIn() }
        case .retry:
            Button("action.retry") { controller.open() }
        case .reload:
            Button("action.reload") { controller.reload() }
        case .openSettings:
            SettingsLink { Text("empty.openSettings") }
                .simultaneousGesture(TapGesture().onEnded { NSApp.activate() })
        case .reviewCertificate:
            Button("action.reviewCertificate") {
                if case .certificate(let issue) = error, CertificatePrompt.userTrusts(issue) {
                    controller.trustCertificate(issue)
                }
            }
        }
    }

    private var footer: some View {
        HStack {
            Group {
                switch controller.connection {
                case .local: Label("connection.local", systemImage: "house")
                case .external: Label("connection.external", systemImage: "globe")
                case .demo: Label("connection.demo", systemImage: "play.circle")
                case nil: Text("connection.none")
                }
            }
            .accessibilityIdentifier("popover.connection")
            Spacer()
            resizeHandle
        }
        .font(.caption)
        .foregroundStyle(.secondary)
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
    }

    private var resizeHandle: some View {
        let handle = Image(systemName: "arrow.up.left.and.arrow.down.right")
            .padding(4)
            .contentShape(.rect)
            .gesture(
                // The popover moves while it grows, so only the position on the screen is reliable.
                DragGesture(minimumDistance: 1, coordinateSpace: .global)
                    .onChanged { _ in
                        let mouse = NSEvent.mouseLocation
                        let start = dragStart ?? (mouse, size)
                        dragStart = start
                        draggedSize = PopoverSize.clamp(
                            CGSize(
                                width: start.size.width + mouse.x - start.mouse.x,
                                height: start.size.height + start.mouse.y - mouse.y),
                            to: controller.screenSize)
                    }
                    .onEnded { _ in
                        settings.customSize = draggedSize
                        draggedSize = nil
                        dragStart = nil
                    }
            )
            .padding(-4)
            .help("popover.resize")
            .accessibilityLabel(Text("popover.resize"))
            .accessibilityIdentifier("popover.resize")
        return Group {
            if #available(macOS 15, *) {
                handle.pointerStyle(.frameResize(position: .bottomTrailing))
            } else {
                handle
            }
        }
    }

    private func title(of path: String?) -> String {
        for dashboard in settings.dashboards {
            if let view = dashboard.views.first(where: { $0.path == path }) { return view.title }
            if let path, path == dashboard.path || path.hasPrefix(dashboard.path + "/") { return dashboard.title }
        }
        return String(localized: "popover.dashboard")
    }
}

/// A short explanation with the actions that help.
struct MessageView<Actions: View>: View {
    let symbol: String
    let text: Text
    @ViewBuilder let actions: Actions

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: symbol)
                .font(.largeTitle)
                .foregroundStyle(.secondary)
                .accessibilityHidden(true)
            text.multilineTextAlignment(.center)
            VStack { actions }
        }
        .padding(24)
    }
}
