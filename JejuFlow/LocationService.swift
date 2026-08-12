import CoreLocation

@MainActor
final class LocationService: NSObject, ObservableObject, @preconcurrency CLLocationManagerDelegate {
    @Published var location: CLLocation?
    @Published var placeName = "현재 위치 확인 중"
    @Published var authorization: CLAuthorizationStatus = .notDetermined
    private let manager = CLLocationManager()

    override init() {
        super.init(); manager.delegate = self; manager.desiredAccuracy = kCLLocationAccuracyHundredMeters
    }
    func request() { manager.requestWhenInUseAuthorization(); manager.requestLocation() }
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) { authorization = manager.authorizationStatus; if authorization == .authorizedWhenInUse || authorization == .authorizedAlways { manager.requestLocation() } }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let latest = locations.last else { return }
        location = latest
        CLGeocoder().reverseGeocodeLocation(latest) { [weak self] marks, _ in
            let mark = marks?.first
            let parts = [mark?.locality, mark?.subLocality].compactMap { $0 }.filter { !$0.isEmpty }
            Task { @MainActor in self?.placeName = parts.isEmpty ? "내 현재 위치" : parts.joined(separator: " ") }
        }
    }
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) { }
    func distance(to place: Place) -> Double? {
        guard let location, let lat = place.latitude, let lon = place.longitude,
              lat.isFinite, lon.isFinite, (-90...90).contains(lat), (-180...180).contains(lon) else { return nil }
        let distance = location.distance(from: CLLocation(latitude: lat, longitude: lon)) / 1000
        return distance.isFinite ? distance : nil
    }
}
