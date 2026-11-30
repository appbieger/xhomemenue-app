import Foundation
import Testing
@testable import XHomeMenue

@MainActor
struct SetupModelTests {
    private let defaults = UserDefaults(suiteName: UUID().uuidString)!

    private func makeModel() -> SetupModel {
        SetupModel(controller: DashboardController(
            settings: AppSettings(defaults: defaults), trust: CertificateTrust(defaults: defaults)))
    }

    @Test func continueNeedsAnAddress() {
        let model = makeModel()
        model.step = .find
        #expect(!model.canContinue)
        model.addressText = "   "
        #expect(!model.canContinue)
        model.addressText = "homeassistant.local"
        #expect(model.canContinue)
    }

    @Test func invalidAddressStaysOnTheStep() async {
        let model = makeModel()
        model.step = .find
        model.addressText = "ftp://ha.test"
        await model.next()
        #expect(model.step == .find)
        #expect(model.check.errorText == ConnectionError.invalidAddress.message)
    }

    @Test func continueNeedsASignIn() {
        let model = makeModel()
        model.step = .signIn
        #expect(!model.canContinue)
    }

    @Test func externalAddressCanBeSkipped() {
        let model = makeModel()
        model.step = .external
        model.skipExternal()
        #expect(model.step == .dashboard)
        #expect(model.controller.settings.externalAddress == nil)
    }

    @Test func backLeadsThroughTheSteps() {
        let model = makeModel()
        model.step = .externalSignIn
        var steps: [SetupModel.Step] = []
        while model.canGoBack {
            model.back()
            steps.append(model.step)
        }
        #expect(steps == [.external, .signIn, .find, .welcome])
    }

    @Test func demoFinishesSetup() {
        let model = makeModel()
        var isFinished = false
        model.onFinish = { isFinished = true }
        model.tryDemo()
        #expect(isFinished)
        #expect(model.controller.settings.isDemo)
    }

    @Test func chosenDashboardOpensFirst() async {
        let model = makeModel()
        model.step = .dashboard
        model.selectedPath = "/dashboard-cameras"
        await model.next()
        #expect(model.step == .done)
        #expect(model.controller.settings.savedPath == "/dashboard-cameras")
    }

    @Test func progressSurvivesRestart() async {
        let first = makeModel()
        first.controller.settings.setupProgress = SetupProgress(
            step: .external, server: "http://ha.test:8123", externalText: "https://away.test", selectedPath: nil)

        let second = makeModel()
        #expect(second.step == .external)
        #expect(second.server?.port == 8123)
        #expect(second.externalText == "https://away.test")

        second.skipExternal()
        #expect(makeModel().step == .dashboard)
    }

    @Test func progressWithoutServerStartsAtTheAddress() {
        makeModel().controller.settings.setupProgress = SetupProgress(
            step: .dashboard, server: nil, externalText: "", selectedPath: nil)
        #expect(makeModel().step == .find)
    }

    @Test func finishedSetupClearsProgress() async {
        let model = makeModel()
        model.step = .done
        #expect(model.controller.settings.setupProgress != nil)
        model.controller.settings.isDemo = true // Keeps the test offline.
        await model.next()
        #expect(model.controller.settings.setupProgress == nil)
    }
}
