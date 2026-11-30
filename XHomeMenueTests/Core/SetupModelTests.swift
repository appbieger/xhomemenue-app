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
}
