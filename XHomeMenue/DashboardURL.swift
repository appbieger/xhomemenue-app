import Foundation

enum DashboardURL {
    /// Overrides the dashboard during development, so a private address never ends up in the repository.
    static let environmentKey = "XHOMEMENUE_DASHBOARD_URL"

    /// The bundled demo dashboard, in the language of the app by default.
    static func demo(language: String? = Bundle.main.preferredLocalizations.first) -> URL {
        guard let url = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "demo-dashboard") else {
            preconditionFailure("The demo dashboard is missing from the app bundle.")
        }
        return url.appending(queryItems: [URLQueryItem(name: "lang", value: language == "de" ? "de" : "en")])
    }

    /// The dashboard to load: the override if it is a web address, otherwise the demo.
    static func current(environment: [String: String]) -> URL {
        #if DEBUG
        if let value = environment[environmentKey],
           let url = URL(string: value),
           ["http", "https"].contains(url.scheme?.lowercased()),
           url.host()?.isEmpty == false {
            return url
        }
        #endif
        return demo()
    }
}
