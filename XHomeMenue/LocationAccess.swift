import CoreLocation
import Observation

/// macOS reveals the Wi-Fi name only to apps with location permission (ADR 0019). The app never reads the location.
@MainActor
@Observable
final class LocationAccess: NSObject, CLLocationManagerDelegate {
    static let shared = LocationAccess()

    private(set) var status = CLAuthorizationStatus.notDetermined
    @ObservationIgnored private let manager = CLLocationManager()
    @ObservationIgnored private var onDecision: (() -> Void)?

    override init() {
        super.init()
        #if DEBUG
        if ScreenshotMode.screen != nil {
            status = .authorizedAlways
            return
        }
        #endif
        manager.delegate = self
        status = manager.authorizationStatus
    }

    var isAllowed: Bool { status == .authorizedAlways }
    var isDenied: Bool { status == .denied || status == .restricted }

    /// Asks once and calls back when the user has decided.
    func request(onDecision: @escaping () -> Void) {
        guard status == .notDetermined else { return onDecision() }
        self.onDecision = onDecision
        manager.requestWhenInUseAuthorization()
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        // The manager calls back on the thread that created it, which is the main thread.
        MainActor.assumeIsolated {
            status = self.manager.authorizationStatus
            guard status != .notDetermined else { return }
            onDecision?()
            onDecision = nil
        }
    }
}
