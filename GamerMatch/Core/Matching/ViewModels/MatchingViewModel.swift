import Foundation
import SwiftUI

// MARK: - Eslestirme ekrani ViewModel
// Profil kartlarinin yuklenmesi, swipe islemleri, eslesme popup yonetimi ve kalan hak takibini yonetir.

@MainActor
class MatchingViewModel: ObservableObject {

    // MARK: - Yayinlanan ozellikler

    /// Gosterilecek potansiyel eslesme profilleri
    @Published var potentialMatches: [User] = []

    /// Suanki kart indeksi
    @Published var currentIndex = 0

    /// Profiller yukleniyor mu
    @Published var isLoading = false

    /// Eslesme popup'i gosteriliyor mu
    @Published var showMatchPopup = false

    /// Eslesen kullanici bilgisi (popup icin)
    @Published var matchedUser: User?

    /// Eslesen kullaniciyla ortak oyunlar
    @Published var matchedCommonGames: [Game] = []

    /// Eslesen kullaniciyla uyumluluk puani
    @Published var matchedCompatibilityScore: Double = 0

    /// Kalan gunluk swipe hakki
    @Published var remainingSwipes: Int = AppConstants.Swipe.dailyFreeLimit

    /// Kalan gunluk super like hakki
    @Published var remainingSuperLikes: Int = AppConstants.Swipe.superLikeFreeDaily

    /// Hata mesaji
    @Published var errorMessage: String?

    /// Filtre sayfasi gosteriliyor mu
    @Published var showFilters = false

    // MARK: - Servisler

    private let matchingService: MatchingServiceProtocol

    // MARK: - Hesaplanan ozellikler

    /// Suanki profil karti
    var currentProfile: User? {
        guard currentIndex < potentialMatches.count else { return nil }
        return potentialMatches[currentIndex]
    }

    /// Gosterilecek daha fazla profil var mi
    var hasMoreProfiles: Bool {
        currentIndex < potentialMatches.count
    }

    /// Swipe hakki kaldi mi
    var canSwipe: Bool {
        remainingSwipes > 0
    }

    /// Super like hakki kaldi mi
    var canSuperLike: Bool {
        remainingSuperLikes > 0
    }

    // MARK: - Baslatma

    init(matchingService: MatchingServiceProtocol = MatchingService()) {
        self.matchingService = matchingService
    }

    // MARK: - Profil yukleme

    /// Mevcut kullanici icin potansiyel eslesmeler yukler.
    /// - Parameter user: Mevcut kullanici
    func loadProfiles(for user: User) async {
        guard !isLoading else { return }

        isLoading = true
        errorMessage = nil

        do {
            let profiles = try await matchingService.fetchPotentialMatches(for: user)
            potentialMatches = profiles
            currentIndex = 0
        } catch {
            errorMessage = String(localized: "discover.error.loadFailed")
        }

        isLoading = false
    }

    // MARK: - Swipe islemleri

    /// Saga kaydir (begeni).
    /// - Parameters:
    ///   - user: Hedef kullanici
    ///   - currentUser: Mevcut kullanici
    func swipeRight(on user: User, currentUser: User) async {
        guard canSwipe else {
            errorMessage = String(localized: "discover.error.swipesExhausted")
            HapticManager.warning()
            return
        }

        HapticManager.medium()

        do {
            let isMatch = try await matchingService.swipeRight(
                currentUserID: currentUser.id,
                targetUserID: user.id
            )

            remainingSwipes -= 1
            advanceToNextProfile()

            if isMatch {
                handleMatch(with: user, currentUser: currentUser)
            }
        } catch {
            errorMessage = String(localized: "discover.error.swipeFailed")
            HapticManager.error()
        }
    }

    /// Sola kaydir (gecme).
    /// - Parameters:
    ///   - user: Hedef kullanici
    ///   - currentUser: Mevcut kullanici
    func swipeLeft(on user: User, currentUser: User) async {
        guard canSwipe else {
            errorMessage = String(localized: "discover.error.swipesExhausted")
            HapticManager.warning()
            return
        }

        HapticManager.light()

        do {
            try await matchingService.swipeLeft(
                currentUserID: currentUser.id,
                targetUserID: user.id
            )
            remainingSwipes -= 1
            advanceToNextProfile()
        } catch {
            errorMessage = String(localized: "discover.error.swipeFailed")
            HapticManager.error()
        }
    }

    /// Super Like gonderir.
    /// - Parameters:
    ///   - user: Hedef kullanici
    ///   - currentUser: Mevcut kullanici
    func superLike(on user: User, currentUser: User) async {
        guard canSuperLike else {
            errorMessage = String(localized: "discover.error.superLikesExhausted")
            HapticManager.warning()
            return
        }

        HapticManager.heavy()

        do {
            let isMatch = try await matchingService.superLike(
                currentUserID: currentUser.id,
                targetUserID: user.id
            )

            remainingSuperLikes -= 1
            remainingSwipes -= 1
            advanceToNextProfile()

            if isMatch {
                handleMatch(with: user, currentUser: currentUser)
            }
        } catch {
            errorMessage = String(localized: "discover.error.superLikeFailed")
            HapticManager.error()
        }
    }

    /// Son swipe islemini geri alir.
    /// - Parameter currentUser: Mevcut kullanici
    func undoLastSwipe(currentUser: User) async {
        guard currentIndex > 0 else { return }

        do {
            try await matchingService.undoLastSwipe(userID: currentUser.id)
            currentIndex -= 1
            remainingSwipes += 1
            HapticManager.selection()
        } catch {
            errorMessage = String(localized: "discover.error.undoFailed")
            HapticManager.error()
        }
    }

    /// Verilen kullanici icin uyumluluk puanini hesaplar.
    /// - Parameters:
    ///   - targetUser: Hedef kullanici
    ///   - currentUser: Mevcut kullanici
    /// - Returns: 0-100 arasi uyumluluk puani
    func compatibilityScore(for targetUser: User, currentUser: User) -> Double {
        matchingService.calculateCompatibility(user1: currentUser, user2: targetUser)
    }

    /// Iki kullanici arasindaki ortak oyunlari hesaplar.
    /// - Parameters:
    ///   - targetUser: Hedef kullanici
    ///   - currentUser: Mevcut kullanici
    /// - Returns: Ortak oyunlar listesi
    func commonGames(for targetUser: User, currentUser: User) -> [Game] {
        let ids1 = Set(currentUser.gamerProfile.favoriteGames.map { $0.id })
        return targetUser.gamerProfile.favoriteGames.filter { ids1.contains($0.id) }
    }

    // MARK: - Match popup kapatma

    /// Eslesme popup'ini kapatir.
    func dismissMatchPopup() {
        withAnimation(.easeOut(duration: AppConstants.Animation.standard)) {
            showMatchPopup = false
            matchedUser = nil
            matchedCommonGames = []
            matchedCompatibilityScore = 0
        }
    }

    // MARK: - Ozel metodlar

    /// Sonraki profile gecer.
    private func advanceToNextProfile() {
        withAnimation(.spring(response: 0.4, dampingFraction: 0.75)) {
            currentIndex += 1
        }
    }

    /// Eslesme durumunu yonetir: popup verilerini hazirlar ve gosterir.
    private func handleMatch(with user: User, currentUser: User) {
        matchedUser = user
        matchedCompatibilityScore = matchingService.calculateCompatibility(
            user1: currentUser,
            user2: user
        )

        let ids1 = Set(currentUser.gamerProfile.favoriteGames.map { $0.id })
        matchedCommonGames = user.gamerProfile.favoriteGames.filter {
            ids1.contains($0.id)
        }

        HapticManager.success()

        withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
            showMatchPopup = true
        }
    }
}

// MARK: - Onizleme icin mock servis

class MockMatchingService: MatchingServiceProtocol {

    func fetchPotentialMatches(for user: User) async throws -> [User] {
        return User.previewList
    }

    func swipeRight(currentUserID: String, targetUserID: String) async throws -> Bool {
        return Bool.random()
    }

    func swipeLeft(currentUserID: String, targetUserID: String) async throws {}

    func superLike(currentUserID: String, targetUserID: String) async throws -> Bool {
        return true
    }

    func calculateCompatibility(user1: User, user2: User) -> Double {
        return Double.random(in: 45...98)
    }

    func undoLastSwipe(userID: String) async throws {}
}

// MARK: - Onizleme icin kullanici listesi

extension User {

    static let previewList: [User] = [
        User(
            id: "preview-002",
            displayName: "NightHunter",
            gamerTag: "NightHunter#7890",
            age: 23,
            gender: .female,
            bio: "MMORPG ve RPG sever. Gece kusu, raid takimi ariyorum!",
            photos: [
                "https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=400",
                "https://images.unsplash.com/photo-1529626455594-4ff0802cfb7e?w=400"
            ],
            avatarURL: "https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200",
            latitude: 41.01, longitude: 28.97,
            gamerProfile: GamerProfile(
                favoriteGames: Game.previewList,
                platforms: [.pc, .playstation],
                gamingStyle: .competitive,
                skillLevel: .pro,
                playSchedule: PlaySchedule(
                    preferredDays: [.friday, .saturday],
                    preferredTimeSlot: .night,
                    timezone: "Europe/Istanbul"
                ),
                favoriteGenres: [.fps, .mmorpg],
                weeklyPlayHours: HoursRange(min: 15, max: 30),
                lookingFor: [.duoPartner, .raidTeam],
                personalityTraits: [.tryhard, .nightOwl]
            ),
            preferences: .default,
            isPremium: true,
            xpPoints: 2400,
            level: 12,
            lastActive: Date(),
            createdAt: Date(),
            isVerified: true,
            reportCount: 0,
            blockedUsers: []
        ),
        User(
            id: "preview-003",
            displayName: "CasualVibes",
            gamerTag: "CasualVibes#4567",
            age: 28,
            gender: .male,
            bio: "Casual gamer, hafta sonlari co-op oynarim. Toxic-free ortam ariyorum.",
            photos: [
                "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400"
            ],
            avatarURL: "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200",
            latitude: 41.01, longitude: 28.97,
            gamerProfile: GamerProfile(
                favoriteGames: [Game.preview],
                platforms: [.pc, .xbox],
                gamingStyle: .casual,
                skillLevel: .average,
                playSchedule: PlaySchedule(
                    preferredDays: [.saturday, .sunday],
                    preferredTimeSlot: .evening,
                    timezone: "Europe/Istanbul"
                ),
                favoriteGenres: [.rpg, .sandbox],
                weeklyPlayHours: HoursRange(min: 5, max: 15),
                lookingFor: [.casualFriend, .gamingBuddy],
                personalityTraits: [.casual, .toxicFree]
            ),
            preferences: .default,
            isPremium: false,
            xpPoints: 800,
            level: 4,
            lastActive: Date().addingTimeInterval(-600),
            createdAt: Date(),
            isVerified: false,
            reportCount: 0,
            blockedUsers: []
        ),
        User(
            id: "preview-004",
            displayName: "eSportQueen",
            gamerTag: "eSportQueen#0001",
            age: 21,
            gender: .female,
            bio: "Valorant & LoL main. Turnuva takimi kuruyorum!",
            photos: [
                "https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=400",
                "https://images.unsplash.com/photo-1524504388940-b1c1722653e1?w=400",
                "https://images.unsplash.com/photo-1517841905240-472988babdf9?w=400"
            ],
            avatarURL: "https://images.unsplash.com/photo-1438761681033-6461ffad8d80?w=200",
            latitude: 41.01, longitude: 28.97,
            gamerProfile: GamerProfile(
                favoriteGames: Game.previewList,
                platforms: [.pc],
                gamingStyle: .competitive,
                skillLevel: .esports,
                playSchedule: PlaySchedule(
                    preferredDays: DayOfWeek.allCases,
                    preferredTimeSlot: .night,
                    timezone: "Europe/Istanbul"
                ),
                favoriteGenres: [.fps, .moba],
                weeklyPlayHours: HoursRange(min: 30, max: 50),
                lookingFor: [.duoPartner, .contentCollab],
                personalityTraits: [.tryhard, .shotcaller, .streamer]
            ),
            preferences: .default,
            isPremium: true,
            xpPoints: 5200,
            level: 22,
            lastActive: Date(),
            createdAt: Date(),
            isVerified: true,
            reportCount: 0,
            blockedUsers: []
        )
    ]
}
