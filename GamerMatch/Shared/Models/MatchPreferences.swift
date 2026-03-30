import Foundation

// MARK: - Eslesme Tercihleri
// Kullanicinin eslesme aramasinda uygulanacak filtre ve tercihleri icerir.

struct MatchPreferences: Codable {

    /// Tercih edilen yas araligi
    var ageRange: AgeRange

    /// Maksimum mesafe (kilometre cinsinden)
    var maxDistance: Int

    /// Tercih edilen cinsiyetler
    var preferredGenders: [Gender]

    /// Tercih edilen platformlar
    var preferredPlatforms: [GamingPlatform]

    /// Tercih edilen oyun turleri
    var preferredGenres: [GameGenre]

    /// Tercih edilen yetenek seviyeleri
    var preferredSkillLevel: [SkillLevel]

    /// Karsi tarafin mutlaka oynadigi olmasi gereken oyunlar
    var mustPlayGames: [Game]

    /// Tercih edilen oyun zaman dilimi
    var preferredPlaySchedule: TimeSlot?

    /// Sadece dogrulanmis profilleri goster
    var showOnlyVerified: Bool

    /// Sadece cevrimici kullanicilari goster
    var showOnlyOnline: Bool
}

// MARK: - Varsayilan degerler

extension MatchPreferences {

    /// Varsayilan eslesme tercihleri
    /// Yeni kullanicilar icin baslangic degerleri olarak kullanilir.
    static var `default`: MatchPreferences {
        return MatchPreferences(
            ageRange: AgeRange(min: 18, max: 35),
            maxDistance: 100,
            preferredGenders: Gender.allCases,
            preferredPlatforms: GamingPlatform.allCases,
            preferredGenres: [],
            preferredSkillLevel: SkillLevel.allCases,
            mustPlayGames: [],
            preferredPlaySchedule: nil,
            showOnlyVerified: false,
            showOnlyOnline: false
        )
    }
}

// MARK: - Yas Araligi
// ClosedRange<Int> Codable uyumlu olmadigindan ayri bir struct kullanilir.

struct AgeRange: Codable {

    /// Minimum yas
    var min: Int

    /// Maksimum yas
    var max: Int

    /// Okunabilir aralik gosterimi (ornegin: "18-35")
    var displayString: String {
        return "\(min)-\(max)"
    }

    /// Verilen yasin aralik icinde olup olmadigini kontrol eder
    func contains(_ age: Int) -> Bool {
        return age >= min && age <= max
    }

    // MARK: - Yas sinirlari

    /// Uygulamada kabul edilen minimum yas
    static let absoluteMin = 18

    /// Uygulamada kabul edilen maksimum yas
    static let absoluteMax = 99
}

// MARK: - Onizleme icin ornek veri

extension MatchPreferences {

    static let preview = MatchPreferences(
        ageRange: AgeRange(min: 20, max: 30),
        maxDistance: 50,
        preferredGenders: [.male, .female],
        preferredPlatforms: [.pc, .playstation],
        preferredGenres: [.fps, .rpg],
        preferredSkillLevel: [.aboveAverage, .pro],
        mustPlayGames: [Game.preview],
        preferredPlaySchedule: .night,
        showOnlyVerified: true,
        showOnlyOnline: false
    )
}
