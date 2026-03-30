import Foundation

// MARK: - Steam API Yapilandirmasi
// Steam Web API entegrasyonu icin tam servis katmani.
// Kullanicinin sahip oldugu oyunlari, profil bilgilerini, son oynanan oyunlari
// ve oyun detaylarini getirir. Actor ile thread-safe erisim saglanir.
// API anahtari Info.plist uzerinden yuklenir (uretimde Keychain veya Firebase Remote Config onerilir).

actor SteamAPIService {

    static let shared = SteamAPIService()

    private let baseURL = "https://api.steampowered.com"
    private let storeURL = "https://store.steampowered.com"
    private let session: URLSession

    // API anahtari — Info.plist'teki STEAM_API_KEY degerinden yuklenir
    private var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "STEAM_API_KEY") as? String ?? ""
    }

    private init() {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 15
        config.timeoutIntervalForResource = 30
        config.waitsForConnectivity = true
        config.httpAdditionalHeaders = [
            "Accept": "application/json"
        ]
        self.session = URLSession(configuration: config)
    }

    // MARK: - Sahip olunan oyunlar
    // GET /IPlayerService/GetOwnedGames/v0001/
    // Kullanicinin Steam kutuphanesindeki tum oyunlari doner.

    func fetchOwnedGames(steamID: String) async throws -> [SteamGame] {
        guard !apiKey.isEmpty else { throw SteamAPIError.invalidAPIKey }

        var components = URLComponents(string: "\(baseURL)/IPlayerService/GetOwnedGames/v0001/")
        components?.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "steamid", value: steamID),
            URLQueryItem(name: "include_appinfo", value: "1"),
            URLQueryItem(name: "include_played_free_games", value: "1"),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = components?.url else {
            throw SteamAPIError.invalidURL
        }

        let wrapper: SteamOwnedGamesResponse = try await performRequest(url: url)
        return wrapper.response.games ?? []
    }

    // MARK: - Oyuncu profil ozeti
    // GET /ISteamUser/GetPlayerSummaries/v0002/
    // Kullanicinin genel profil bilgilerini (isim, avatar, durum) doner.

    func fetchPlayerSummary(steamID: String) async throws -> SteamPlayer {
        guard !apiKey.isEmpty else { throw SteamAPIError.invalidAPIKey }

        var components = URLComponents(string: "\(baseURL)/ISteamUser/GetPlayerSummaries/v0002/")
        components?.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "steamids", value: steamID),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = components?.url else {
            throw SteamAPIError.invalidURL
        }

        let wrapper: SteamPlayerSummaryResponse = try await performRequest(url: url)

        guard let player = wrapper.response.players.first else {
            throw SteamAPIError.profileNotFound
        }
        return player
    }

    // MARK: - Son oynanan oyunlar
    // GET /IPlayerService/GetRecentlyPlayedGames/v0001/
    // Son iki hafta icinde oynanan oyunlari doner.

    func fetchRecentlyPlayed(steamID: String, count: Int = 10) async throws -> [SteamGame] {
        guard !apiKey.isEmpty else { throw SteamAPIError.invalidAPIKey }

        var components = URLComponents(string: "\(baseURL)/IPlayerService/GetRecentlyPlayedGames/v0001/")
        components?.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "steamid", value: steamID),
            URLQueryItem(name: "count", value: "\(count)"),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = components?.url else {
            throw SteamAPIError.invalidURL
        }

        let wrapper: SteamRecentlyPlayedResponse = try await performRequest(url: url)
        return wrapper.response.games ?? []
    }

    // MARK: - Steam ID cozumleme
    // GET /ISteamUser/ResolveVanityURL/v0001/
    // Vanity URL adini (orn: "gabelogannewell") Steam64 ID'ye cevirir.

    func resolveVanityURL(vanityName: String) async throws -> String {
        guard !apiKey.isEmpty else { throw SteamAPIError.invalidAPIKey }

        var components = URLComponents(string: "\(baseURL)/ISteamUser/ResolveVanityURL/v0001/")
        components?.queryItems = [
            URLQueryItem(name: "key", value: apiKey),
            URLQueryItem(name: "vanityurl", value: vanityName),
            URLQueryItem(name: "format", value: "json")
        ]

        guard let url = components?.url else {
            throw SteamAPIError.invalidURL
        }

        let wrapper: SteamVanityURLResponse = try await performRequest(url: url)

        // success == 1 basarili cozumleme anlamina gelir
        guard wrapper.response.success == 1, let steamID = wrapper.response.steamid else {
            throw SteamAPIError.profileNotFound
        }
        return steamID
    }

    // MARK: - Oyun detaylari (Steam Store API)
    // GET https://store.steampowered.com/api/appdetails?appids={appid}
    // Tek bir oyunun tur, platform, metacritic gibi detayli bilgilerini doner.

    func fetchGameDetails(appID: Int) async throws -> SteamGameDetails? {
        var components = URLComponents(string: "\(storeURL)/api/appdetails")
        components?.queryItems = [
            URLQueryItem(name: "appids", value: "\(appID)")
        ]

        guard let url = components?.url else {
            throw SteamAPIError.invalidURL
        }

        // Store API farkli bir yapiyla doner: { "appid": { success: bool, data: {...} } }
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw SteamAPIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            break
        case 429:
            throw SteamAPIError.rateLimited
        default:
            throw SteamAPIError.httpError(statusCode: httpResponse.statusCode)
        }

        // Dinamik anahtar icin manuel JSON ayristirma
        guard let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
              let appData = json["\(appID)"] as? [String: Any],
              let success = appData["success"] as? Bool, success,
              let innerData = appData["data"] else {
            return nil
        }

        let innerJSON = try JSONSerialization.data(withJSONObject: innerData)
        let decoder = JSONDecoder()
        decoder.keyDecodingStrategy = .convertFromSnakeCase
        return try decoder.decode(SteamGameDetails.self, from: innerJSON)
    }

    // MARK: - Game modellerine donusturme
    // SteamGame dizisini uygulamanin Game modeline cevirir.
    // Steam tur bilgisi bu endpoint'te bulunmadigi icin .rpg varsayilan tur olarak atanir.

    func convertToGames(_ steamGames: [SteamGame]) -> [Game] {
        return steamGames.compactMap { steamGame in
            guard let name = steamGame.name else { return nil }

            // Bilinen oyunlarin turlerini esle
            let genre = inferGenre(from: name)

            return Game(
                id: "steam-\(steamGame.appID)",
                name: name,
                coverImageURL: steamGame.coverURL,
                genre: genre,
                platforms: [.pc],
                hoursPlayed: steamGame.hoursPlayed,
                rank: nil,
                isFavorite: false
            )
        }
    }

    // MARK: - Tur tahmini yardimcisi
    // Oyun adina gore bilinen turler eslestirilir.

    private func inferGenre(from gameName: String) -> GameGenre {
        let lowered = gameName.lowercased()

        // Bilinen MOBA oyunlari
        if lowered.contains("dota") || lowered.contains("league of legends") {
            return .moba
        }
        // Bilinen FPS oyunlari
        if lowered.contains("counter-strike") || lowered.contains("valorant")
            || lowered.contains("overwatch") || lowered.contains("team fortress")
            || lowered.contains("call of duty") || lowered.contains("battlefield")
            || lowered.contains("apex legends") || lowered.contains("rainbow six") {
            return .fps
        }
        // Battle Royale
        if lowered.contains("pubg") || lowered.contains("fortnite")
            || lowered.contains("battle royale") {
            return .battleRoyale
        }
        // MMORPG
        if lowered.contains("world of warcraft") || lowered.contains("final fantasy xiv")
            || lowered.contains("guild wars") || lowered.contains("elder scrolls online")
            || lowered.contains("lost ark") || lowered.contains("new world") {
            return .mmorpg
        }
        // Soulslike
        if lowered.contains("dark souls") || lowered.contains("elden ring")
            || lowered.contains("sekiro") || lowered.contains("bloodborne") {
            return .soulslike
        }
        // Yaris
        if lowered.contains("forza") || lowered.contains("need for speed")
            || lowered.contains("gran turismo") || lowered.contains("assetto") {
            return .racing
        }
        // Strateji
        if lowered.contains("civilization") || lowered.contains("total war")
            || lowered.contains("stellaris") || lowered.contains("age of empires") {
            return .strategy
        }
        // Roguelike
        if lowered.contains("hades") || lowered.contains("dead cells")
            || lowered.contains("slay the spire") || lowered.contains("binding of isaac") {
            return .roguelike
        }
        // Sandbox
        if lowered.contains("minecraft") || lowered.contains("terraria")
            || lowered.contains("valheim") {
            return .sandbox
        }
        // Spor
        if lowered.contains("fifa") || lowered.contains("nba") || lowered.contains("rocket league")
            || lowered.contains("madden") || lowered.contains("football manager") {
            return .sports
        }
        // Simulasyon
        if lowered.contains("simulator") || lowered.contains("stardew")
            || lowered.contains("the sims") || lowered.contains("cities: skylines") {
            return .simulation
        }

        // Varsayilan tur
        return .rpg
    }

    // MARK: - HTTP yardimcisi
    // Genel amacli JSON istek metodu. Durum kodu dogrulama, rate limit algilama
    // ve JSON cozumleme hata yonetimi icerir.

    private func performRequest<T: Decodable>(url: URL) async throws -> T {
        let (data, response) = try await session.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw SteamAPIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            // Basarili yanit — JSON cozumle
            break
        case 401, 403:
            throw SteamAPIError.invalidAPIKey
        case 404:
            throw SteamAPIError.profileNotFound
        case 429:
            throw SteamAPIError.rateLimited
        case 500...599:
            throw SteamAPIError.serverError
        default:
            throw SteamAPIError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw SteamAPIError.decodingError(error)
        }
    }
}

// MARK: - Steam API yanit sarmalayicilari (Response Wrappers)
// Steam API tum yanitlari bir "response" nesnesi icinde doner.

private struct SteamOwnedGamesResponse: Codable {
    let response: SteamOwnedGamesInner

    struct SteamOwnedGamesInner: Codable {
        let gameCount: Int?
        let games: [SteamGame]?

        enum CodingKeys: String, CodingKey {
            case gameCount = "game_count"
            case games
        }
    }
}

private struct SteamPlayerSummaryResponse: Codable {
    let response: SteamPlayerSummaryInner

    struct SteamPlayerSummaryInner: Codable {
        let players: [SteamPlayer]
    }
}

private struct SteamRecentlyPlayedResponse: Codable {
    let response: SteamRecentlyPlayedInner

    struct SteamRecentlyPlayedInner: Codable {
        let totalCount: Int?
        let games: [SteamGame]?

        enum CodingKeys: String, CodingKey {
            case totalCount = "total_count"
            case games
        }
    }
}

private struct SteamVanityURLResponse: Codable {
    let response: SteamVanityURLInner

    struct SteamVanityURLInner: Codable {
        let success: Int
        let steamid: String?
    }
}

// MARK: - Steam veri modelleri

/// Steam oyun bilgisi — sahip olunan ve son oynanan oyunlar icin kullanilir
struct SteamGame: Codable {
    /// Steam uygulama numarasi
    let appID: Int
    /// Oyun adi (include_appinfo=1 ise doner)
    let name: String?
    /// Toplam oynanma suresi (dakika cinsinden)
    let playtimeForever: Int?
    /// Son iki haftadaki oynanma suresi (dakika cinsinden)
    let playtime2Weeks: Int?
    /// Oyun ikonu dosya adi
    let imgIconURL: String?

    enum CodingKeys: String, CodingKey {
        case appID = "appid"
        case name
        case playtimeForever = "playtime_forever"
        case playtime2Weeks = "playtime_2weeks"
        case imgIconURL = "img_icon_url"
    }

    /// Toplam oynanma suresi saat cinsinden
    var hoursPlayed: Int { (playtimeForever ?? 0) / 60 }

    /// Oyun kapak resmi URL adresi
    var coverURL: String? {
        guard let icon = imgIconURL, !icon.isEmpty else { return nil }
        return "https://media.steampowered.com/steamcommunity/public/images/apps/\(appID)/\(icon).jpg"
    }

    /// Steam header resmi URL adresi (daha buyuk gorsel)
    var headerImageURL: String {
        "https://cdn.akamai.steamstatic.com/steam/apps/\(appID)/header.jpg"
    }
}

/// Steam oyun detay bilgisi — Store API'den doner
struct SteamGameDetails: Codable {
    let name: String
    let headerImage: String?
    let genres: [SteamGenre]?
    let platforms: SteamPlatforms?
    let metacritic: SteamMetacritic?

    /// Steam tur bilgisi
    struct SteamGenre: Codable {
        let id: String
        let description: String
    }

    /// Platform destegi
    struct SteamPlatforms: Codable {
        let windows: Bool
        let mac: Bool
        let linux: Bool
    }

    /// Metacritic puan bilgisi
    struct SteamMetacritic: Codable {
        let score: Int
        let url: String?
    }
}

/// Steam oyuncu profil bilgisi
struct SteamPlayer: Codable {
    /// Steam 64-bit kullanici kimlik degeri
    let steamID: String
    /// Kullanicinin gorunen adi
    let personaName: String
    /// Tam boyutlu profil resmi URL adresi
    let avatarURL: String?
    /// Profil sayfasi URL adresi
    let profileURL: String?
    /// Cevrimici durum kodu (0=cevrimdisi, 1=cevrimici, 2=mesgul, 3=disarida, 4=uyuyor, 5=takas, 6=oynamak istiyor)
    let personaState: Int?
    /// Su an oynanan oyunun adi (eger oyunda ise)
    let currentGameName: String?
    /// Su an oynanan oyunun Steam appID degeri
    let currentGameID: String?

    enum CodingKeys: String, CodingKey {
        case steamID = "steamid"
        case personaName = "personaname"
        case avatarURL = "avatarfull"
        case profileURL = "profileurl"
        case personaState = "personastate"
        case currentGameName = "gameextrainfo"
        case currentGameID = "gameid"
    }

    /// Kullanicinin cevrimici olup olmadigini kontrol eder
    var isOnline: Bool {
        personaState == 1 || personaState == 5 || personaState == 6
    }

    /// Kullanicinin su an bir oyunda olup olmadigini kontrol eder
    var isInGame: Bool {
        currentGameID != nil
    }

    /// Kullanicinin durumunu okunabilir metin olarak doner
    var statusText: String {
        if isInGame, let game = currentGameName {
            return "Oynuyor: \(game)"
        }
        switch personaState {
        case 0: return "Cevrimdisi"
        case 1: return "Cevrimici"
        case 2: return "Mesgul"
        case 3: return "Disarida"
        case 4: return "Uyuyor"
        case 5: return "Takas araniyor"
        case 6: return "Oynamak istiyor"
        default: return "Cevrimdisi"
        }
    }
}

// MARK: - Steam API hatalari

enum SteamAPIError: LocalizedError {
    /// API anahtari gecersiz veya eksik
    case invalidAPIKey
    /// Olusturulan URL gecersiz
    case invalidURL
    /// Sunucu yaniti beklenmeyen formatta
    case invalidResponse
    /// Steam profili bulunamadi
    case profileNotFound
    /// API istek limiti asildi (HTTP 429)
    case rateLimited
    /// Sunucu tarafinda hata olustu (HTTP 5xx)
    case serverError
    /// Beklenmeyen HTTP durum kodu
    case httpError(statusCode: Int)
    /// JSON cozumleme hatasi
    case decodingError(Error)
    /// Ag baglantisi hatasi
    case networkError(Error)

    var errorDescription: String? {
        switch self {
        case .invalidAPIKey:
            return "Gecersiz veya eksik Steam API anahtari. Lutfen yapilandirmayi kontrol edin."
        case .invalidURL:
            return "Gecersiz istek URL adresi olusturuldu."
        case .invalidResponse:
            return "Steam sunucusundan beklenmeyen bir yanit alindi."
        case .profileNotFound:
            return "Steam profili bulunamadi. Lutfen Steam ID'yi kontrol edin."
        case .rateLimited:
            return "Steam API istek limiti asildi. Lutfen birkaç dakika sonra tekrar deneyin."
        case .serverError:
            return "Steam sunucularinda bir hata olustu. Lutfen daha sonra tekrar deneyin."
        case .httpError(let statusCode):
            return "Steam API beklenmeyen bir hata donderdi (HTTP \(statusCode))."
        case .decodingError(let error):
            return "Steam API yanitinin cozumlenmesinde hata olustu: \(error.localizedDescription)"
        case .networkError(let error):
            return "Ag baglantisi hatasi: \(error.localizedDescription)"
        }
    }
}
