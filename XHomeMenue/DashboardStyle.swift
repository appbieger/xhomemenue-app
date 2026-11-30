import Foundation
import WebKit

/// Hides the header and sidebar of the Home Assistant frontend (ADR 0003). All selectors live in this file.
enum DashboardStyle {
    /// CSS per custom element. The frontend nests shadow roots, so page-level CSS can't reach them.
    static let cssByElement = [
        "home-assistant-main": """
            :host { --ha-sidebar-width: 0px !important; --ha-top-app-bar-width: 100% !important; }
            ha-sidebar { display: none !important; }
            """,
        "ha-drawer": """
            .sidebar-shell, wa-drawer { display: none !important; }
            """,
        "hui-root": """
            .header { display: none !important; }
            hui-view-container {
              padding-top: calc(var(--safe-area-inset-top, 0px) + var(--view-container-padding-top, 0px)) !important;
            }
            """,
    ]

    /// Adds the CSS to each shadow root when the frontend creates it. A `<style>` element, because Lit replaces
    /// `adoptedStyleSheets` right after attaching the shadow root.
    static var script: String {
        get throws {
            let css = String(decoding: try JSONEncoder().encode(cssByElement), as: UTF8.self)
            return """
                (() => {
                  const css = \(css);
                  const attachShadow = Element.prototype.attachShadow;
                  Element.prototype.attachShadow = function (options) {
                    const root = attachShadow.call(this, options);
                    const text = css[this.localName];
                    if (text) {
                      const style = document.createElement('style');
                      style.textContent = text;
                      root.appendChild(style);
                    }
                    return root;
                  };
                })();
                """
        }
    }

    @MainActor
    static func userScript() -> WKUserScript? {
        guard let script = try? script else { return nil }
        return WKUserScript(source: script, injectionTime: .atDocumentStart, forMainFrameOnly: true, in: .page)
    }
}
