import Testing
import WebKit
@testable import XHomeMenue

@MainActor
struct DashboardStyleTests {
    /// Minimal copy of the frontend's structure. Like Lit, it sets `adoptedStyleSheets` after `attachShadow`.
    private let page = """
        <script>
        const define = (name, css, html) => customElements.define(name, class extends HTMLElement {
          connectedCallback() {
            const root = this.attachShadow({ mode: 'open' });
            const sheet = new CSSStyleSheet(); sheet.replaceSync(css);
            root.adoptedStyleSheets = [sheet];
            root.append(document.createRange().createContextualFragment(html));
          }
        });
        define('hui-root', '.header { display: block } hui-view-container { display: block; padding-top: 56px }',
          '<div class="header">Header</div><hui-view-container>View</hui-view-container>');
        define('ha-drawer', '.sidebar-shell { display: block }', '<div class="sidebar-shell"><slot></slot></div>');
        define('home-assistant-main', ':host { --ha-sidebar-width: 256px }',
          '<ha-drawer><ha-sidebar>Sidebar</ha-sidebar></ha-drawer><hui-root></hui-root>');
        </script>
        <home-assistant-main></home-assistant-main>
        """

    @Test func hidesHeaderAndSidebarButKeepsTheView() async throws {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.addUserScript(try #require(DashboardStyle.userScript()))
        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: 400, height: 600), configuration: configuration)
        webView.loadHTMLString(page, baseURL: nil)
        for _ in 0..<250 {
            let isReady = "document.querySelector('home-assistant-main')?.shadowRoot != null"
            if try await webView.evaluateJavaScript(isReady) as? Bool == true { break }
            try await Task.sleep(for: .milliseconds(20))
        }

        let result = try await webView.evaluateJavaScript("""
            (() => {
              const main = document.querySelector('home-assistant-main');
              const drawer = main.shadowRoot.querySelector('ha-drawer').shadowRoot;
              const root = main.shadowRoot.querySelector('hui-root').shadowRoot;
              const style = (node) => getComputedStyle(node);
              return [
                style(root.querySelector('.header')).display,
                style(main.shadowRoot.querySelector('ha-sidebar')).display,
                style(drawer.querySelector('.sidebar-shell')).display,
                style(main).getPropertyValue('--ha-sidebar-width').trim(),
                style(root.querySelector('hui-view-container')).display,
                style(root.querySelector('hui-view-container')).paddingTop,
              ];
            })()
            """) as? [String]
        #expect(result == ["none", "none", "none", "0px", "block", "0px"])
    }
}
