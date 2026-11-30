import Foundation

enum DemoDashboard {
    /// The bundled demo, in the language of the app by default (ADR 0006).
    static func url(language: String? = Bundle.main.preferredLocalizations.first) -> URL {
        guard let url = Bundle.main.url(forResource: "index", withExtension: "html", subdirectory: "demo-dashboard") else {
            preconditionFailure("The demo dashboard is missing from the app bundle.")
        }
        return url.appending(queryItems: [URLQueryItem(name: "lang", value: language == "de" ? "de" : "en")])
    }
}
