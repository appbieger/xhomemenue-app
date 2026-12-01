import Foundation
import Network
import Observation

/// Finds Home Assistant on the local network through Bonjour (ADR 0014).
@MainActor
@Observable
final class Discovery {
    struct Instance: Identifiable, Hashable, Sendable {
        let name: String
        let address: String
        var id: String { address }
    }

    private(set) var instances: [Instance] = []
    private(set) var foundNothing = false
    @ObservationIgnored private var isSample = false
    @ObservationIgnored private var browser: NWBrowser?
    @ObservationIgnored private var timeout: Task<Void, Never>?

    func start() {
        guard browser == nil, !isSample else { return }
        foundNothing = false
        let browser = NWBrowser(for: .bonjourWithTXTRecord(type: "_home-assistant._tcp", domain: nil), using: .tcp)
        browser.browseResultsChangedHandler = { [weak self] results, _ in
            let found = results.compactMap { result -> Instance? in
                guard case .service(let name, _, _, _) = result.endpoint,
                      case .bonjour(let record) = result.metadata
                else { return nil }
                return Self.instance(name: name, record: record.dictionary)
            }
            Task { @MainActor in
                self?.instances = Set(found).sorted { $0.name < $1.name }
            }
        }
        browser.start(queue: .main)
        self.browser = browser
        timeout = Task {
            try? await Task.sleep(for: .seconds(5))
            if !Task.isCancelled { foundNothing = instances.isEmpty }
        }
    }

    #if DEBUG
    /// For the screenshots of the user guide.
    func showSample() {
        let isGerman = Bundle.main.preferredLocalizations.first == "de"
        instances = [
            Instance(name: isGerman ? "Zuhause" : "Home", address: "http://homeassistant.local:8123"),
            Instance(name: isGerman ? "Büro" : "Office", address: "http://192.168.1.20:8123"),
        ]
        isSample = true
    }
    #endif

    func stop() {
        browser?.cancel()
        browser = nil
        timeout?.cancel()
    }

    nonisolated static func instance(name: String, record: [String: String]) -> Instance? {
        let candidates = [record["internal_url"], record["base_url"], record["external_url"]]
        guard let address = candidates.compactMap(\.self).compactMap({ try? ServerAddress($0) }).first else {
            return nil
        }
        return Instance(name: record["location_name"] ?? name, address: address.url.absoluteString)
    }
}
