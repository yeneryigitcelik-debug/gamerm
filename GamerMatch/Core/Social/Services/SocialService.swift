import Foundation
import Supabase

// MARK: - Sosyal ozellikler servisi protokolu
// LFG (Looking For Group) gonderileri ve siralama tablosu islemleri icin soyutlama katmani.

protocol SocialServiceProtocol {

    /// Filtrelere gore LFG gonderilerini getirir
    /// - Parameter filters: Opsiyonel filtreler (oyun, platform, zaman dilimi, bos slot)
    /// - Returns: Filtrelenmis LFG gonderi listesi
    func fetchLFGPosts(filters: LFGFilters?) async throws -> [LFGPost]

    /// Yeni bir LFG gonderisi olusturur
    /// - Parameter post: Olusturulacak gonderi verisi
    func createLFGPost(_ post: LFGPost) async throws

    /// Kullaniciyi bir LFG gonderisine katilimci olarak ekler
    /// - Parameters:
    ///   - postID: Gonderinin benzersiz kimlik degeri
    ///   - userID: Katilacak kullanicinin kimlik degeri
    func joinLFGPost(postID: String, userID: String) async throws

    /// Kullaniciyi bir LFG gonderisinden cikarir
    /// - Parameters:
    ///   - postID: Gonderinin benzersiz kimlik degeri
    ///   - userID: Ayrilacak kullanicinin kimlik degeri
    func leaveLFGPost(postID: String, userID: String) async throws

    /// Bir LFG gonderisini siler (yalnizca yazan kullanici)
    /// - Parameter postID: Silinecek gonderinin benzersiz kimlik degeri
    func deleteLFGPost(postID: String) async throws

    /// Belirtilen turdeki siralama tablosunu getirir
    /// - Parameter type: Siralama turu (en cok eslesme, en yuksek seviye vb.)
    /// - Returns: Siralama giris listesi
    func fetchLeaderboard(type: LeaderboardType) async throws -> [LeaderboardEntry]

    // MARK: - Etkinlik Islemleri

    /// Yaklasan aktif etkinlikleri getirir
    /// - Returns: Baslangic tarihine gore siralanmis etkinlik listesi
    func fetchUpcomingEvents() async throws -> [GamingEvent]

    /// Yeni bir etkinlik olusturur
    /// - Parameter event: Olusturulacak etkinlik verisi
    func createEvent(_ event: GamingEvent) async throws

    /// Kullaniciyi bir etkinlige katilimci olarak ekler
    /// - Parameters:
    ///   - eventID: Etkinligin benzersiz kimlik degeri
    ///   - userID: Katilacak kullanicinin kimlik degeri
    func joinEvent(eventID: String, userID: String) async throws

    /// Kullaniciyi bir etkinlikten cikarir
    /// - Parameters:
    ///   - eventID: Etkinligin benzersiz kimlik degeri
    ///   - userID: Ayrilacak kullanicinin kimlik degeri
    func leaveEvent(eventID: String, userID: String) async throws
}

// MARK: - LFG Filtreleri

/// LFG gonderilerini filtrelemek icin kullanilan parametreler
struct LFGFilters {

    /// Filtrelenmek istenen oyun (nil ise tum oyunlar)
    var game: Game?

    /// Filtrelenmek istenen platform (nil ise tum platformlar)
    var platform: GamingPlatform?

    /// Filtrelenmek istenen zaman dilimi (nil ise tum zamanlar)
    var timeSlot: TimeSlot?

    /// Yalnizca bos slotu olan gonderileri goster
    var hasOpenSlots: Bool = true
}

// MARK: - Siralama turu

/// Siralama tablosu kategorileri
enum LeaderboardType: String, CaseIterable {
    case mostMatches
    case highestLevel
    case mostGamesPlayed
    case mostActive

    /// Kullanici arayuzunde gosterilecek tur adi
    var displayName: String {
        switch self {
        case .mostMatches:
            return "En Cok Eslesme"
        case .highestLevel:
            return "En Yuksek Seviye"
        case .mostGamesPlayed:
            return "En Cok Oyun"
        case .mostActive:
            return "En Aktif"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .mostMatches:
            return "heart.fill"
        case .highestLevel:
            return "star.fill"
        case .mostGamesPlayed:
            return "gamecontroller.fill"
        case .mostActive:
            return "flame.fill"
        }
    }

    /// Supabase sorgusunda kullanilacak siralanacak sutun adi
    var sortColumn: String {
        switch self {
        case .mostMatches:
            return "xp_points"
        case .highestLevel:
            return "level"
        case .mostGamesPlayed:
            return "xp_points"
        case .mostActive:
            return "last_active"
        }
    }
}

// MARK: - Siralama giris modeli

/// Siralama tablosundaki tek bir kullanici satirini temsil eder
struct LeaderboardEntry: Identifiable {

    /// Benzersiz kimlik (kullanici ID'si ile ayni)
    let id: String

    /// Kullanici bilgileri
    let user: User

    /// Siralamdaki pozisyon (1'den baslar)
    let rank: Int

    /// Siralama puani (ture gore degisir)
    let score: Int
}

// MARK: - Onizleme icin ornek veriler

extension LeaderboardEntry {

    static let previewList: [LeaderboardEntry] = [
        LeaderboardEntry(
            id: "lb-001",
            user: User.preview,
            rank: 1,
            score: 9850
        ),
        LeaderboardEntry(
            id: "lb-002",
            user: User.preview,
            rank: 2,
            score: 8720
        ),
        LeaderboardEntry(
            id: "lb-003",
            user: User.preview,
            rank: 3,
            score: 7500
        ),
        LeaderboardEntry(
            id: "lb-004",
            user: User.preview,
            rank: 4,
            score: 6100
        ),
        LeaderboardEntry(
            id: "lb-005",
            user: User.preview,
            rank: 5,
            score: 5430
        )
    ]
}

// MARK: - Sosyal hata tipleri

/// Sosyal islemlerde olusabilecek hatalari yoneten enum
enum SocialError: LocalizedError {
    case postNotFound
    case postIsFull
    case alreadyJoined
    case notParticipant
    case notAuthor
    case networkError
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .postNotFound:
            return "Gonderi bulunamadi. Silinmis olabilir."
        case .postIsFull:
            return "Bu gonderide bos slot kalmadi."
        case .alreadyJoined:
            return "Bu gonderiye zaten katildiniz."
        case .notParticipant:
            return "Bu gonderinin katilimcisi degilsiniz."
        case .notAuthor:
            return "Yalnizca gonderiyi yazan kisi silebilir."
        case .networkError:
            return "Baglanti hatasi. Internet baglantinizi kontrol edin."
        case .unknown(let message):
            return message
        }
    }
}

// MARK: - Supabase tabanli sosyal servis

class SocialService: SocialServiceProtocol {

    // MARK: - Ozellikler

    private let client = SupabaseManager.shared.client

    /// Etkinlik islemleri icin delege edilen servis
    private let eventService = EventService()

    // MARK: - LFG Gonderileri

    func fetchLFGPosts(filters: LFGFilters?) async throws -> [LFGPost] {
        do {
            var query = client.database
                .from(SupabaseManager.Table.lfgPosts)
                .select()
                .eq("is_active", value: true)

            // Filtreleri order()'dan once uygula
            if let game = filters?.game {
                query = query.eq("game_id", value: game.id)
            }
            if let platform = filters?.platform {
                query = query.eq("platform", value: platform.rawValue)
            }

            var posts: [LFGPost] = try await query
                .order("created_at", ascending: false)
                .execute().value

            // Bos slot filtresini istemci tarafinda uygula
            if let filters, filters.hasOpenSlots {
                posts = posts.filter { !$0.isFull }
            }

            // Zaman dilimi filtresini istemci tarafinda uygula
            if let timeSlot = filters?.timeSlot {
                posts = posts.filter { post in
                    guard let scheduledTime = post.scheduledTime else { return false }
                    let hour = Calendar.current.component(.hour, from: scheduledTime)
                    return Self.matchesTimeSlot(hour: hour, slot: timeSlot)
                }
            }

            return posts
        } catch {
            throw SocialError.networkError
        }
    }

    func createLFGPost(_ post: LFGPost) async throws {
        do {
            try await client.database
                .from(SupabaseManager.Table.lfgPosts)
                .insert(post)
                .execute()
        } catch {
            throw SocialError.networkError
        }
    }

    func joinLFGPost(postID: String, userID: String) async throws {
        do {
            // Gonderiyi oku
            let post: LFGPost = try await client.database
                .from(SupabaseManager.Table.lfgPosts)
                .select()
                .eq("id", value: postID)
                .single()
                .execute()
                .value

            guard !post.isFull else {
                throw SocialError.postIsFull
            }

            guard !post.participants.contains(userID) else {
                throw SocialError.alreadyJoined
            }

            // Katilimci listesine ekle ve slot sayisini artir
            var updatedParticipants = post.participants
            updatedParticipants.append(userID)
            let updatedSlots = post.slotsFilled + 1

            try await client.database
                .from(SupabaseManager.Table.lfgPosts)
                .update([
                    "participants": AnyJSON.array(updatedParticipants.map { AnyJSON.string($0) }),
                    "slots_filled": AnyJSON.double(Double(updatedSlots))
                ])
                .eq("id", value: postID)
                .execute()
        } catch let error as SocialError {
            throw error
        } catch {
            throw SocialError.networkError
        }
    }

    func leaveLFGPost(postID: String, userID: String) async throws {
        do {
            // Gonderiyi oku
            let post: LFGPost = try await client.database
                .from(SupabaseManager.Table.lfgPosts)
                .select()
                .eq("id", value: postID)
                .single()
                .execute()
                .value

            guard post.participants.contains(userID) else {
                throw SocialError.notParticipant
            }

            // Katilimci listesinden cikar ve slot sayisini azalt
            var updatedParticipants = post.participants
            updatedParticipants.removeAll { $0 == userID }
            let updatedSlots = max(post.slotsFilled - 1, 0)

            try await client.database
                .from(SupabaseManager.Table.lfgPosts)
                .update([
                    "participants": AnyJSON.array(updatedParticipants.map { AnyJSON.string($0) }),
                    "slots_filled": AnyJSON.double(Double(updatedSlots))
                ])
                .eq("id", value: postID)
                .execute()
        } catch let error as SocialError {
            throw error
        } catch {
            throw SocialError.networkError
        }
    }

    func deleteLFGPost(postID: String) async throws {
        do {
            try await client.database
                .from(SupabaseManager.Table.lfgPosts)
                .delete()
                .eq("id", value: postID)
                .execute()
        } catch {
            throw SocialError.networkError
        }
    }

    // MARK: - Siralama Tablosu

    func fetchLeaderboard(type: LeaderboardType) async throws -> [LeaderboardEntry] {
        do {
            let users: [User] = try await client.database
                .from(SupabaseManager.Table.users)
                .select()
                .order(type.sortColumn, ascending: false)
                .limit(50)
                .execute()
                .value

            let entries: [LeaderboardEntry] = users.enumerated().compactMap { index, user in
                let score: Int
                switch type {
                case .mostMatches:
                    score = user.xpPoints
                case .highestLevel:
                    score = user.level
                case .mostGamesPlayed:
                    score = user.gamerProfile.favoriteGames.count
                case .mostActive:
                    // Aktiflik skoru: son 24 saat icinde ise yuksek puan
                    let hoursSinceActive = Int(Date().timeIntervalSince(user.lastActive) / 3600)
                    score = max(1000 - hoursSinceActive, 0)
                }

                return LeaderboardEntry(
                    id: user.id,
                    user: user,
                    rank: index + 1,
                    score: score
                )
            }

            return entries
        } catch {
            throw SocialError.networkError
        }
    }

    // MARK: - Yardimci metodlar

    /// Verilen saatin belirtilen zaman dilimine uyup uymadigini kontrol eder
    private static func matchesTimeSlot(hour: Int, slot: TimeSlot) -> Bool {
        switch slot {
        case .morning:
            return hour >= 6 && hour < 12
        case .afternoon:
            return hour >= 12 && hour < 17
        case .evening:
            return hour >= 17 && hour < 21
        case .night:
            return hour >= 21 && hour < 24
        case .lateNight:
            return hour >= 0 && hour < 6
        }
    }

    // MARK: - Etkinlik Islemleri (EventService'e delege edilir)

    func fetchUpcomingEvents() async throws -> [GamingEvent] {
        try await eventService.fetchUpcomingEvents()
    }

    func createEvent(_ event: GamingEvent) async throws {
        try await eventService.createEvent(event)
    }

    func joinEvent(eventID: String, userID: String) async throws {
        try await eventService.joinEvent(eventID: eventID, userID: userID)
    }

    func leaveEvent(eventID: String, userID: String) async throws {
        try await eventService.leaveEvent(eventID: eventID, userID: userID)
    }
}
