import AppKit
import Network
import Observation
import WebKit

/// Owns the web view and decides what it shows. Lives as long as the app, so the dashboard keeps its state while the
/// popover is closed.
@MainActor
@Observable
final class DashboardController: NSObject {
    enum State: Equatable {
        case empty, connecting, showing, failed(RuntimeError)
    }

    var state = State.empty
    private(set) var connection: ConnectionKind?
    /// Whether the signed-in frontend has loaded.
    private(set) var isReady = false
    /// Set when a saved dashboard no longer exists.
    var showsFallbackNotice = false
    private(set) var suggestedExternalURL: String?
    private(set) var currentPath: String?
    private(set) var canGoBack = false
    private(set) var canGoForward = false
    /// The usable area of the screen the popover opens on.
    private(set) var screenSize = NSScreen.main?.visibleFrame.size ?? PopoverSize.large.size

    @ObservationIgnored let settings: AppSettings
    @ObservationIgnored let trust: CertificateTrust
    /// Lets tests set the network.
    @ObservationIgnored var currentNetworks = HomeNetwork.current
    @ObservationIgnored private var server: ServerAddress?
    /// Whether the web view holds a page from the internal address, also while an error covers it.
    @ObservationIgnored private var holdsLocalPage = false
    @ObservationIgnored private var isForced = false
    @ObservationIgnored private var showsDemo = false
    @ObservationIgnored private var allowsSignIn = false
    @ObservationIgnored private var hasReloadedAfterCrash = false
    @ObservationIgnored private var openTask: Task<Void, Never>?
    @ObservationIgnored private var loadTask: Task<Void, Never>?
    @ObservationIgnored private var retryTask: Task<Void, Never>?
    @ObservationIgnored private var observations: [NSKeyValueObservation] = []
    @ObservationIgnored private var monitor: NWPathMonitor?

    @ObservationIgnored private(set) lazy var webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        if let script = DashboardStyle.userScript() {
            configuration.userContentController.addUserScript(script)
        }
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.navigationDelegate = self
        webView.uiDelegate = self
        observations = [
            webView.observe(\.url) { [weak self] _, _ in
                Task { @MainActor in
                    self?.urlDidChange()
                    self?.updateHistory()
                }
            },
            webView.observe(\.canGoBack) { [weak self] _, _ in Task { @MainActor in self?.updateHistory() } },
            webView.observe(\.canGoForward) { [weak self] _, _ in Task { @MainActor in self?.updateHistory() } },
        ]
        return webView
    }()

    init(settings: AppSettings, trust: CertificateTrust = CertificateTrust()) {
        self.settings = settings
        self.trust = trust
    }

    var isSigningIn: Bool { allowsSignIn }

    // MARK: Opening

    /// Called every time the popover opens.
    func popoverDidOpen() {
        if let size = NSScreen.main?.visibleFrame.size, size != screenSize { screenSize = size }
        // "Always this dashboard" means every time, not only after a launch.
        if settings.openMode == .fixed, let path = settings.fixedPath, isReady, !allowsSignIn, state == .showing,
           !DashboardPath.shows(path, in: currentPath) {
            show(path: path)
        }
        open()
    }

    /// Checks the connection and loads the dashboard if needed.
    func open() {
        guard !isForced else { return }
        startMonitoringNetwork()
        retryTask?.cancel()
        guard openTask == nil else { return }
        openTask = Task {
            await openNow()
            // A canceled task has been replaced already.
            if !Task.isCancelled { openTask = nil }
        }
    }

    /// Starts over, for example after the address changed.
    func restart() {
        openTask?.cancel()
        openTask = nil
        loadTask?.cancel()
        server = nil
        showsDemo = false
        allowsSignIn = false
        connection = nil
        currentPath = nil
        isReady = false
        showsFallbackNotice = false
        open()
    }

    func reload() {
        guard let server, !settings.isDemo else { return restart() }
        load(webView.url.flatMap { PageKind($0, server: server) == .dashboard ? $0 : nil } ?? startURL(server))
    }

    func goBack() {
        if canGoBack { webView.goBack() }
    }

    func goForward() {
        if canGoForward { webView.goForward() }
    }

    private func updateHistory() {
        let history = webView.backForwardList
        canGoBack = webView.canGoBack && PageKind.isNavigable(history.backItem?.url, server: server)
        canGoForward = webView.canGoForward && PageKind.isNavigable(history.forwardItem?.url, server: server)
    }

    func show(path: String) {
        guard let server else { return }
        guard isReady, !allowsSignIn, state == .showing else { return load(server.url(path: path)) }
        Task {
            if await HomeAssistantPage.navigate(webView, to: path) { return }
            load(server.url(path: path))
        }
    }

    /// Shows the sign-in page in the web view.
    func signIn(to address: ServerAddress? = nil) {
        guard let target = address ?? server else { return open() }
        server = target
        allowsSignIn = true
        load(target.url(path: "/"))
    }

    func trustCertificate(_ issue: CertificateIssue) {
        trust.trust(issue)
        restart()
    }

    #if DEBUG
    /// Shows a state without a server, for the screenshots of the user guide.
    func force(_ state: State, connection: ConnectionKind? = nil) {
        self.state = state
        self.connection = connection
        currentPath = Dashboard.defaultPath
        isForced = true
        if state == .showing {
            let url = DemoDashboard.url()
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        }
    }
    #endif

    private func openNow() async {
        if settings.isDemo { return openDemo() }
        guard settings.isSetUp else {
            state = .empty
            return
        }
        // Without a home network there is nothing to ask macOS for.
        let isHome = settings.homeNetworks.isEmpty
            ? nil : HomeNetwork.isHome(saved: settings.homeNetworks, current: currentNetworks())
        if isHome == false, holdsLocalPage { unload() }
        if server == nil { state = .connecting }
        do {
            let trust = trust
            let choice = try await AddressSwitch.choose(
                internal: settings.internalServer, external: settings.externalServer, isHome: isHome
            ) { (address) async throws(ConnectionError) in
                try await ServerCheck(trust: trust, timeout: address.isLocal ? 3 : 10).run(address)
            }
            guard !Task.isCancelled else { return }
            connection = choice.kind
            var needsLoad = server != choice.address
            if case .failed(let error) = state, error != .signInExpired { needsLoad = true }
            guard needsLoad else { return }
            // Keep the view when switching between the internal and external address.
            let path = currentPath
            server = choice.address
            holdsLocalPage = choice.kind == .local
            allowsSignIn = false
            load(path.map { choice.address.url(path: $0) } ?? startURL(choice.address))
        } catch {
            guard !Task.isCancelled else { return }
            connection = nil
            fail(RuntimeError(error))
        }
    }

    /// Closes the page, so it doesn't reconnect to the internal address in a foreign network (ADR 0019).
    private func unload() {
        loadTask?.cancel()
        webView.stopLoading()
        webView.loadHTMLString("", baseURL: nil)
        holdsLocalPage = false
        server = nil
        connection = nil
        isReady = false
        allowsSignIn = false
    }

    private func openDemo() {
        connection = .demo
        guard !showsDemo else { return }
        showsDemo = true
        holdsLocalPage = false
        server = nil
        state = .showing
        let url = DemoDashboard.url()
        webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
    }

    private func startURL(_ server: ServerAddress) -> URL {
        let start = DashboardPath.start(saved: settings.savedPath, dashboards: settings.dashboards)
        showsFallbackNotice = start.isFallback
        return server.url(path: start.path)
    }

    private func load(_ url: URL) {
        isReady = false
        state = .showing
        webView.load(URLRequest(url: url))
        waitUntilReady()
    }

    /// Detects a blank page and reads the dashboard list once the frontend runs.
    private func waitUntilReady() {
        loadTask?.cancel()
        loadTask = Task {
            let deadline = ContinuousClock.now + .seconds(20)
            while ContinuousClock.now < deadline || allowsSignIn {
                if Task.isCancelled { return }
                if await HomeAssistantPage.isReady(webView) { return await frontendIsReady() }
                try? await Task.sleep(for: .milliseconds(300))
            }
            if state == .showing, !Task.isCancelled { fail(.blank) }
        }
    }

    private func frontendIsReady() async {
        guard let url = webView.url, let server, PageKind(url, server: server) == .dashboard else { return }
        isReady = true
        allowsSignIn = false
        hasReloadedAfterCrash = false
        guard let info = await HomeAssistantPage.info(webView), !Task.isCancelled else { return }
        settings.dashboards = info.dashboards
        suggestedExternalURL = info.externalURL
        let start = DashboardPath.start(saved: settings.savedPath, dashboards: info.dashboards)
        if start.isFallback {
            showsFallbackNotice = true
            if settings.openMode == .last { settings.lastPath = nil } else { settings.fixedPath = nil }
            load(server.url(path: start.path))
        } else {
            urlDidChange()
        }
    }

    private func fail(_ error: RuntimeError) {
        loadTask?.cancel()
        state = .failed(error)
        guard error.action == .retry else { return }
        retryTask?.cancel()
        retryTask = Task {
            try? await Task.sleep(for: .seconds(15))
            if !Task.isCancelled { open() }
        }
    }

    private func urlDidChange() {
        guard let url = webView.url, let server, url.scheme?.hasPrefix("http") == true else { return }
        switch PageKind(url, server: server) {
        case .dashboard:
            guard let path = DashboardPath.remembered(url, dashboards: settings.dashboards) else { return }
            currentPath = path
            if isReady { settings.lastPath = path }
        case .signIn:
            if !allowsSignIn { fail(.signInExpired) }
        case .foreign:
            if !allowsSignIn { fail(.unexpectedPage) }
        }
    }

    /// A check that is still running may have started in the previous network.
    private func networkDidChange() {
        openTask?.cancel()
        openTask = nil
        open()
    }

    private func startMonitoringNetwork() {
        guard monitor == nil else { return }
        let monitor = NWPathMonitor()
        monitor.pathUpdateHandler = { [weak self] _ in
            Task { @MainActor in self?.networkDidChange() }
        }
        monitor.start(queue: .main)
        self.monitor = monitor
    }
}

// MARK: - Web view

extension DashboardController: WKNavigationDelegate, WKUIDelegate {
    func webView(_ webView: WKWebView, respondTo challenge: URLAuthenticationChallenge)
        async -> (URLSession.AuthChallengeDisposition, URLCredential?) {
        let (disposition, credential, issue) = trust.answer(challenge)
        // Only the configured server can be trusted by the user, not other servers the page loads from.
        if let issue, issue.host == server?.host, issue.port == server?.port { fail(.certificate(issue)) }
        return (disposition, credential)
    }

    func webView(_ webView: WKWebView, decidePolicyFor action: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let url = action.request.url, action.targetFrame?.isMainFrame ?? true,
              action.navigationType == .linkActivated, !allowsSignIn
        else { return .allow }
        if showsDemo && url.isFileURL { return .allow }
        if let server, server.isSameServer(as: url) { return .allow }
        openInBrowser(url)
        return .cancel
    }

    func webView(_ webView: WKWebView, createWebViewWith configuration: WKWebViewConfiguration,
                 for action: WKNavigationAction, windowFeatures: WKWindowFeatures) -> WKWebView? {
        if let url = action.request.url { openInBrowser(url) }
        return nil
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation?, withError error: any Error) {
        navigationFailed(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation?, withError error: any Error) {
        navigationFailed(error)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        if settings.isDemo { return restart() }
        guard !hasReloadedAfterCrash else { return fail(.crashed) }
        hasReloadedAfterCrash = true
        reload()
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation?) {
        updateHistory()
    }

    private func navigationFailed(_ error: any Error) {
        if case .failed = state { return }
        guard let error = error as? URLError, error.code != .cancelled else { return }
        fail(RuntimeError(ConnectionError(error)))
    }

    private func openInBrowser(_ url: URL) {
        guard ["http", "https"].contains(url.scheme?.lowercased()) else { return }
        NSWorkspace.shared.open(url)
    }
}
