import Foundation

// MARK: - Riot Games API Yapilandirmasi
// Riot Games API entegrasyonu icin tam servis katmani.
// League of Legends, Valorant ve TFT hesap/rank bilgilerini getirir.
// Actor ile thread-safe erisim saglanir.
// API anahtari Info.plist uzerinden yuklenir (uretimde Keychain veya Firebase Remote Config onerilir).

actor RiotAPIService {

    static let shared = RiotAPIService()

    private let session: URLSession

    // API anahtari — Info.plist'teki RIOT_API_KEY degerinden yuklenir
    private var apiKey: String {
        Bundle.main.object(forInfoDictionaryKey: "RIOT_API_KEY") as? String ?? ""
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

    // MARK: - Riot bolge tanimlari
    // Platform (sunucu) bolgesi — her oyun sunucusu icin ayri URL

    enum Region: String, CaseIterable, Codable {
        case tr1
        case euw1
        case eun1
        case na1
        case kr
        case jp1
        case br1
        case la1
        case la2
        case oc1
        case ru
        case ph2
        case sg2
        case th2
        case tw2
        case vn2

        /// Platform API URL adresi
        var platformURL: String {
            "https://\(rawValue).api.riotgames.com"
        }

        /// Kullanici arayuzunde gosterilecek bolge adi
        var displayName: String {
            switch self {
            case .tr1: return "Turkiye"
            case .euw1: return "EU West"
            case .eun1: return "EU Nordic & East"
            case .na1: return "North America"
            case .kr: return "Korea"
            case .jp1: return "Japan"
            case .br1: return "Brazil"
            case .la1: return "Latin America North"
            case .la2: return "Latin America South"
            case .oc1: return "Oceania"
            case .ru: return "Russia"
            case .ph2: return "Philippines"
            case .sg2: return "Singapore"
            case .th2: return "Thailand"
            case .tw2: return "Taiwan"
            case .vn2: return "Vietnam"
            }
        }

        /// Bu bolgenin bagli oldugu kume (cluster)
        var cluster: Cluster {
            switch self {
            case .na1, .br1, .la1, .la2, .oc1:
                return .americas
            case .euw1, .eun1, .tr1, .ru:
                return .europe
            case .kr, .jp1, .ph2, .sg2, .th2, .tw2, .vn2:
                return .asia
            }
        }
    }

    // Kume (cluster) — hesap ve eslesme gecmisi gibi bolge-agnostic endpointler icin
    enum Cluster: String, CaseIterable {
        case americas
        case europe
        case asia
        case esports

        /// Cluster API URL adresi
        var url: String {
            "https://\(rawValue).api.riotgames.com"
        }
    }

    // MARK: - Riot Account (tum oyunlar icin ortak)
    // GET /riot/account/v1/accounts/by-riot-id/{gameName}/{tagLine}
    // Riot ID ile hesap PUUID bilgisi doner.

    func fetchAccount(gameName: String, tagLine: String, cluster: Cluster = .europe) async throws -> RiotAccount {
        guard !apiKey.isEmpty else { throw RiotAPIError.invalidAPIKey }

        // Oyuncu adi ve etiket URL-encode edilmeli
        guard let encodedName = gameName.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed),
              let encodedTag = tagLine.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
            throw RiotAPIError.invalidURL
        }

        guard let url = URL(string: "\(cluster.url)/riot/account/v1/accounts/by-riot-id/\(encodedName)/\(encodedTag)") else {
            throw RiotAPIError.invalidURL
        }

        return try await performRequest(url: url)
    }

    // MARK: - PUUID ile hesap bilgisi
    // GET /riot/account/v1/accounts/by-puuid/{puuid}

    func fetchAccountByPUUID(puuid: String, cluster: Cluster = .europe) async throws -> RiotAccount {
        guard !apiKey.isEmpty else { throw RiotAPIError.invalidAPIKey }

        guard let url = URL(string: "\(cluster.url)/riot/account/v1/accounts/by-puuid/\(puuid)") else {
            throw RiotAPIError.invalidURL
        }

        return try await performRequest(url: url)
    }

    // MARK: - League of Legends: Summoner Bilgisi
    // GET /lol/summoner/v4/summoners/by-puuid/{puuid}
    // PUUID kullanarak summoner ID, seviye ve profil ikonu bilgisi doner.

    func fetchSummoner(puuid: String, region: Region = .tr1) async throws -> LoLSummoner {
        guard !apiKey.isEmpty else { throw RiotAPIError.invalidAPIKey }

        guard let url = URL(string: "\(region.platformURL)/lol/summoner/v4/summoners/by-puuid/\(puuid)") else {
            throw RiotAPIError.invalidURL
        }

        return try await performRequest(url: url)
    }

    // MARK: - League of Legends: Rank Bilgisi
    // GET /lol/league/v4/entries/by-summoner/{summonerId}
    // Summoner ID ile Solo/Duo ve Flex rank bilgilerini doner.

    func fetchLeagueRank(summonerID: String, region: Region = .tr1) async throws -> [LoLRankEntry] {
        guard !apiKey.isEmpty else { throw RiotAPIError.invalidAPIKey }

        guard let url = URL(string: "\(region.platformURL)/lol/league/v4/entries/by-summoner/\(summonerID)") else {
            throw RiotAPIError.invalidURL
        }

        return try await performRequest(url: url)
    }

    // MARK: - League of Legends: Sampiyon Ustaligi (Mastery)
    // GET /lol/champion-mastery/v4/champion-masteries/by-puuid/{puuid}/top
    // Kullanicinin en cok oynamis oldugu sampiyonlarin ustalik bilgisi doner.

    func fetchTopMasteries(puuid: String, count: Int = 5, region: Region = .tr1) async throws -> [ChampionMastery] {
        guard !apiKey.isEmpty else { throw RiotAPIError.invalidAPIKey }

        var components = URLComponents(string: "\(region.platformURL)/lol/champion-mastery/v4/champion-masteries/by-puuid/\(puuid)/top")
        components?.queryItems = [
            URLQueryItem(name: "count", value: "\(count)")
        ]

        guard let url = components?.url else {
            throw RiotAPIError.invalidURL
        }

        return try await performRequest(url: url)
    }

    // MARK: - Valorant: Icerik bilgisi
    // GET /val/content/v1/contents
    // Mevcut sezondaki act, ajan, harita bilgilerini doner.

    func fetchValorantContent(region: Region = .tr1) async throws -> ValorantContent {
        guard !apiKey.isEmpty else { throw RiotAPIError.invalidAPIKey }

        var components = URLComponents(string: "\(region.platformURL)/val/content/v1/contents")
        components?.queryItems = [
            URLQueryItem(name: "locale", value: "tr-TR")
        ]

        guard let url = components?.url else {
            throw RiotAPIError.invalidURL
        }

        return try await performRequest(url: url)
    }

    // MARK: - TFT: Rank Bilgisi
    // GET /tft/league/v1/entries/by-summoner/{summonerId}
    // TFT sirali oyun rank bilgilerini doner. LoL ile ayni yapiyi kullanir.

    func fetchTFTRank(summonerID: String, region: Region = .tr1) async throws -> [LoLRankEntry] {
        guard !apiKey.isEmpty else { throw RiotAPIError.invalidAPIKey }

        guard let url = URL(string: "\(region.platformURL)/tft/league/v1/entries/by-summoner/\(summonerID)") else {
            throw RiotAPIError.invalidURL
        }

        return try await performRequest(url: url)
    }

    // MARK: - Rank gosterim donusturucu
    // LoLRankEntry dizisinden Solo/Duo rankini okunabilir metne cevirir.

    func convertRankToDisplayString(entries: [LoLRankEntry]) -> String? {
        // Oncelikle Solo/Duo ranki aranir
        if let soloEntry = entries.first(where: { $0.isSoloDuo }) {
            return soloEntry.displayString
        }
        // Solo/Duo yoksa Flex ranki kullanilir
        if let flexEntry = entries.first(where: { $0.isFlex }) {
            return flexEntry.displayString
        }
        // Hicbir rank bulunamazsa nil doner
        return nil
    }

    // MARK: - Tam profil bilgisi
    // Riot ID'den baslatarak summoner bilgisi ve rank verilerini toplu getirir.

    func fetchFullLoLProfile(gameName: String, tagLine: String, region: Region = .tr1) async throws -> (account: RiotAccount, summoner: LoLSummoner, ranks: [LoLRankEntry]) {
        // 1. Riot hesap bilgisi al (PUUID icin)
        let account = try await fetchAccount(
            gameName: gameName,
            tagLine: tagLine,
            cluster: region.cluster
        )

        // 2. PUUID ile summoner bilgisi al
        let summoner = try await fetchSummoner(puuid: account.puuid, region: region)

        // 3. Summoner ID ile rank bilgisi al
        let ranks = try await fetchLeagueRank(summonerID: summoner.id, region: region)

        return (account, summoner, ranks)
    }

    // MARK: - HTTP yardimcisi
    // Genel amacli JSON istek metodu. X-Riot-Token basligi eklenir.
    // Durum kodu dogrulama, rate limit algilama (Retry-After destegi)
    // ve JSON cozumleme hata yonetimi icerir.

    private func performRequest<T: Decodable>(url: URL) async throws -> T {
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue(apiKey, forHTTPHeaderField: "X-Riot-Token")
        request.setValue("application/json", forHTTPHeaderField: "Accept")

        let (data, response) = try await session.data(for: request)

        guard let httpResponse = response as? HTTPURLResponse else {
            throw RiotAPIError.invalidResponse
        }

        switch httpResponse.statusCode {
        case 200...299:
            // Basarili yanit — JSON cozumle
            break
        case 401:
            throw RiotAPIError.invalidAPIKey
        case 403:
            throw RiotAPIError.expiredAPIKey
        case 404:
            throw RiotAPIError.accountNotFound
        case 429:
            // Rate limit asildi — Retry-After basligi varsa bilgi olarak sakla
            let retryAfter = httpResponse.value(forHTTPHeaderField: "Retry-After")
            let seconds = retryAfter.flatMap { Int($0) } ?? 60
            throw RiotAPIError.rateLimited(retryAfterSeconds: seconds)
        case 500...599:
            throw RiotAPIError.serverError
        default:
            throw RiotAPIError.httpError(statusCode: httpResponse.statusCode)
        }

        do {
            let decoder = JSONDecoder()
            return try decoder.decode(T.self, from: data)
        } catch {
            throw RiotAPIError.decodingError(error)
        }
    }
}

// MARK: - Riot veri modelleri

/// Riot Games hesap bilgisi — tum oyunlar icin ortak PUUID tabanli kimlik
struct RiotAccount: Codable {
    /// Oyuncu evrensel benzersiz kimlik degeri
    let puuid: String
    /// Oyuncu adi
    let gameName: String
    /// Etiket satiri (orn: "TR1", "EUW")
    let tagLine: String
}

/// League of Legends summoner bilgisi
struct LoLSummoner: Codable {
    /// Sifrelenmis summoner ID (rank sorgusu icin kullanilir)
    let id: String
    /// Sifrelenmis hesap ID
    let accountId: String
    /// Evrensel benzersiz kimlik degeri
    let puuid: String
    /// Profil ikonu numarasi
    let profileIconId: Int
    /// Summoner seviyesi
    let summonerLevel: Int

    /// Data Dragon profil ikonu URL adresi
    var profileIconURL: String {
        "https://ddragon.leagueoflegends.com/cdn/14.1.1/img/profileicon/\(profileIconId).png"
    }
}

/// League of Legends / TFT rank bilgisi girisi
struct LoLRankEntry: Codable {
    /// Kuyruk turu (RANKED_SOLO_5x5, RANKED_FLEX_SR, RANKED_TFT vb.)
    let queueType: String
    /// Kademe adi (IRON, BRONZE, SILVER, GOLD, PLATINUM, EMERALD, DIAMOND, MASTER, GRANDMASTER, CHALLENGER)
    let tier: String
    /// Kademe bolumu (I, II, III, IV)
    let rank: String
    /// League puani
    let leaguePoints: Int
    /// Kazanilan mac sayisi
    let wins: Int
    /// Kaybedilen mac sayisi
    let losses: Int

    /// Okunabilir rank gosterimi (orn: "Diamond II (120 LP)")
    var displayString: String {
        "\(tier.capitalized) \(rank) (\(leaguePoints) LP)"
    }

    /// Kazanma orani yuzdesi
    var winRate: Double {
        guard wins + losses > 0 else { return 0 }
        return Double(wins) / Double(wins + losses) * 100
    }

    /// Okunabilir kazanma orani (orn: "56.3%")
    var winRateString: String {
        String(format: "%.1f%%", winRate)
    }

    /// Solo/Duo kuyrugundan gelip gelmedigini kontrol eder
    var isSoloDuo: Bool { queueType == "RANKED_SOLO_5x5" }

    /// Flex kuyrugundan gelip gelmedigini kontrol eder
    var isFlex: Bool { queueType == "RANKED_FLEX_SR" }

    /// TFT kuyrugundan gelip gelmedigini kontrol eder
    var isTFT: Bool { queueType == "RANKED_TFT" }
}

/// Sampiyon ustaligi (mastery) bilgisi
struct ChampionMastery: Codable {
    /// Sampiyon numarasi
    let championId: Int
    /// Ustalik seviyesi (1-7)
    let championLevel: Int
    /// Toplam ustalik puani
    let championPoints: Int
    /// Son oynanma zamani (epoch milisaniye cinsinden)
    let lastPlayTime: Int?
}

/// Valorant icerik bilgisi — mevcut act ve icerik listesi
struct ValorantContent: Codable {
    /// Icerik versiyonu
    let version: String
    /// Aktif ve gecmis act listesi
    let acts: [ValorantAct]?

    /// Valorant act (sezon) bilgisi
    struct ValorantAct: Codable {
        let name: String
        let isActive: Bool
    }
}

/// Riot rank bilgisi — genel amacli rank modeli (LoL ve TFT uyumlu)
struct RiotRank: Codable {
    /// Kademe adi (orn: "GOLD", "PLATINUM", "DIAMOND")
    let tier: String
    /// Kademe bolumu (orn: "I", "II", "III", "IV")
    let rank: String
    /// League puani (sadece LoL/TFT icin gecerli)
    let leaguePoints: Int?
    /// Kazanilan mac sayisi
    let wins: Int?
    /// Kaybedilen mac sayisi
    let losses: Int?
    /// Kuyruk turu
    let queueType: String?

    /// Okunabilir rank gosterimi (orn: "Diamond II (120 LP)")
    var displayString: String {
        let formattedTier = tier.capitalized
        if let lp = leaguePoints {
            return "\(formattedTier) \(rank) (\(lp) LP)"
        }
        return "\(formattedTier) \(rank)"
    }

    /// Kazanma orani (orn: "56.3%")
    var winRate: String? {
        guard let w = wins, let l = losses, w + l > 0 else { return nil }
        return String(format: "%.1f%%", Double(w) / Double(w + l) * 100)
    }

    /// LoLRankEntry'den RiotRank olusturur
    static func fromRankEntry(_ entry: LoLRankEntry) -> RiotRank {
        RiotRank(
            tier: entry.tier,
            rank: entry.rank,
            leaguePoints: entry.leaguePoints,
            wins: entry.wins,
            losses: entry.losses,
            queueType: entry.queueType
        )
    }
}

// MARK: - Riot API hatalari

enum RiotAPIError: LocalizedError {
    /// API anahtari gecersiz
    case invalidAPIKey
    /// API anahtarinin suresi dolmus (HTTP 403)
    case expiredAPIKey
    /// Olusturulan URL gecersiz
    case invalidURL
    /// Sunucu yaniti beklenmeyen formatta
    case invalidResponse
    /// Riot hesabi bulunamadi (HTTP 404)
    case accountNotFound
    /// API istek limiti asildi (HTTP 429) — yeniden deneme suresi dahil
    case rateLimited(retryAfterSeconds: Int)
    /// Secilen bolge su anda kullanilamiyor
    case regionUnavailable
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
            return "Gecersiz Riot API anahtari. Lutfen yapilandirmayi kontrol edin."
        case .expiredAPIKey:
            return "Riot API anahtarinin suresi dolmus. Lutfen yeni bir anahtar olusturun."
        case .invalidURL:
            return "Gecersiz istek URL adresi olusturuldu."
        case .invalidResponse:
            return "Riot sunucusundan beklenmeyen bir yanit alindi."
        case .accountNotFound:
            return "Riot hesabi bulunamadi. Lutfen oyuncu adini ve etiketi kontrol edin."
        case .rateLimited(let seconds):
            return "Riot API istek limiti asildi. \(seconds) saniye sonra tekrar deneyin."
        case .regionUnavailable:
            return "Secilen bolge su anda kullanilamiyor. Lutfen daha sonra tekrar deneyin."
        case .serverError:
            return "Riot sunucularinda bir hata olustu. Lutfen daha sonra tekrar deneyin."
        case .httpError(let statusCode):
            return "Riot API beklenmeyen bir hata donderdi (HTTP \(statusCode))."
        case .decodingError(let error):
            return "Riot API yanitinin cozumlenmesinde hata olustu: \(error.localizedDescription)"
        case .networkError(let error):
            return "Ag baglantisi hatasi: \(error.localizedDescription)"
        }
    }
}
