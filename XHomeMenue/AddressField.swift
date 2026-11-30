import Observation
import SwiftUI

/// Checks an address the user typed, including the certificate dialog.
@MainActor
@Observable
final class AddressCheck {
    private(set) var isRunning = false
    var errorText: String?

    /// Returns the normalized address if Home Assistant answers there and the user trusts its certificate.
    func run(_ input: String) async -> ServerAddress? {
        isRunning = true
        errorText = nil
        defer { isRunning = false }
        do {
            let address = try ServerAddress(input)
            do {
                return try await ServerCheck().run(address)
            } catch .certificate(let issue) {
                guard CertificatePrompt.userTrusts(issue) else { throw ConnectionError.certificate(issue) }
                CertificateTrust().trust(issue)
                return try await ServerCheck().run(address)
            } catch .redirected(let target) {
                guard userAllowsRedirect(to: target) else { throw ConnectionError.redirected(target) }
                return try await ServerCheck().run(try ServerAddress(target.absoluteString))
            }
        } catch {
            errorText = ConnectionError(error).message
            return nil
        }
    }

    private func userAllowsRedirect(to target: URL) -> Bool {
        let alert = NSAlert()
        alert.messageText = ConnectionError.redirected(target).message
        alert.addButton(withTitle: String(localized: "button.cancel"))
        alert.addButton(withTitle: String(localized: "redirect.follow")).keyEquivalent = ""
        return alert.runModal() == .alertSecondButtonReturn
    }
}

struct AddressField: View {
    let title: LocalizedStringKey
    var prompt = "homeassistant.local:8123"
    let check: AddressCheck
    @Binding var text: String
    let onSubmit: () -> Void

    var body: some View {
        VStack(alignment: .leading) {
            HStack {
                TextField(title, text: $text, prompt: Text(verbatim: prompt))
                    .autocorrectionDisabled()
                    .onSubmit(onSubmit)
                if check.isRunning { ProgressView().controlSize(.small) }
            }
            if let error = check.errorText {
                Text(error).font(.callout).foregroundStyle(.red)
            }
        }
    }
}
