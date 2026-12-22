import SwiftUI
import WebKit

/// Shows the shared web view. The popover and the shortcut panel take turns: the one that becomes key gets it.
struct WebView: NSViewRepresentable {
    let webView: WKWebView

    func makeNSView(context: Context) -> NSView { Container(webView: webView) }
    func updateNSView(_ nsView: NSView, context: Context) {}

    private final class Container: NSView {
        private let webView: WKWebView

        init(webView: WKWebView) {
            self.webView = webView
            super.init(frame: .zero)
        }

        required init?(coder: NSCoder) { nil }

        override func viewDidMoveToWindow() {
            NotificationCenter.default.removeObserver(self)
            guard let window else { return }
            NotificationCenter.default.addObserver(
                self, selector: #selector(attach), name: NSWindow.didBecomeKeyNotification, object: window)
            attach()
        }

        @objc private func attach() {
            guard webView.superview !== self else { return }
            webView.frame = bounds
            webView.autoresizingMask = [.width, .height]
            addSubview(webView)
        }
    }
}
