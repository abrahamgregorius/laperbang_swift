import CoreLocation
import Foundation
import Observation

/// Tracks location permission + position for the "Jajan" discovery tab.
/// When location is unavailable the tab shows the "Lokasi Tidak Terdeteksi" (C5) state.
@Observable
final class LocationManager: NSObject, CLLocationManagerDelegate {

    enum LocationState {
        case undetermined
        case denied
        case available
    }

    var state: LocationState = .undetermined
    var current: CLLocationCoordinate2D?
    /// Manual area picked from "Pilih Lokasi Manual".
    var manualLocation: CLLocationCoordinate2D?

    var hasUsableLocation: Bool { current != nil && state == .available }

    private let manager = CLLocationManager()

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }

    func activate() {
        manager.requestWhenInUseAuthorization()
        manager.requestLocation()
    }

    func setManualLocation(_ coordinate: CLLocationCoordinate2D) {
        manualLocation = coordinate
        current = coordinate
        state = .available
    }

    var displayCoordinate: CLLocationCoordinate2D? {
        current ?? manualLocation ?? MockData.userCoordinate
    }

    // MARK: - CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        switch manager.authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            state = .available
            manager.requestLocation()
        case .denied, .restricted:
            state = .denied
        case .notDetermined:
            state = .undetermined
        @unknown default:
            state = .undetermined
        }
    }

    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        if let location = locations.last {
            current = location.coordinate
            state = .available
        }
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        // Simulator without a simulated location lands here; manual picking stays available.
        if current == nil {
            state = .undetermined
        }
    }
}
