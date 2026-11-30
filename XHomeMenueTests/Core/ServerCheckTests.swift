import Foundation
import Testing
@testable import XHomeMenue

/// Runs the whole check against scripted answers, without a network.
@Suite(.serialized)
struct ServerCheckTests {
    private let manifest = Answer.response(200, #"{"name": "Home Assistant"}"#)

    @Test func acceptsHomeAssistant() async throws {
        let address = try ServerAddress("http://ha.test:8123")
        #expect(try await check(address, ["/manifest.json": manifest]) == address)
    }

    @Test func storesTheHTTPSAddressAfterARedirect() async throws {
        let result = try await check(try ServerAddress("http://ha.test"), [
            "http://ha.test/manifest.json": .redirect("https://ha.test/manifest.json"),
            "https://ha.test/manifest.json": manifest,
        ])
        #expect(result.url.absoluteString == "https://ha.test")
    }

    @Test func doesNotFollowARedirectToAnotherHost() async throws {
        let target = "https://portal.test/login"
        await expect(.redirected(URL(string: target)!), [
            "http://ha.test/manifest.json": .redirect(target), target: manifest,
        ])
    }

    @Test func detectsUnfinishedOnboarding() async {
        await expect(.onboardingNotFinished, [
            "/manifest.json": manifest, "/api/onboarding": .response(200, #"[{"step": "user", "done": false}]"#),
        ])
    }

    @Test func detectsAStartingServer() async {
        await expect(.starting, ["/manifest.json": .response(503, "")])
    }

    @Test func detectsAnotherServer() async {
        await expect(.notHomeAssistant, ["/manifest.json": .response(200, "<html>Router</html>")])
    }

    @Test(arguments: [
        (URLError.Code.cannotFindHost, ConnectionError.hostNotFound), (.cannotConnectToHost, .noAnswer),
        (.timedOut, .noAnswer), (.notConnectedToInternet, .offline),
    ])
    func reportsNetworkErrors(code: URLError.Code, expected: ConnectionError) async {
        await expect(expected, ["/manifest.json": .failure(code)])
    }

    @Test(arguments: [
        ("home.example.com", "example.com", true), ("example.com", "example.com", true),
        ("192.168.1.10", "192.168.1.10", true), ("badexample.com", "example.com", false),
        ("example.com", "home.example.com", false),
    ])
    func findsTheSessionOfAHost(host: String, domain: String, expected: Bool) {
        #expect(WebSession.belongs(host, to: domain) == expected)
    }

    private func check(_ address: ServerAddress, _ answers: [String: Answer]) async throws -> ServerAddress {
        StubProtocol.answers = answers
        return try await ServerCheck(
            trust: CertificateTrust(defaults: UserDefaults(suiteName: UUID().uuidString)!),
            protocolClasses: [StubProtocol.self]
        ).run(address)
    }

    private func expect(_ error: ConnectionError, _ answers: [String: Answer]) async {
        await #expect(throws: error) { try await check(try ServerAddress("http://ha.test"), answers) }
    }
}

private enum Answer {
    case response(Int, String)
    case redirect(String)
    case failure(URLError.Code)
}

private final class StubProtocol: URLProtocol {
    /// By full URL or path. The suite is serialized, so only one test uses it at a time.
    nonisolated(unsafe) static var answers: [String: Answer] = [:]

    override class func canInit(with request: URLRequest) -> Bool { true }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    override func stopLoading() {}

    override func startLoading() {
        let url = request.url!
        switch Self.answers[url.absoluteString] ?? Self.answers[url.path()] ?? .response(404, "") {
        case .response(let status, let body):
            let response = HTTPURLResponse(url: url, statusCode: status, httpVersion: nil, headerFields: nil)!
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: Data(body.utf8))
            client?.urlProtocolDidFinishLoading(self)
        case .redirect(let target):
            let response = HTTPURLResponse(
                url: url, statusCode: 301, httpVersion: nil, headerFields: ["Location": target])!
            client?.urlProtocol(
                self, wasRedirectedTo: URLRequest(url: URL(string: target)!), redirectResponse: response)
            // Without a follow-up request, the redirect response is the answer.
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocolDidFinishLoading(self)
        case .failure(let code):
            client?.urlProtocol(self, didFailWithError: URLError(code))
        }
    }
}
