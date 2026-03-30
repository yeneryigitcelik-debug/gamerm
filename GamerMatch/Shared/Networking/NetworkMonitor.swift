import Network
import SwiftUI

// MARK: - Ag baglantisi izleyicisi
// Cihazin internet baglanti durumunu ve turunu gercek zamanli olarak takip eder.

@MainActor
class NetworkMonitor: ObservableObject {

    // MARK: - Yayinlanan ozellikler

    /// Internet baglantisi mevcut mu
    @Published var isConnected = true

    /// Mevcut baglanti turu
    @Published var connectionType: ConnectionType = .unknown

    // MARK: - Ozel ozellikler

    /// NWPathMonitor ag yolu izleyicisi
    private let monitor = NWPathMonitor()

    /// Izleme islemi icin ozel kuyruk
    private let queue = DispatchQueue(label: "com.gamermatch.networkmonitor")

    // MARK: - Baglanti turu

    /// Desteklenen ag baglanti turleri
    enum ConnectionType {
        case wifi
        case cellular
        case ethernet
        case unknown
    }

    // MARK: - Baslatma

    init() {
        startMonitoring()
    }

    deinit {
        monitor.cancel()
    }

    // MARK: - Izleme

    /// Ag durumu izlemeyi baslatir
    private func startMonitoring() {
        monitor.pathUpdateHandler = { [weak self] path in
            Task { @MainActor in
                self?.isConnected = path.status == .satisfied
                self?.connectionType = self?.detectConnectionType(path) ?? .unknown
            }
        }
        monitor.start(queue: queue)
    }

    /// Ag yolundan baglanti turunu tespit eder
    /// - Parameter path: NWPath ag yolu bilgisi
    /// - Returns: Tespit edilen baglanti turu
    private func detectConnectionType(_ path: NWPath) -> ConnectionType {
        if path.usesInterfaceType(.wifi) {
            return .wifi
        } else if path.usesInterfaceType(.cellular) {
            return .cellular
        } else if path.usesInterfaceType(.wiredEthernet) {
            return .ethernet
        } else {
            return .unknown
        }
    }
}
