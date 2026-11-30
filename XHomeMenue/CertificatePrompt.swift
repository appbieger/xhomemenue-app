import AppKit

/// The native dialog for a certificate the system doesn't trust (ADR 0012).
@MainActor
enum CertificatePrompt {
    static func userTrusts(_ issue: CertificateIssue) -> Bool {
        let alert = NSAlert()
        alert.alertStyle = issue.problem == .changed ? .critical : .warning
        alert.messageText = issue.message
        alert.informativeText = details(issue)
        // Cancel is the default button, so trusting is always a deliberate choice.
        alert.addButton(withTitle: String(localized: "button.cancel"))
        alert.addButton(withTitle: String(localized: "certificate.trust")).keyEquivalent = ""
        NSApp.activate()
        return alert.runModal() == .alertSecondButtonReturn
    }

    static func details(_ issue: CertificateIssue) -> String {
        let format = { (date: Date?) in date?.formatted(date: .abbreviated, time: .shortened) ?? "–" }
        return [
            String(localized: "certificate.host \("\(issue.host):\(issue.port)")"),
            String(localized: "certificate.subject \(issue.subject)"),
            String(localized: "certificate.validity \(format(issue.validFrom)) \(format(issue.validUntil))"),
            String(localized: "certificate.fingerprint \(issue.fingerprint)"),
        ].joined(separator: "\n")
    }
}
