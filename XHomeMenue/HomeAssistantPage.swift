import Foundation
import WebKit

/// Talks to Home Assistant through the connection of the loaded frontend, so the app handles no credentials.
@MainActor
enum HomeAssistantPage {
    struct Info: Decodable {
        struct Entry: Decodable {
            let path: String
            let title: String?
            let views: [Dashboard.View]
        }

        let dashboards: [Entry]
        let externalURL: String?
    }

    static func isReady(_ webView: WKWebView) async -> Bool {
        let script = """
            !!(document.querySelector('home-assistant')?.shadowRoot?.querySelector('home-assistant-main'))
            """
        return (try? await webView.evaluateJavaScript(script)) as? Bool ?? false
    }

    /// Switches the page inside the running frontend, the way its sidebar does, so the frontend doesn't start and sign
    /// in again. Returns false if the frontend isn't there.
    static func navigate(_ webView: WKWebView, to path: String) async -> Bool {
        let script = """
            if (!document.querySelector('home-assistant')) return false;
            history.pushState(null, '', path);
            window.dispatchEvent(new CustomEvent('location-changed', { detail: { replace: false } }));
            return true;
            """
        let result = try? await webView.callAsyncJavaScript(script, arguments: ["path": path], contentWorld: .page)
        return result as? Bool ?? false
    }

    /// Dashboards and views the signed-in user can open, and the external address Home Assistant knows.
    static func info(_ webView: WKWebView) async -> (dashboards: [Dashboard], externalURL: String?)? {
        let script = """
            const { conn } = await window.hassConnection;
            const ask = (message, fallback) => conn.sendMessagePromise(message).catch(() => fallback);
            const user = await ask({ type: 'auth/current_user' }, {});
            const list = await ask({ type: 'lovelace/dashboards/list' }, []);
            const entries = [{ url_path: null, title: null }, ...list]
              .filter((d) => !d.require_admin || user.is_admin);
            const seen = new Set();
            const dashboards = [];
            for (const entry of entries) {
              const path = '/' + encodeURIComponent(entry.url_path ?? 'lovelace');
              if (seen.has(path)) continue;
              seen.add(path);
              const config = await ask({ type: 'lovelace/config', url_path: entry.url_path }, {});
              const views = (config.views ?? []).map((view, index) => ({
                path: path + '/' + encodeURIComponent(view.path ?? index),
                title: view.title ?? view.path ?? String(index + 1),
                isSubview: view.subview === true,
              })).filter((view) => !view.isSubview);
              dashboards.push({ path, title: entry.title, views });
            }
            const config = await ask({ type: 'get_config' }, {});
            return JSON.stringify({ dashboards, externalURL: config.external_url ?? null });
            """
        guard let json = try? await webView.callAsyncJavaScript(script, contentWorld: .page) as? String,
              let info = decode(json)
        else { return nil }
        return info
    }

    nonisolated static func decode(_ json: String) -> (dashboards: [Dashboard], externalURL: String?)? {
        guard let info = try? JSONDecoder().decode(Info.self, from: Data(json.utf8)) else { return nil }
        let dashboards = info.dashboards.map {
            Dashboard(path: $0.path, title: $0.title ?? String(localized: "dashboard.default"), views: $0.views)
        }
        return (dashboards, info.externalURL)
    }
}
