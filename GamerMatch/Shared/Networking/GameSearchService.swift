import Foundation

// MARK: - Oyun Arama Servisi
// Yerel oyun katalogu uzerinde debounced arama yapar.
// Tur ve platforma gore filtreleme destekler.
// Ileride IGDB veya Steam Store API ile genisletilebilir.

@MainActor
class GameSearchService: ObservableObject {

    // MARK: - Singleton

    static let shared = GameSearchService()

    // MARK: - Yayinlanan ozellikler

    /// Mevcut arama sonuclari
    @Published var searchResults: [Game] = []

    /// Arama islemi devam ediyor mu
    @Published var isSearching = false

    // MARK: - Dahili ozellikler

    /// Aktif arama gorevi (onceki aramayi iptal etmek icin)
    private var searchTask: Task<Void, Never>?

    // MARK: - Baslatma

    private init() {}

    // MARK: - Arama

    /// Debounced arama yapar (300ms bekler, sonra sonuclari gunceller)
    /// - Parameter query: Kullanicinin girdigi arama metni
    func search(query: String) {
        // Onceki arama gorevini iptal et
        searchTask?.cancel()

        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)

        // Minimum 2 karakter gerekli; bos sorgu populer oyunlari gosterir
        guard trimmed.count >= 2 else {
            searchResults = trimmed.isEmpty ? [] : GameCatalog.popularGames
            isSearching = false
            return
        }

        searchTask = Task {
            // 300ms debounce — kullanici yazmaya devam ediyorsa beklenir
            try? await Task.sleep(nanoseconds: 300_000_000)
            guard !Task.isCancelled else { return }

            isSearching = true
            searchResults = GameCatalog.search(query: trimmed)
            isSearching = false
        }
    }

    /// Aramayi temizler ve sonuclari sifirlar
    func clearSearch() {
        searchTask?.cancel()
        searchResults = []
        isSearching = false
    }

    // MARK: - Tur bazli filtreleme

    /// Belirtilen turdeki oyunlari dondurur
    /// - Parameter genre: Filtrelenmek istenen oyun turu
    /// - Returns: Ilgili turdeki oyunlarin listesi
    func games(for genre: GameGenre) -> [Game] {
        GameCatalog.games(for: genre)
    }

    // MARK: - Platform bazli filtreleme

    /// Belirtilen platformdaki oyunlari dondurur
    /// - Parameter platform: Filtrelenmek istenen platform
    /// - Returns: Ilgili platformda oynanabilen oyunlarin listesi
    func games(for platform: GamingPlatform) -> [Game] {
        GameCatalog.games(for: platform)
    }

    // MARK: - Populer ve trend oyunlar

    /// En populer 30 oyun
    var popularGames: [Game] { GameCatalog.popularGames }

    /// Guncel trendlerdeki oyunlar
    var trendingGames: [Game] { GameCatalog.trendingGames }

    /// Tum oyunlarin tam listesi
    var allGames: [Game] { GameCatalog.allGames }

    /// Toplam oyun sayisi
    var totalGameCount: Int { GameCatalog.allGames.count }

    // MARK: - Oyun arama (senkron)

    /// ID ile tek bir oyun bulur
    /// - Parameter id: Aranacak oyun ID degeri
    /// - Returns: Bulunan oyun veya nil
    func findGame(byID id: String) -> Game? {
        GameCatalog.allGames.first { $0.id == id }
    }

    /// Birden fazla ID ile oyun listesi getirir
    /// - Parameter ids: Aranacak oyun ID listesi
    /// - Returns: Bulunan oyunlarin listesi
    func findGames(byIDs ids: [String]) -> [Game] {
        let idSet = Set(ids)
        return GameCatalog.allGames.filter { idSet.contains($0.id) }
    }
}
