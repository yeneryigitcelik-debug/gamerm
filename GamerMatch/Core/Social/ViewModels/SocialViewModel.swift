import Foundation
import SwiftUI

// MARK: - Sosyal modul gorunum modeli
// LFG gonderileri, filtreler ve siralama tablosu islemlerini yonetir.
// Tum UI durumu guncellemeleri ana is parcaciginda gerceklestirilir.

@MainActor
class SocialViewModel: ObservableObject {

    // MARK: - LFG gonderi durumu

    /// Mevcut LFG gonderi listesi
    @Published var lfgPosts: [LFGPost] = []

    /// Siralama tablosu giris listesi
    @Published var leaderboard: [LeaderboardEntry] = []

    /// Secili siralama turu
    @Published var selectedLeaderboardType: LeaderboardType = .mostMatches

    // MARK: - Etkinlik durumu

    /// Yaklasan etkinlik listesi
    @Published var events: [GamingEvent] = []

    /// Kullanicinin katildigi etkinlikler
    @Published var myEvents: [GamingEvent] = []

    /// Secili etkinlik turu filtresi
    @Published var selectedEventType: EventType?

    /// Etkinlik olusturma formu gorunur mu
    @Published var showCreateEvent = false

    // MARK: - Yukleme ve hata durumu

    /// Veri yukleniyor mu
    @Published var isLoading = false

    /// Gonderi olusturma sureci devam ediyor mu
    @Published var isCreating = false

    /// Katilma/ayrilma sureci icin yukleniyor durumu (gonderi ID'sine gore)
    @Published var joiningPostID: String?

    /// Gosterilecek hata mesaji
    @Published var errorMessage: String?

    /// Gonderi olusturma formu gorunur mu
    @Published var showCreatePost = false

    // MARK: - LFG filtreleri

    /// Secili oyun filtresi
    @Published var selectedGame: Game?

    /// Secili platform filtresi
    @Published var selectedPlatform: GamingPlatform?

    /// Secili zaman dilimi filtresi
    @Published var selectedTimeSlot: TimeSlot?

    // MARK: - Bagimliliklar

    private let socialService: SocialServiceProtocol

    // MARK: - Baslatma

    init(socialService: SocialServiceProtocol = SocialService()) {
        self.socialService = socialService
    }

    // MARK: - LFG Gonderi Islemleri

    /// Filtrelere gore LFG gonderilerini yukler
    func loadLFGPosts() async {
        isLoading = true
        errorMessage = nil

        let filters = LFGFilters(
            game: selectedGame,
            platform: selectedPlatform,
            timeSlot: selectedTimeSlot,
            hasOpenSlots: true
        )

        do {
            lfgPosts = try await socialService.fetchLFGPosts(filters: filters)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    /// Yeni bir LFG gonderisi olusturur
    /// - Parameters:
    ///   - game: Oynanacak oyun
    ///   - platform: Oynanacak platform
    ///   - title: Gonderi basligi
    ///   - description: Gonderi aciklamasi
    ///   - slots: Toplam oyuncu slot sayisi
    ///   - scheduledTime: Planlanan oyun zamani (opsiyonel)
    ///   - rankRequirement: Gereken minimum rank (opsiyonel)
    func createPost(
        game: Game,
        platform: GamingPlatform,
        title: String,
        description: String,
        slots: Int,
        scheduledTime: Date?,
        rankRequirement: String?
    ) async {
        guard let currentUserID = FirebaseManager.shared.currentUserID else {
            errorMessage = String(localized: "lfg.error.signInRequired")
            return
        }

        isCreating = true
        errorMessage = nil

        let post = LFGPost(
            id: UUID().uuidString,
            authorID: currentUserID,
            game: game,
            platform: platform,
            title: title,
            description: description,
            rankRequirement: rankRequirement,
            slotsTotal: slots,
            slotsFilled: 1,
            participants: [currentUserID],
            scheduledTime: scheduledTime,
            isActive: true,
            createdAt: Date()
        )

        do {
            try await socialService.createLFGPost(post)
            showCreatePost = false
            await loadLFGPosts()
        } catch {
            errorMessage = error.localizedDescription
        }

        isCreating = false
    }

    /// Kullaniciyi bir LFG gonderisine ekler
    /// - Parameters:
    ///   - post: Katilmak istenen gonderi
    ///   - userID: Katilacak kullanicinin kimlik degeri
    func joinPost(_ post: LFGPost, userID: String) async {
        joiningPostID = post.id
        errorMessage = nil

        do {
            try await socialService.joinLFGPost(postID: post.id, userID: userID)
            await loadLFGPosts()
        } catch {
            errorMessage = error.localizedDescription
        }

        joiningPostID = nil
    }

    /// Kullaniciyi bir LFG gonderisinden cikarir
    /// - Parameters:
    ///   - post: Ayrilmak istenen gonderi
    ///   - userID: Ayrilacak kullanicinin kimlik degeri
    func leavePost(_ post: LFGPost, userID: String) async {
        joiningPostID = post.id
        errorMessage = nil

        do {
            try await socialService.leaveLFGPost(postID: post.id, userID: userID)
            await loadLFGPosts()
        } catch {
            errorMessage = error.localizedDescription
        }

        joiningPostID = nil
    }

    /// Bir LFG gonderisini siler (yalnizca yazan kullanici)
    /// - Parameter post: Silinecek gonderi
    func deletePost(_ post: LFGPost) async {
        errorMessage = nil

        do {
            try await socialService.deleteLFGPost(postID: post.id)
            lfgPosts.removeAll { $0.id == post.id }
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    // MARK: - Siralama Tablosu Islemleri

    /// Secili turdeki siralama tablosunu yukler
    func loadLeaderboard() async {
        isLoading = true
        errorMessage = nil

        do {
            leaderboard = try await socialService.fetchLeaderboard(type: selectedLeaderboardType)
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }

    // MARK: - Etkinlik Islemleri

    /// Yaklasan etkinlikleri yukler
    func loadEvents() async {
        errorMessage = nil

        do {
            events = try await socialService.fetchUpcomingEvents()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Yeni bir etkinlik olusturur
    /// - Parameters:
    ///   - title: Etkinlik basligi
    ///   - description: Etkinlik aciklamasi
    ///   - eventType: Etkinlik turu
    ///   - game: Ilgili oyun (opsiyonel)
    ///   - platform: Platform (opsiyonel)
    ///   - maxParticipants: Maksimum katilimci sayisi
    ///   - startDate: Baslangic tarihi
    func createEvent(
        title: String,
        description: String,
        eventType: EventType,
        game: Game?,
        platform: GamingPlatform?,
        maxParticipants: Int,
        startDate: Date
    ) async {
        guard let currentUserID = FirebaseManager.shared.currentUserID else {
            errorMessage = String(localized: "events.error.signInRequired")
            return
        }

        isCreating = true
        errorMessage = nil

        let event = GamingEvent(
            id: UUID().uuidString,
            title: title,
            description: description,
            game: game,
            eventType: eventType,
            platform: platform,
            hostID: currentUserID,
            hostName: "Ben",
            participants: [currentUserID],
            maxParticipants: maxParticipants,
            teamSize: nil,
            startDate: startDate,
            endDate: nil,
            isActive: true,
            isRecurring: false,
            recurringSchedule: nil,
            prizeDescription: nil,
            rankRequirement: nil,
            entryFee: nil,
            coverImageURL: nil,
            rules: nil,
            createdAt: Date()
        )

        do {
            try await socialService.createEvent(event)
            showCreateEvent = false
            await loadEvents()
        } catch {
            errorMessage = error.localizedDescription
        }

        isCreating = false
    }

    /// Kullaniciyi bir etkinlige ekler
    /// - Parameters:
    ///   - event: Katilmak istenen etkinlik
    ///   - userID: Katilacak kullanicinin kimlik degeri
    func joinEvent(_ event: GamingEvent, userID: String) async {
        joiningPostID = event.id
        errorMessage = nil

        do {
            try await socialService.joinEvent(eventID: event.id, userID: userID)
            await loadEvents()
        } catch {
            errorMessage = error.localizedDescription
        }

        joiningPostID = nil
    }

    /// Kullaniciyi bir etkinlikten cikarir
    /// - Parameters:
    ///   - event: Ayrilmak istenen etkinlik
    ///   - userID: Ayrilacak kullanicinin kimlik degeri
    func leaveEvent(_ event: GamingEvent, userID: String) async {
        joiningPostID = event.id
        errorMessage = nil

        do {
            try await socialService.leaveEvent(eventID: event.id, userID: userID)
            await loadEvents()
        } catch {
            errorMessage = error.localizedDescription
        }

        joiningPostID = nil
    }

    // MARK: - Genel Islemler

    /// Tum sosyal verileri yeniden yukler (LFG + siralama tablosu + etkinlikler)
    func refreshAll() async {
        isLoading = true
        errorMessage = nil

        async let postsTask: () = loadLFGPostsSilent()
        async let leaderboardTask: () = loadLeaderboardSilent()
        async let eventsTask: () = loadEventsSilent()

        _ = await (postsTask, leaderboardTask, eventsTask)

        isLoading = false
    }

    /// Tum filtreleri sifirlar ve verileri yeniden yukler
    func clearFilters() async {
        selectedGame = nil
        selectedPlatform = nil
        selectedTimeSlot = nil
        await loadLFGPosts()
    }

    /// Aktif filtre sayisini dondurur
    var activeFilterCount: Int {
        var count = 0
        if selectedGame != nil { count += 1 }
        if selectedPlatform != nil { count += 1 }
        if selectedTimeSlot != nil { count += 1 }
        return count
    }

    /// Herhangi bir filtre aktif mi
    var hasActiveFilters: Bool {
        activeFilterCount > 0
    }

    // MARK: - Yardimci metodlar (sessiz yukleme, isLoading yonetimi harici)

    /// LFG gonderilerini yukleme durumunu degistirmeden yukler
    private func loadLFGPostsSilent() async {
        let filters = LFGFilters(
            game: selectedGame,
            platform: selectedPlatform,
            timeSlot: selectedTimeSlot,
            hasOpenSlots: true
        )

        do {
            lfgPosts = try await socialService.fetchLFGPosts(filters: filters)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Siralama tablosunu yukleme durumunu degistirmeden yukler
    private func loadLeaderboardSilent() async {
        do {
            leaderboard = try await socialService.fetchLeaderboard(type: selectedLeaderboardType)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Etkinlikleri yukleme durumunu degistirmeden yukler
    private func loadEventsSilent() async {
        do {
            events = try await socialService.fetchUpcomingEvents()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
