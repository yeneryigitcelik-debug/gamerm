import Foundation

// MARK: - Kullanici modeli
// Uygulamadaki her kullanicinin temel bilgilerini, oyuncu profilini ve eslesme tercihlerini icerir.
// Supabase veritabanindan duz (flat) JSON olarak gelir; snake_case -> camelCase esleme CodingKeys ile yapilir.

struct User: Codable, Identifiable {

    // MARK: - Temel bilgiler

    let id: String
    var authID: String?
    var displayName: String
    var gamerTag: String
    var age: Int
    var gender: Gender
    var bio: String

    // MARK: - Gorseller

    /// Kullanicinin yukledigi fotograflar (maksimum 6 adet)
    var photos: [String]
    var avatarURL: String?

    // MARK: - Konum

    /// Kullanicinin enlemi (Supabase'de ayri sutun olarak saklanir)
    var latitude: Double?
    /// Kullanicinin boylaml (Supabase'de ayri sutun olarak saklanir)
    var longitude: Double?

    // MARK: - Oyuncu profili ve tercihler

    var gamerProfile: GamerProfile
    var preferences: MatchPreferences

    // MARK: - Hesap durumu

    var isPremium: Bool
    var xpPoints: Int
    var level: Int
    var lastActive: Date
    var createdAt: Date
    var isVerified: Bool
    var reportCount: Int
    var blockedUsers: [String]

    // MARK: - Fotograf limiti

    /// Bir kullanicinin yukleyebilecegi maksimum fotograf sayisi
    static let maxPhotoCount = 6

    // MARK: - Supabase snake_case <-> Swift camelCase esleme

    enum CodingKeys: String, CodingKey {
        case id
        case authID = "auth_id"
        case displayName = "display_name"
        case gamerTag = "gamer_tag"
        case age, gender, bio, photos
        case avatarURL = "avatar_url"
        case latitude, longitude
        case gamerProfile = "gamer_profile"
        case preferences
        case isPremium = "is_premium"
        case xpPoints = "xp_points"
        case level
        case lastActive = "last_active"
        case createdAt = "created_at"
        case isVerified = "is_verified"
        case reportCount = "report_count"
        case blockedUsers = "blocked_users"
    }
}

// MARK: - Cinsiyet

enum Gender: String, Codable, CaseIterable {
    case male
    case female
    case nonBinary
    case other

    /// Kullanici arayuzunde gosterilecek okunabilir isim
    var displayName: String {
        switch self {
        case .male:
            return "Male"
        case .female:
            return "Female"
        case .nonBinary:
            return "Non-Binary"
        case .other:
            return "Other"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .male:
            return "figure.stand"
        case .female:
            return "figure.stand.dress"
        case .nonBinary:
            return "figure.2"
        case .other:
            return "person.fill.questionmark"
        }
    }
}

// MARK: - Onizleme icin ornek veri

extension User {

    static let preview = User(
        id: "preview-user-001",
        authID: nil,
        displayName: "AceGamer",
        gamerTag: "AceGamer#1337",
        age: 25,
        gender: .male,
        bio: "FPS ve RPG sever. Geceleri aktifim, raid takilari ariyorum!",
        photos: ["https://example.com/photo1.jpg"],
        avatarURL: "https://example.com/avatar.jpg",
        latitude: nil,
        longitude: nil,
        gamerProfile: GamerProfile.preview,
        preferences: MatchPreferences.default,
        isPremium: false,
        xpPoints: 1250,
        level: 5,
        lastActive: Date(),
        createdAt: Date(),
        isVerified: true,
        reportCount: 0,
        blockedUsers: []
    )
}
