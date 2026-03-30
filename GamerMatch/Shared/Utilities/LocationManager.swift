import CoreLocation

// MARK: - Konum yoneticisi
// Kullanicinin konumunu takip eder, izin yonetimi yapar ve mesafe hesaplamasi saglar.

@MainActor
class LocationManager: NSObject, ObservableObject {

    // MARK: - Yayinlanan ozellikler

    /// Kullanicinin mevcut konumu
    @Published var location: CLLocation?

    /// Konum izin durumu
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined

    /// Ters geocoding ile elde edilen sehir adi
    @Published var city: String?

    // MARK: - Ozel ozellikler

    private let manager = CLLocationManager()
    private let geocoder = CLGeocoder()

    // MARK: - Baslatma

    override init() {
        super.init()
        manager.delegate = self
        manager.desiredAccuracy = kCLLocationAccuracyKilometer
        manager.distanceFilter = 500 // 500 metre degisimde guncelle
        authorizationStatus = manager.authorizationStatus
    }

    // MARK: - Genel metodlar

    /// Konum izni ister
    func requestPermission() {
        manager.requestWhenInUseAuthorization()
    }

    /// Konum guncellemelerini baslatir
    func startUpdating() {
        manager.startUpdatingLocation()
    }

    /// Konum guncellemelerini durdurur
    func stopUpdating() {
        manager.stopUpdatingLocation()
    }

    /// Verilen koordinata olan mesafeyi kilometre cinsinden hesaplar
    /// - Parameter coordinate: Hedef koordinat
    /// - Returns: Kilometre cinsinden mesafe, konum bilinmiyorsa nil
    func distance(to coordinate: CLLocationCoordinate2D) -> Double? {
        guard let currentLocation = location else { return nil }
        let targetLocation = CLLocation(
            latitude: coordinate.latitude,
            longitude: coordinate.longitude
        )
        // Metre cinsinden mesafeyi kilometreye cevir
        return currentLocation.distance(from: targetLocation) / 1000.0
    }

    // MARK: - Ozel metodlar

    /// Mevcut konum icin ters geocoding yapar ve sehir adini gunceller
    private func reverseGeocode(_ location: CLLocation) {
        geocoder.reverseGeocodeLocation(location) { [weak self] placemarks, error in
            guard error == nil, let placemark = placemarks?.first else { return }
            Task { @MainActor in
                self?.city = placemark.locality ?? placemark.administrativeArea
            }
        }
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didUpdateLocations locations: [CLLocation]
    ) {
        guard let newLocation = locations.last else { return }
        Task { @MainActor in
            self.location = newLocation
            self.reverseGeocode(newLocation)
        }
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        let status = manager.authorizationStatus
        Task { @MainActor in
            self.authorizationStatus = status
            // Izin verildiginde otomatik olarak konum takibini baslat
            if status == .authorizedWhenInUse || status == .authorizedAlways {
                self.startUpdating()
            }
        }
    }

    nonisolated func locationManager(
        _ manager: CLLocationManager,
        didFailWithError error: Error
    ) {
        // Konum hatasi -- sessizce logla, UI tarafinda handle edilebilir
        print("[LocationManager] Konum hatasi: \(error.localizedDescription)")
    }
}
