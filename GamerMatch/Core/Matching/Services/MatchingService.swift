import Foundation
import Supabase
import CoreLocation

// MARK: - Eslestirme servisi protokolu

protocol MatchingServiceProtocol {
    func fetchPotentialMatches(for user: User) async throws -> [User]
    func swipeRight(currentUserID: String, targetUserID: String) async throws -> Bool
    func swipeLeft(currentUserID: String, targetUserID: String) async throws
    func superLike(currentUserID: String, targetUserID: String) async throws -> Bool
    func calculateCompatibility(user1: User, user2: User) -> Double
    func undoLastSwipe(userID: String) async throws
}

// MARK: - Swipe yonu

enum SwipeDirection: String, Codable {
    case left
    case right
    case superLike = "super_like"
}

// MARK: - Swipe kayit modeli

struct SwipeRecord: Codable {
    let targetUserID: String
    let direction: SwipeDirection
    let timestamp: Date
}

// MARK: - Supabase swipe satir modeli (veritabanina yazmak icin)

private struct SwipeRow: Codable {
    let swiperID: String
    let swipedID: String
    let direction: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case swiperID = "swiper_id"
        case swipedID = "swiped_id"
        case direction
        case createdAt = "created_at"
    }
}

// MARK: - Supabase match satir modeli

private struct MatchRow: Codable {
    let id: String
    let user1ID: String
    let user2ID: String
    let compatibilityScore: Double
    let commonGames: [Game]
    let matchedAt: String
    let isActive: Bool
    let gameInviteSent: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case user1ID = "user1_id"
        case user2ID = "user2_id"
        case compatibilityScore = "compatibility_score"
        case commonGames = "common_games"
        case matchedAt = "matched_at"
        case isActive = "is_active"
        case gameInviteSent = "game_invite_sent"
    }
}

// MARK: - Eslestirme servisi
// Uyumluluk hesaplama, swipe islemleri ve eslesme kontrollerini yonetir.

class MatchingService: MatchingServiceProtocol {

    // MARK: - Ozellikler

    private let client = SupabaseManager.shared.client

    /// Son yapilan swipe (geri alma icin)
    private var lastSwipeRecord: SwipeRecord?

    // MARK: - Potansiyel eslesmeler

    /// Kullanicinin tercihlerine gore potansiyel profilleri getirir.
    /// - Parameter user: Mevcut kullanici
    /// - Returns: Tercih filtrelerine uyan ve daha once swipe yapilmamis kullanicilar
    func fetchPotentialMatches(for user: User) async throws -> [User] {
        // 1. Daha once swipe yapilan kullanicilari al
        let swipedIDs = try await fetchSwipedUserIDs(for: user.id)

        // 2. Engellenen kullanicilari dahil et
        let excludedIDs = Set(swipedIDs + user.blockedUsers + [user.id])

        // 3. Supabase'den kullanicilari cek
        let allUsers: [User] = try await client.database
            .from(SupabaseManager.Table.users)
            .select()
            .limit(50)
            .execute()
            .value

        // 4. Tercihlere gore filtrele
        let filtered = allUsers.filter { candidate in
            guard !excludedIDs.contains(candidate.id) else { return false }

            let prefs = user.preferences

            // Yas filtresi
            guard prefs.ageRange.contains(candidate.age) else { return false }

            // Cinsiyet filtresi
            guard prefs.preferredGenders.contains(candidate.gender) else { return false }

            // Platform filtresi -- en az 1 ortak platform
            let commonPlatforms = Set(prefs.preferredPlatforms)
                .intersection(Set(candidate.gamerProfile.platforms))
            if !prefs.preferredPlatforms.isEmpty && commonPlatforms.isEmpty {
                return false
            }

            // Sadece dogrulanmis
            if prefs.showOnlyVerified && !candidate.isVerified {
                return false
            }

            // Sadece cevrimici
            if prefs.showOnlyOnline {
                let fiveMinutesAgo = Date().addingTimeInterval(-5 * 60)
                if candidate.lastActive < fiveMinutesAgo {
                    return false
                }
            }

            return true
        }

        // 5. Uyumluluk puanina gore sirala (yuksekten dusuge)
        let sorted = filtered
            .map { candidate in
                (user: candidate, score: calculateCompatibility(user1: user, user2: candidate))
            }
            .sorted { $0.score > $1.score }
            .map { $0.user }

        return sorted
    }

    // MARK: - Swipe islemleri

    /// Saga kaydir (begeni). Karsilikli eslesme varsa true dondurur.
    /// - Parameters:
    ///   - currentUserID: Swipe yapan kullanicinin ID'si
    ///   - targetUserID: Hedef kullanicinin ID'si
    /// - Returns: Karsilikli eslesme varsa true
    func swipeRight(currentUserID: String, targetUserID: String) async throws -> Bool {
        // Swipe kaydini olustur
        let swipeRow = SwipeRow(
            swiperID: currentUserID,
            swipedID: targetUserID,
            direction: SwipeDirection.right.rawValue,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )

        try await client.database
            .from(SupabaseManager.Table.swipes)
            .upsert(swipeRow)
            .execute()

        // Son swipe kaydini sakla (geri alma icin)
        lastSwipeRecord = SwipeRecord(
            targetUserID: targetUserID,
            direction: .right,
            timestamp: Date()
        )

        // Karsilikli eslesme kontrolu
        let isMatch = try await checkMutualMatch(
            currentUserID: currentUserID,
            targetUserID: targetUserID
        )

        if isMatch {
            try await createMatch(userID1: currentUserID, userID2: targetUserID)
            return true
        }

        return false
    }

    /// Sola kaydir (gecme).
    /// - Parameters:
    ///   - currentUserID: Swipe yapan kullanicinin ID'si
    ///   - targetUserID: Hedef kullanicinin ID'si
    func swipeLeft(currentUserID: String, targetUserID: String) async throws {
        let swipeRow = SwipeRow(
            swiperID: currentUserID,
            swipedID: targetUserID,
            direction: SwipeDirection.left.rawValue,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )

        try await client.database
            .from(SupabaseManager.Table.swipes)
            .upsert(swipeRow)
            .execute()

        lastSwipeRecord = SwipeRecord(
            targetUserID: targetUserID,
            direction: .left,
            timestamp: Date()
        )
    }

    /// Super Like gonderir. Karsilikli eslesme varsa true dondurur.
    /// - Parameters:
    ///   - currentUserID: Swipe yapan kullanicinin ID'si
    ///   - targetUserID: Hedef kullanicinin ID'si
    /// - Returns: Karsilikli eslesme varsa true
    func superLike(currentUserID: String, targetUserID: String) async throws -> Bool {
        let swipeRow = SwipeRow(
            swiperID: currentUserID,
            swipedID: targetUserID,
            direction: SwipeDirection.superLike.rawValue,
            createdAt: ISO8601DateFormatter().string(from: Date())
        )

        try await client.database
            .from(SupabaseManager.Table.swipes)
            .upsert(swipeRow)
            .execute()

        lastSwipeRecord = SwipeRecord(
            targetUserID: targetUserID,
            direction: .superLike,
            timestamp: Date()
        )

        // Karsilikli eslesme kontrolu
        let isMatch = try await checkMutualMatch(
            currentUserID: currentUserID,
            targetUserID: targetUserID
        )

        if isMatch {
            try await createMatch(userID1: currentUserID, userID2: targetUserID)
            return true
        }

        return false
    }

    /// Son yapilan swipe islemini geri alir.
    /// - Parameter userID: Kullanicinin ID'si
    func undoLastSwipe(userID: String) async throws {
        guard let record = lastSwipeRecord else { return }

        try await client.database
            .from(SupabaseManager.Table.swipes)
            .delete()
            .eq("swiper_id", value: userID)
            .eq("swiped_id", value: record.targetUserID)
            .execute()

        lastSwipeRecord = nil
    }

    // MARK: - Uyumluluk algoritmasi

    /// Iki kullanici arasindaki uyumluluk puanini hesaplar.
    ///
    /// Agirliklar:
    /// 1. Ortak Oyunlar (%30) - her ortak oyun +10, ayni top 3 +20
    /// 2. Platform Uyumu (%15) - en az 1 ortak +15
    /// 3. Oyun Tarzi (%15) - ayni tarz +15, tamamlayici +8
    /// 4. Oyun Zamani (%15) - ayni dilim +15, ortusme +10
    /// 5. Skill Level (%10) - ayni +10, 1 fark +5
    /// 6. Konum (%10) - <10km +10, <50km +7, <100km +5
    /// 7. Kisilik Traitleri (%5) - ortak traitler
    ///
    /// - Parameters:
    ///   - user1: Birinci kullanici
    ///   - user2: Ikinci kullanici
    /// - Returns: 0-100 arasi normalize edilmis uyumluluk puani
    func calculateCompatibility(user1: User, user2: User) -> Double {
        let profile1 = user1.gamerProfile
        let profile2 = user2.gamerProfile

        var totalScore: Double = 0

        // --- 1. Ortak Oyunlar (%30) ---
        let games1 = Set(profile1.favoriteGames.map { $0.id })
        let games2 = Set(profile2.favoriteGames.map { $0.id })
        let commonGames = games1.intersection(games2)

        var gameScore: Double = 0
        // Her ortak oyun icin +10 (maks 100)
        gameScore += Double(commonGames.count) * 10.0

        // Top 3 oyunlardaki ortaklik icin bonus
        let top3User1 = Set(profile1.favoriteGames.prefix(3).map { $0.id })
        let top3User2 = Set(profile2.favoriteGames.prefix(3).map { $0.id })
        let commonTop3 = top3User1.intersection(top3User2)
        gameScore += Double(commonTop3.count) * 20.0

        // Ortak turler icin ek puan
        let genres1 = Set(profile1.favoriteGenres)
        let genres2 = Set(profile2.favoriteGenres)
        let commonGenres = genres1.intersection(genres2)
        gameScore += Double(commonGenres.count) * 5.0

        gameScore = min(gameScore, 100.0)
        totalScore += gameScore * AppConstants.MatchWeights.commonGames

        // --- 2. Platform Uyumu (%15) ---
        let platforms1 = Set(profile1.platforms)
        let platforms2 = Set(profile2.platforms)
        let commonPlatforms = platforms1.intersection(platforms2)

        var platformScore: Double = 0
        if !commonPlatforms.isEmpty {
            // En az 1 ortak platform: temel puan
            platformScore = 60.0
            // Her ek ortak platform icin +15
            platformScore += Double(commonPlatforms.count - 1) * 15.0
        }
        platformScore = min(platformScore, 100.0)
        totalScore += platformScore * AppConstants.MatchWeights.platformMatch

        // --- 3. Oyun Tarzi (%15) ---
        var styleScore: Double = 0
        if profile1.gamingStyle == profile2.gamingStyle {
            // Birebir ayni tarz
            styleScore = 100.0
        } else if areComplementaryStyles(profile1.gamingStyle, profile2.gamingStyle) {
            // Tamamlayici tarzlar (competitive + mixed, casual + mixed gibi)
            styleScore = 55.0
        } else {
            styleScore = 20.0
        }
        totalScore += styleScore * AppConstants.MatchWeights.gamingStyle

        // --- 4. Oyun Zamani (%15) ---
        var scheduleScore: Double = 0
        let slot1 = profile1.playSchedule.preferredTimeSlot
        let slot2 = profile2.playSchedule.preferredTimeSlot

        if slot1 == slot2 {
            // Ayni zaman dilimi
            scheduleScore = 100.0
        } else if areAdjacentTimeSlots(slot1, slot2) {
            // Komsu zaman dilimleri (ortusme potansiyeli)
            scheduleScore = 65.0
        } else {
            scheduleScore = 15.0
        }

        // Ortak gunlerde bonus
        let days1 = Set(profile1.playSchedule.preferredDays)
        let days2 = Set(profile2.playSchedule.preferredDays)
        let commonDays = days1.intersection(days2)
        if !commonDays.isEmpty {
            let dayBonus = min(Double(commonDays.count) * 5.0, 20.0)
            scheduleScore = min(scheduleScore + dayBonus, 100.0)
        }

        totalScore += scheduleScore * AppConstants.MatchWeights.playSchedule

        // --- 5. Skill Level (%10) ---
        var skillScore: Double = 0
        let skillDiff = abs(
            profile1.skillLevel.numericValue - profile2.skillLevel.numericValue
        )

        switch skillDiff {
        case 0:
            skillScore = 100.0
        case 1:
            skillScore = 60.0
        case 2:
            skillScore = 30.0
        default:
            skillScore = 10.0
        }
        totalScore += skillScore * AppConstants.MatchWeights.skillLevel

        // --- 6. Konum (%10) ---
        var locationScore: Double = 0
        if let lat1 = user1.latitude, let lon1 = user1.longitude,
           let lat2 = user2.latitude, let lon2 = user2.longitude {
            let distance = distanceBetweenCoordinates(lat1: lat1, lon1: lon1, lat2: lat2, lon2: lon2)
            if distance < 10 {
                locationScore = 100.0
            } else if distance < 50 {
                locationScore = 70.0
            } else if distance < 100 {
                locationScore = 50.0
            } else if distance < 200 {
                locationScore = 25.0
            } else {
                locationScore = 10.0
            }
        } else {
            // Konum bilinmiyorsa orta deger ver
            locationScore = 40.0
        }
        totalScore += locationScore * AppConstants.MatchWeights.location

        // --- 7. Kisilik Traitleri (%5) ---
        let traits1 = Set(profile1.personalityTraits)
        let traits2 = Set(profile2.personalityTraits)
        let commonTraits = traits1.intersection(traits2)

        var traitScore: Double = 0
        if !traits1.isEmpty && !traits2.isEmpty {
            let traitRatio = Double(commonTraits.count) / Double(max(traits1.count, traits2.count))
            traitScore = traitRatio * 100.0
        } else {
            traitScore = 30.0
        }
        totalScore += traitScore * AppConstants.MatchWeights.personalityTraits

        // Sonucu 0-100 arasinda normalize et
        return min(max(totalScore, 0), 100)
    }

    // MARK: - Yardimci metodlar

    /// Daha once swipe yapilan kullanici ID'lerini getirir.
    private func fetchSwipedUserIDs(for userID: String) async throws -> [String] {
        struct SwipedRow: Codable {
            let swipedID: String

            enum CodingKeys: String, CodingKey {
                case swipedID = "swiped_id"
            }
        }

        let rows: [SwipedRow] = try await client.database
            .from(SupabaseManager.Table.swipes)
            .select("swiped_id")
            .eq("swiper_id", value: userID)
            .execute()
            .value

        return rows.map { $0.swipedID }
    }

    /// Karsilikli eslesme olup olmadigini kontrol eder.
    private func checkMutualMatch(currentUserID: String, targetUserID: String) async throws -> Bool {
        struct MutualSwipe: Codable {
            let direction: String
        }

        let rows: [MutualSwipe] = try await client.database
            .from(SupabaseManager.Table.swipes)
            .select("direction")
            .eq("swiper_id", value: targetUserID)
            .eq("swiped_id", value: currentUserID)
            .in("direction", values: [SwipeDirection.right.rawValue, SwipeDirection.superLike.rawValue])
            .execute()
            .value

        return !rows.isEmpty
    }

    /// Iki kullanici arasinda match kaydı olusturur.
    private func createMatch(userID1: String, userID2: String) async throws {
        // Her iki kullanicinin profillerini al
        let user1: User = try await client.database
            .from(SupabaseManager.Table.users)
            .select()
            .eq("id", value: userID1)
            .single()
            .execute()
            .value

        let user2: User = try await client.database
            .from(SupabaseManager.Table.users)
            .select()
            .eq("id", value: userID2)
            .single()
            .execute()
            .value

        // Ortak oyunlari bul
        let games1 = Set(user1.gamerProfile.favoriteGames.map { $0.id })
        let commonGamesArray = user2.gamerProfile.favoriteGames.filter { games1.contains($0.id) }

        let compatibility = calculateCompatibility(user1: user1, user2: user2)
        let matchID = "\(userID1)_\(userID2)"

        let matchRow = MatchRow(
            id: matchID,
            user1ID: userID1,
            user2ID: userID2,
            compatibilityScore: compatibility,
            commonGames: commonGamesArray,
            matchedAt: ISO8601DateFormatter().string(from: Date()),
            isActive: true,
            gameInviteSent: false
        )

        try await client.database
            .from(SupabaseManager.Table.matches)
            .upsert(matchRow)
            .execute()
    }

    /// Tamamlayici oyun tarzi cifleri
    private func areComplementaryStyles(
        _ style1: GamingStyle,
        _ style2: GamingStyle
    ) -> Bool {
        let complementaryPairs: Set<Set<GamingStyle>> = [
            [.competitive, .mixed],
            [.casual, .mixed],
            [.competitive, .speedrunner],
            [.casual, .collector],
            [.contentCreator, .competitive],
            [.contentCreator, .speedrunner]
        ]
        return complementaryPairs.contains([style1, style2])
    }

    /// Komsu zaman dilimleri cifleri
    private func areAdjacentTimeSlots(
        _ slot1: TimeSlot,
        _ slot2: TimeSlot
    ) -> Bool {
        let adjacentPairs: Set<Set<TimeSlot>> = [
            [.morning, .afternoon],
            [.afternoon, .evening],
            [.evening, .night],
            [.night, .lateNight],
            [.lateNight, .morning]
        ]
        return adjacentPairs.contains([slot1, slot2])
    }

    /// Iki koordinat arasindaki mesafeyi kilometre cinsinden hesaplar.
    private func distanceBetweenCoordinates(lat1: Double, lon1: Double, lat2: Double, lon2: Double) -> Double {
        let location1 = CLLocation(latitude: lat1, longitude: lon1)
        let location2 = CLLocation(latitude: lat2, longitude: lon2)
        return location1.distance(from: location2) / 1000.0
    }
}
