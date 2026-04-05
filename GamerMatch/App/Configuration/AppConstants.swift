import Foundation
import SwiftUI

// MARK: - Uygulama genelinde kullanilan sabitler
enum AppConstants {

    // MARK: - Uygulama bilgileri
    enum App {
        static let name = "GamerMatch"
        /// Kullaniciya gosterilen slogan (locale'a gore cevirilir).
        static var tagline: String { String(localized: "app.tagline") }
        static let minAge = 18
        static let maxAge = 99
    }

    // MARK: - Swipe limitleri
    enum Swipe {
        static let dailyFreeLimit = 20
        static let premiumLimit = Int.max
        static let superLikeFreeDaily = 1
        static let superLikePremiumDaily = 5
    }

    // MARK: - Profil limitleri
    enum Profile {
        static let maxPhotos = 6
        static let freeMaxPhotos = 4
        static let maxFavoriteGames = 10
        static let minFavoriteGames = 3
        static let maxBioLength = 500
        static let gamerTagMinLength = 3
        static let gamerTagMaxLength = 20
    }

    // MARK: - XP sistemi
    enum XP {
        static let profileComplete = 100
        static let dailyLogin = 10
        static let weekStreak = 50
        static let photoAdd = 20
        static let accountLink = 50
        static let matchMade = 25
        static let firstMessage = 15
        static let gameInviteSent = 20
        static let playedTogether = 50
        static let lfgJoin = 10
        static let verification = 100
    }

    // MARK: - Seviye sistemi
    enum Level {
        static let titles: [(level: Int, xp: Int, title: String)] = [
            (1, 0, "Noob"),
            (5, 500, "Gamer"),
            (10, 2000, "Veteran"),
            (20, 5000, "Elite"),
            (50, 15000, "Legend")
        ]

        /// Verilen seviye icin unvan dondurur
        static func title(for level: Int) -> String {
            // Seviyeye esit veya kucuk olan en yuksek basamagi bul
            let matched = titles.last { $0.level <= level }
            return matched?.title ?? "Noob"
        }

        /// Bir sonraki seviyeye ulasmak icin gereken toplam XP
        static func xpRequired(for level: Int) -> Int {
            let matched = titles.last { $0.level <= level }
            return matched?.xp ?? 0
        }
    }

    // MARK: - Eslestirme algoritmasi agirliklari
    enum MatchWeights {
        static let commonGames: Double = 0.30
        static let platformMatch: Double = 0.15
        static let gamingStyle: Double = 0.15
        static let playSchedule: Double = 0.15
        static let skillLevel: Double = 0.10
        static let location: Double = 0.10
        static let personalityTraits: Double = 0.05
    }

    // MARK: - Match skorlari
    enum MatchScore {
        static let goodMatch = 60.0
        static let greatMatch = 80.0
        static let perfectMatch = 90.0
    }

    // MARK: - Firebase koleksiyon isimleri
    enum Firebase {
        static let usersCollection = "users"
        static let matchesCollection = "matches"
        static let messagesSubcollection = "messages"
        static let swipesSubcollection = "swipes"
        static let lfgCollection = "lfg_posts"
        static let reportsCollection = "reports"
        static let gameCatalogCollection = "game_catalog"
    }

    // MARK: - Animasyon sureleri
    enum Animation {
        static let quick = 0.2
        static let standard = 0.35
        static let slow = 0.5
        static let spring = 0.6
    }

    // MARK: - Mesafe esikleri (km)
    enum Distance {
        static let nearby = 10
        static let city = 50
        static let region = 100
        static let defaultMax = 50
    }
}
