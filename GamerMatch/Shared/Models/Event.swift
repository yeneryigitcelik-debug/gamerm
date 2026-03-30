import Foundation
import SwiftUI

// MARK: - Etkinlik Modeli
// Gaming etkinlikleri, turnuvalar ve sosyal bulusmalari temsil eden ana veri yapisi.
// Supabase PostgreSQL'den okunur ve yazilir; tum alanlar Codable uyumludur.

struct GamingEvent: Codable, Identifiable {

    let id: String
    var title: String
    var description: String
    var game: Game?                     // Ilgili oyun (opsiyonel — bazi etkinlikler oyun bagimli degil)
    var eventType: EventType
    var platform: GamingPlatform?
    var hostID: String                  // Etkinligi olusturan kullanici
    var hostName: String
    var participants: [String]          // Katilimci ID listesi
    var maxParticipants: Int
    var teamSize: Int?                  // Turnuva icin takim boyutu (orn: 5v5)
    var startDate: Date
    var endDate: Date?
    var isActive: Bool
    var isRecurring: Bool
    var recurringSchedule: String?      // "Her Cumartesi 20:00" gibi metin
    var prizeDescription: String?       // Odul bilgisi
    var rankRequirement: String?        // Minimum rank
    var entryFee: Int?                  // XP cinsinden giris ucreti
    var coverImageURL: String?
    var rules: String?
    var createdAt: Date

    // MARK: - Hesaplanan degerler

    /// Mevcut katilimci sayisi
    var currentParticipants: Int { participants.count }

    /// Etkinlik dolu mu
    var isFull: Bool { currentParticipants >= maxParticipants }

    /// Kalan bos slot sayisi
    var availableSlots: Int { max(maxParticipants - currentParticipants, 0) }

    /// Etkinlik baslamis mi
    var hasStarted: Bool { startDate <= Date() }

    /// Etkinlik henuz baslamadi mi
    var isUpcoming: Bool { startDate > Date() }

    /// Etkinlik suresi dolmus mu
    var isExpired: Bool {
        if let endDate {
            return endDate < Date()
        }
        return false
    }

    /// Katilimci doluluk orani (0.0 - 1.0 arasi)
    var participantProgress: Double {
        guard maxParticipants > 0 else { return 0 }
        return Double(currentParticipants) / Double(maxParticipants)
    }

    /// Baslangic tarihinin okunabilir formati
    var formattedStartDate: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMMM yyyy, HH:mm"
        return formatter.string(from: startDate)
    }

    /// Kisa tarih formati (kart gosterimi icin)
    var shortDateString: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")
        formatter.dateFormat = "d MMM, HH:mm"
        return formatter.string(from: startDate)
    }

    /// Geri sayim metni (24 saat icindeki etkinlikler icin)
    var countdownText: String? {
        let now = Date()
        guard startDate > now else { return nil }
        let interval = startDate.timeIntervalSince(now)

        // Sadece 24 saat icindeki etkinlikler icin geri sayim goster
        guard interval <= 86400 else { return nil }

        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60

        if hours > 0 {
            return "\(hours)s \(minutes)dk"
        } else {
            return "\(minutes)dk"
        }
    }

    /// Belirli bir kullanicinin etkinlikte katilimci olup olmadigini kontrol eder
    func isParticipant(_ userID: String) -> Bool {
        participants.contains(userID)
    }

    /// Belirli bir kullanicinin etkinlik sahibi olup olmadigini kontrol eder
    func isHost(_ userID: String) -> Bool {
        hostID == userID
    }
}

// MARK: - Etkinlik Turu

enum EventType: String, Codable, CaseIterable {
    case tournament       // Turnuva (eliminasyon)
    case socialNight      // Sosyal etkinlik (birlikte oyun gecesi)
    case challenge        // Challenge (duo challenge vb.)
    case workshop         // Egitim/workshop
    case watchParty       // E-spor izleme partisi
    case community        // Topluluk etkinligi

    /// Kullanici arayuzunde gosterilecek etkinlik turu
    var displayName: String {
        switch self {
        case .tournament:
            return "Turnuva"
        case .socialNight:
            return "Sosyal Gece"
        case .challenge:
            return "Challenge"
        case .workshop:
            return "Workshop"
        case .watchParty:
            return "Izleme Partisi"
        case .community:
            return "Topluluk"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .tournament:
            return "trophy.fill"
        case .socialNight:
            return "person.3.sequence.fill"
        case .challenge:
            return "bolt.fill"
        case .workshop:
            return "graduationcap.fill"
        case .watchParty:
            return "play.tv.fill"
        case .community:
            return "bubble.left.and.bubble.right.fill"
        }
    }

    /// Etkinlik turu rengi
    var color: Color {
        switch self {
        case .tournament:
            return .gmOrange
        case .socialNight:
            return .gmGreen
        case .challenge:
            return .gmPink
        case .workshop:
            return .gmCyan
        case .watchParty:
            return .gmPurple
        case .community:
            return .gmYellow
        }
    }
}

// MARK: - Etkinlik hata tipleri

enum EventError: LocalizedError {
    case eventNotFound
    case eventIsFull
    case alreadyJoined
    case notParticipant
    case notHost
    case eventExpired
    case invalidData
    case networkError

    var errorDescription: String? {
        switch self {
        case .eventNotFound:
            return "Etkinlik bulunamadi. Silinmis olabilir."
        case .eventIsFull:
            return "Bu etkinlikte bos yer kalmadi."
        case .alreadyJoined:
            return "Bu etkinlige zaten katildiniz."
        case .notParticipant:
            return "Bu etkinligin katilimcisi degilsiniz."
        case .notHost:
            return "Yalnizca etkinligi olusturan kisi bu islemi yapabilir."
        case .eventExpired:
            return "Bu etkinligin suresi dolmus."
        case .invalidData:
            return "Etkinlik bilgileri gecersiz."
        case .networkError:
            return "Baglanti hatasi. Internet baglantinizi kontrol edin."
        }
    }
}

// MARK: - Onizleme icin ornek veriler

extension GamingEvent {

    static let preview = GamingEvent(
        id: "event-001",
        title: "Haftalik Valorant Turnuvasi",
        description: "5v5 competitive turnuva. Kazanan takima ozel rozetler ve 500 XP odul!",
        game: Game.preview,
        eventType: .tournament,
        platform: .pc,
        hostID: "user-001",
        hostName: "AceGamer",
        participants: ["user-001", "user-002", "user-003", "user-004", "user-005",
                       "user-006", "user-007", "user-008", "user-009", "user-010",
                       "user-011", "user-012", "user-013", "user-014", "user-015",
                       "user-016", "user-017", "user-018", "user-019", "user-020",
                       "user-021", "user-022", "user-023", "user-024", "user-025",
                       "user-026", "user-027", "user-028", "user-029", "user-030",
                       "user-031", "user-032", "user-033", "user-034", "user-035",
                       "user-036", "user-037", "user-038", "user-039", "user-040",
                       "user-041", "user-042", "user-043", "user-044", "user-045",
                       "user-046", "user-047", "user-048"],
        maxParticipants: 64,
        teamSize: 5,
        startDate: Date().addingTimeInterval(86400),
        endDate: Date().addingTimeInterval(86400 + 10800),
        isActive: true,
        isRecurring: true,
        recurringSchedule: "Her Cumartesi 20:00",
        prizeDescription: "500 XP + Ozel Turnuva Rozeti",
        rankRequirement: "Silver+",
        entryFee: nil,
        coverImageURL: nil,
        rules: "5v5 tek eliminasyon. Her mac best of 1. Final best of 3.",
        createdAt: Date().addingTimeInterval(-604800)
    )

    static let previewList: [GamingEvent] = [
        // 1. Turnuva — Valorant
        GamingEvent(
            id: "event-001",
            title: "Haftalik Valorant Turnuvasi",
            description: "5v5 competitive turnuva. Kazanan takima ozel rozetler ve 500 XP odul!",
            game: GameCatalog.allGames.first { $0.id == "valorant" },
            eventType: .tournament,
            platform: .pc,
            hostID: "user-001",
            hostName: "AceGamer",
            participants: Array(1...48).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 64,
            teamSize: 5,
            startDate: Date().addingTimeInterval(86400),
            endDate: Date().addingTimeInterval(86400 + 10800),
            isActive: true,
            isRecurring: true,
            recurringSchedule: "Her Cumartesi 20:00",
            prizeDescription: "500 XP + Ozel Turnuva Rozeti",
            rankRequirement: "Silver+",
            entryFee: nil,
            coverImageURL: nil,
            rules: "5v5 tek eliminasyon. Her mac best of 1. Final best of 3.",
            createdAt: Date().addingTimeInterval(-604800)
        ),

        // 2. Sosyal gece — Among Us
        GamingEvent(
            id: "event-002",
            title: "Among Us Gecesi",
            description: "Haftanin en eglenceli gecesi! Herkese acik, gel ve katil. Discord uzerinden sesli iletisim.",
            game: nil,
            eventType: .socialNight,
            platform: nil,
            hostID: "user-010",
            hostName: "FunLover",
            participants: Array(1...18).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 30,
            teamSize: nil,
            startDate: Date().addingTimeInterval(43200),
            endDate: nil,
            isActive: true,
            isRecurring: true,
            recurringSchedule: "Her Cuma 22:00",
            prizeDescription: nil,
            rankRequirement: nil,
            entryFee: nil,
            coverImageURL: nil,
            rules: nil,
            createdAt: Date().addingTimeInterval(-259200)
        ),

        // 3. Challenge — Duo
        GamingEvent(
            id: "event-003",
            title: "Duo Challenge: En Iyi Eslesme",
            description: "En uyumlu duo'yu bul! Eslesme puanina gore odul kazanin. Kayit ol, eslesen ile oyna.",
            game: GameCatalog.allGames.first { $0.id == "league-of-legends" },
            eventType: .challenge,
            platform: .pc,
            hostID: "user-005",
            hostName: "MatchMaker",
            participants: Array(1...24).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 50,
            teamSize: 2,
            startDate: Date().addingTimeInterval(172800),
            endDate: Date().addingTimeInterval(172800 + 7200),
            isActive: true,
            isRecurring: false,
            recurringSchedule: nil,
            prizeDescription: "300 XP + Duo Champion Rozeti",
            rankRequirement: nil,
            entryFee: 50,
            coverImageURL: nil,
            rules: "Random eslesme ile duo olusturulur. 3 mac oynanir, toplam puan siralamayi belirler.",
            createdAt: Date().addingTimeInterval(-172800)
        ),

        // 4. Turnuva — LoL Clash
        GamingEvent(
            id: "event-004",
            title: "League of Legends Clash",
            description: "5 kisilik takimlar halinde tek eliminasyon turnuva. Platin+ rank gereklidir.",
            game: GameCatalog.allGames.first { $0.id == "league-of-legends" },
            eventType: .tournament,
            platform: .pc,
            hostID: "user-015",
            hostName: "ClashKing",
            participants: Array(1...32).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 40,
            teamSize: 5,
            startDate: Date().addingTimeInterval(259200),
            endDate: Date().addingTimeInterval(259200 + 14400),
            isActive: true,
            isRecurring: false,
            recurringSchedule: nil,
            prizeDescription: "1000 XP + Clash Sampiyon Rozeti",
            rankRequirement: "Platinum+",
            entryFee: 100,
            coverImageURL: nil,
            rules: "5v5 tek eliminasyon. Pick/ban suresi 60 saniye. AFK = diskalifiye.",
            createdAt: Date().addingTimeInterval(-86400)
        ),

        // 5. Workshop — CS2 Aim Egitimi
        GamingEvent(
            id: "event-005",
            title: "CS2 Aim Workshop",
            description: "Profesyonel oyuncudan aim gelistirme teknikleri. Crosshair placement ve spray control.",
            game: GameCatalog.allGames.first { $0.id == "counter-strike-2" },
            eventType: .workshop,
            platform: .pc,
            hostID: "user-020",
            hostName: "ProCoach",
            participants: Array(1...12).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 20,
            teamSize: nil,
            startDate: Date().addingTimeInterval(3600),
            endDate: Date().addingTimeInterval(3600 + 5400),
            isActive: true,
            isRecurring: false,
            recurringSchedule: nil,
            prizeDescription: "200 XP + Workshop Sertifikasi",
            rankRequirement: nil,
            entryFee: nil,
            coverImageURL: nil,
            rules: "Discord sesli kanal uzerinden canli egitim. Kamera opsiyonel.",
            createdAt: Date().addingTimeInterval(-43200)
        ),

        // 6. Izleme Partisi — Worlds
        GamingEvent(
            id: "event-006",
            title: "LoL Worlds 2025 Izleme Partisi",
            description: "Dunya sampiyonasini birlikte izleyelim! Canli yorum ve tahmin yarismasi.",
            game: GameCatalog.allGames.first { $0.id == "league-of-legends" },
            eventType: .watchParty,
            platform: nil,
            hostID: "user-025",
            hostName: "EsportsFan",
            participants: Array(1...45).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 100,
            teamSize: nil,
            startDate: Date().addingTimeInterval(345600),
            endDate: Date().addingTimeInterval(345600 + 18000),
            isActive: true,
            isRecurring: false,
            recurringSchedule: nil,
            prizeDescription: "Tahmin yarismasi birincisine 250 XP",
            rankRequirement: nil,
            entryFee: nil,
            coverImageURL: nil,
            rules: "Discord uzerinden izleme. Tahminler mac baslmadan once yapilmalidir.",
            createdAt: Date().addingTimeInterval(-518400)
        ),

        // 7. Topluluk — Minecraft Build
        GamingEvent(
            id: "event-007",
            title: "Topluluk Minecraft Build Yarismasi",
            description: "En yaratici yapıyı insa et! Tema: 'Gelecek Sehri'. Juri oylamasi ile kazanan belirlenir.",
            game: GameCatalog.allGames.first { $0.id == "minecraft" },
            eventType: .community,
            platform: nil,
            hostID: "user-030",
            hostName: "BuildMaster",
            participants: Array(1...15).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 25,
            teamSize: nil,
            startDate: Date().addingTimeInterval(432000),
            endDate: Date().addingTimeInterval(432000 + 86400),
            isActive: true,
            isRecurring: false,
            recurringSchedule: nil,
            prizeDescription: "750 XP + Master Builder Rozeti",
            rankRequirement: nil,
            entryFee: nil,
            coverImageURL: nil,
            rules: "48 saat icerisinde tema dahilinde yapi tamamlanmali. Mod kullanimi serbest.",
            createdAt: Date().addingTimeInterval(-172800)
        ),

        // 8. Challenge — Elden Ring Boss Rush
        GamingEvent(
            id: "event-008",
            title: "Elden Ring Boss Rush",
            description: "5 boss'u en hizli yenen kazanir! Speedrun formatinda challenge. Canli yayin zorunlu.",
            game: GameCatalog.allGames.first { $0.id == "elden-ring" },
            eventType: .challenge,
            platform: nil,
            hostID: "user-035",
            hostName: "SoulsRunner",
            participants: Array(1...8).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 16,
            teamSize: nil,
            startDate: Date().addingTimeInterval(518400),
            endDate: Date().addingTimeInterval(518400 + 7200),
            isActive: true,
            isRecurring: false,
            recurringSchedule: nil,
            prizeDescription: "400 XP + Boss Slayer Rozeti",
            rankRequirement: nil,
            entryFee: 25,
            coverImageURL: nil,
            rules: "Boss sirasi: Margit, Godrick, Rennala, Radahn, Morgott. Olum sayisi siniri yok.",
            createdAt: Date().addingTimeInterval(-86400)
        ),

        // 9. Sosyal Gece — Phasmophobia
        GamingEvent(
            id: "event-009",
            title: "Phasmophobia Korku Gecesi",
            description: "Karanlikta hayalet avina cikiyoruz! 4 kisilik gruplar halinde sirayla oynuyoruz.",
            game: GameCatalog.allGames.first { $0.id == "phasmophobia" },
            eventType: .socialNight,
            platform: .pc,
            hostID: "user-040",
            hostName: "GhostHunter",
            participants: Array(1...10).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 16,
            teamSize: 4,
            startDate: Date().addingTimeInterval(7200),
            endDate: nil,
            isActive: true,
            isRecurring: true,
            recurringSchedule: "Her Carsamba 23:00",
            prizeDescription: nil,
            rankRequirement: nil,
            entryFee: nil,
            coverImageURL: nil,
            rules: nil,
            createdAt: Date().addingTimeInterval(-1209600)
        ),

        // 10. Workshop — Strateji
        GamingEvent(
            id: "event-010",
            title: "Civ VI Strateji Masterclass",
            description: "Immortal zorlukta kazanma stratejileri. Medeniyet secimi, diplomasi ve savas taktikleri.",
            game: GameCatalog.allGames.first { $0.id == "civilization-vi" },
            eventType: .workshop,
            platform: .pc,
            hostID: "user-045",
            hostName: "StrategyGuru",
            participants: Array(1...6).map { "user-\(String(format: "%03d", $0))" },
            maxParticipants: 15,
            teamSize: nil,
            startDate: Date().addingTimeInterval(604800),
            endDate: Date().addingTimeInterval(604800 + 3600),
            isActive: true,
            isRecurring: false,
            recurringSchedule: nil,
            prizeDescription: "150 XP",
            rankRequirement: nil,
            entryFee: nil,
            coverImageURL: nil,
            rules: "Canli strateji sunumu + soru-cevap. Screen share zorunlu.",
            createdAt: Date().addingTimeInterval(-259200)
        ),
    ]
}
