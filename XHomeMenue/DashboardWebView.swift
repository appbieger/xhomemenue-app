import SwiftUI
import WebKit

/// Owns the web view, so the dashboard keeps its state while the popover is closed.
@MainActor
final class DashboardModel {
    private let url: URL
    private(set) lazy var webView: WKWebView = {
        let configuration = WKWebViewConfiguration()
        if let script = DashboardStyle.userScript() {
            configuration.userContentController.addUserScript(script)
        }
        let webView = WKWebView(frame: .zero, configuration: configuration)
        if url.isFileURL {
            webView.loadFileURL(url, allowingReadAccessTo: url.deletingLastPathComponent())
        } else {
            webView.load(URLRequest(url: url))
        }
        return webView
    }()

    init(url: URL) {
        self.url = url
    }
}

struct DashboardWebView: NSViewRepresentable {
    let model: DashboardModel

    func makeNSView(context: Context) -> WKWebView {
        model.webView
    }

    func updateNSView(_ nsView: WKWebView, context: Context) {}
}
