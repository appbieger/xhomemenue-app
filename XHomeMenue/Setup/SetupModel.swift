import Foundation
import Observation

/// Steps of the setup assistant (ADR 0014). Keeps its progress while the window is closed.
@MainActor
@Observable
final class SetupModel {
    enum Step: Equatable, Sendable {
        case welcome, find, signIn, external, externalSignIn, dashboard, done
    }

    var step = Step.welcome
    var addressText = ""
    var externalText = ""
    var selectedPath: String?
    private(set) var server: ServerAddress?
    let check = AddressCheck()
    let discovery = Discovery()
    /// Signs in with its own web view. The session is shared with the popover.
    let signIn: DashboardController
    let controller: DashboardController
    @ObservationIgnored var onFinish: () -> Void = {}

    private var settings: AppSettings { controller.settings }

    init(controller: DashboardController) {
        self.controller = controller
        signIn = DashboardController(settings: controller.settings, trust: controller.trust)
    }

    var canGoBack: Bool { step != .welcome && step != .done }

    var canContinue: Bool {
        switch step {
        case .find: !addressText.trimmingCharacters(in: .whitespaces).isEmpty && !check.isRunning
        case .signIn, .externalSignIn: signIn.isReady
        case .external: !externalText.trimmingCharacters(in: .whitespaces).isEmpty && !check.isRunning
        default: true
        }
    }

    func back() {
        check.errorText = nil
        switch step {
        case .welcome, .done: break
        case .find: step = .welcome
        case .signIn: step = .find
        case .external: step = .signIn
        case .externalSignIn: step = .external
        case .dashboard: step = server?.isLocal == true ? .external : .signIn
        }
    }

    func next() async {
        guard canContinue else { return }
        switch step {
        case .welcome:
            step = .find
        case .find:
            guard let address = await check.run(addressText) else { return }
            server = address
            addressText = address.url.absoluteString
            signIn.signIn(to: address)
            step = .signIn
        case .signIn:
            guard let server else { return }
            save(server)
            if server.isLocal {
                if externalText.isEmpty { externalText = signIn.suggestedExternalURL ?? "" }
                step = .external
            } else {
                step = .dashboard
            }
        case .external:
            guard let address = await check.run(externalText) else { return }
            externalText = address.url.absoluteString
            settings.externalAddress = address.url.absoluteString
            signIn.signIn(to: address)
            step = .externalSignIn
        case .externalSignIn:
            step = .dashboard
        case .dashboard:
            settings.lastPath = selectedPath
            step = .done
        case .done:
            finish()
        }
    }

    func skipExternal() {
        check.errorText = nil
        step = .dashboard
    }

    func tryDemo() {
        settings.isDemo = true
        finish()
    }

    private func save(_ server: ServerAddress) {
        settings.isDemo = false
        if server.isLocal {
            settings.internalAddress = server.url.absoluteString
        } else {
            settings.externalAddress = server.url.absoluteString
        }
    }

    private func finish() {
        controller.restart()
        onFinish()
        step = .welcome
    }
}
