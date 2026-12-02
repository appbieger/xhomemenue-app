import Testing
import WebKit
@testable import XHomeMenue

@MainActor
struct HomeAssistantPageTests {
    private func load(_ html: String) async throws -> WKWebView {
        let webView = WKWebView()
        webView.loadHTMLString(html, baseURL: URL(string: "http://ha.test:8123/lovelace/0"))
        while webView.isLoading { try await Task.sleep(for: .milliseconds(20)) }
        return webView
    }

    @Test func navigatesInsideTheRunningFrontend() async throws {
        let webView = try await load("""
            <home-assistant></home-assistant>
            <script>window.addEventListener('location-changed', () => window.routed = location.pathname)</script>
            """)

        #expect(await HomeAssistantPage.navigate(webView, to: "/dashboard-cameras/0"))
        #expect(try await webView.evaluateJavaScript("window.routed") as? String == "/dashboard-cameras/0")
    }

    @Test func refusesWithoutFrontend() async throws {
        let webView = try await load("<p>Sign in</p>")

        #expect(await !HomeAssistantPage.navigate(webView, to: "/lovelace/1"))
    }
}
