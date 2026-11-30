import Foundation

enum Feedback {
    /// A new GitHub issue with the app and macOS versions filled in (ADR 0008).
    static func url(
        appVersion: String = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "",
        system: OperatingSystemVersion = ProcessInfo.processInfo.operatingSystemVersion
    ) -> URL {
        URL(string: "https://github.com/appbieger/xhomemenue-app/issues/new")!.appending(queryItems: [
            URLQueryItem(name: "template", value: "bug_report.yml"),
            URLQueryItem(name: "app-version", value: appVersion),
            URLQueryItem(
                name: "macos-version",
                value: "\(system.majorVersion).\(system.minorVersion).\(system.patchVersion)"),
        ])
    }
}
