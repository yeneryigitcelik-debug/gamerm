import Foundation
import SwiftUI

// MARK: - Profil goruntuleme modeli
// Profil ekranlarinin tum durumunu ve is mantigini yonetir.
// Profil yukleme, duzenleme, fotograf islemleri, XP sistemi, engelleme ve raporlama islemlerini kapsar.

@MainActor
class ProfileViewModel: ObservableObject {

    // MARK: - Yayinlanan durumlar

    /// Mevcut kullanici verisi
    @Published var user: User?

    /// Yukleme durumu
    @Published var isLoading = false

    /// Hata mesaji
    @Published var errorMessage: String?

    /// Hata gosterme durumu
    @Published var showError = false

    /// Fotograf yukleme ilerleme yuzdesi (0.0 - 1.0)
    @Published var uploadProgress: Double = 0

    /// Seviye atlama animasyonu gosterme durumu
    @Published var showLevelUp = false

    /// Yeni seviye degeri (seviye atlama animasyonu icin)
    @Published var newLevel: Int = 0

    /// Kaydetme islemi durumu
    @Published var isSaving = false

    /// Basarili kayit mesaji
    @Published var showSuccess = false

    // MARK: - Bagimliliklar

    private let profileService: ProfileServiceProtocol
    private let authService: AuthService

    // MARK: - Baslatma

    init(
        profileService: ProfileServiceProtocol? = nil,
        authService: AuthService? = nil
    ) {
        let resolvedProfile = profileService ?? ProfileService()
        let resolvedAuth = authService ?? AuthService()
        self.profileService = resolvedProfile
        self.authService = resolvedAuth
    }

    // MARK: - Mevcut kullanici ID'si

    private var currentUserID: String? {
        FirebaseManager.shared.currentUserID
    }

    // MARK: - Profil yukleme

    /// Mevcut kullanicinin profilini yukler
    func loadProfile() async {
        guard let userID = currentUserID else {
            errorMessage = String(localized: "profile.error.notSignedIn")
            showError = true
            return
        }

        isLoading = true

        do {
            user = try await profileService.fetchUser(userID: userID)
        } catch {
            errorMessage = error.localizedDescription
            showError = true
        }

        isLoading = false
    }

    // MARK: - Profil guncelleme

    /// Temel profil bilgilerini gunceller
    /// - Parameters:
    ///   - displayName: Gorunen ad
    ///   - bio: Biyografi metni
    ///   - gamerTag: Oyuncu etiketi
    func updateProfile(displayName: String, bio: String, gamerTag: String) async {
        guard var updatedUser = user else { return }

        isSaving = true

        updatedUser.displayName = displayName.trimmed
        updatedUser.bio = bio.trimmed
        updatedUser.gamerTag = gamerTag.trimmed

        do {
            try await profileService.updateUser(updatedUser)
            user = updatedUser
            showSuccess = true
            HapticManager.success()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            HapticManager.error()
        }

        isSaving = false
    }

    // MARK: - Oyuncu profili guncelleme

    /// Oyuncu profili bilgilerini gunceller (oyunlar, platformlar, tarz vb.)
    func updateGamerProfile(_ profile: GamerProfile) async {
        guard let userID = currentUserID else { return }

        isSaving = true

        do {
            try await profileService.updateGamerProfile(userID: userID, profile: profile)
            user?.gamerProfile = profile
            showSuccess = true
            HapticManager.success()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            HapticManager.error()
        }

        isSaving = false
    }

    // MARK: - Fotograf yukleme

    /// Yeni fotograf yukler
    /// - Parameter imageData: JPEG formatinda gorsel verisi
    func uploadPhoto(imageData: Data) async {
        guard let userID = currentUserID else { return }

        uploadProgress = 0
        isSaving = true

        // Yukleme ilerleme simülasyonu (gercek Firebase SDK progress icin listener eklenebilir)
        let progressTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self else {
                    timer.invalidate()
                    return
                }
                if self.uploadProgress < 0.9 {
                    self.uploadProgress += 0.1
                }
            }
        }

        do {
            let photoURL = try await profileService.uploadPhoto(
                userID: userID,
                imageData: imageData
            )
            progressTimer.invalidate()
            uploadProgress = 1.0
            user?.photos.append(photoURL)

            // Ilk fotograf ekleme XP'si
            if user?.photos.count == 1 {
                await addXP(points: AppConstants.XP.photoAdd, reason: "Ilk fotograf eklendi")
            }

            HapticManager.success()
        } catch {
            progressTimer.invalidate()
            uploadProgress = 0
            errorMessage = error.localizedDescription
            showError = true
            HapticManager.error()
        }

        isSaving = false
    }

    // MARK: - Fotograf silme

    /// Belirtilen URL'deki fotografi siler
    func deletePhoto(url: String) async {
        guard let userID = currentUserID else { return }

        do {
            try await profileService.deletePhoto(userID: userID, photoURL: url)
            user?.photos.removeAll { $0 == url }
            HapticManager.light()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            HapticManager.error()
        }
    }

    // MARK: - Fotograf siralamasi

    /// Fotograflarin sirasini degistirir (surekle-birak icin)
    func reorderPhotos(from source: IndexSet, to destination: Int) {
        user?.photos.move(fromOffsets: source, toOffset: destination)

        // Yeni sirayi Firebase'e kaydet
        guard let updatedUser = user else { return }
        Task {
            try? await profileService.updateUser(updatedUser)
        }

        HapticManager.selection()
    }

    // MARK: - Tercih guncelleme

    /// Eslesme tercihlerini gunceller
    func updatePreferences(_ preferences: MatchPreferences) async {
        guard let userID = currentUserID else { return }

        isSaving = true

        do {
            try await profileService.updatePreferences(userID: userID, preferences: preferences)
            user?.preferences = preferences
            showSuccess = true
            HapticManager.success()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            HapticManager.error()
        }

        isSaving = false
    }

    // MARK: - XP ekleme

    /// XP puani ekler ve seviye atlama kontrolu yapar
    /// - Parameters:
    ///   - points: Eklenecek XP miktari
    ///   - reason: XP kazanim sebebi (loglama icin)
    func addXP(points: Int, reason: String) async {
        guard let userID = currentUserID else { return }

        let previousLevel = user?.level ?? 1

        do {
            let result = try await profileService.addXP(userID: userID, points: points)
            user?.xpPoints = result.newXP
            user?.level = result.newLevel

            // Seviye atladiysa animasyon goster
            if result.newLevel > previousLevel {
                newLevel = result.newLevel
                showLevelUp = true
                HapticManager.heavy()
            }
        } catch {
            // XP hatasi kullaniciya gosterilmez, sessizce basarisiz olur
            print("XP ekleme hatasi: \(error.localizedDescription)")
        }
    }

    // MARK: - Kullanici engelleme

    /// Belirtilen kullaniciyi engeller
    func blockUser(userID: String) async {
        guard let currentID = currentUserID else { return }

        do {
            try await profileService.blockUser(
                currentUserID: currentID,
                blockedUserID: userID
            )
            user?.blockedUsers.append(userID)
            HapticManager.medium()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            HapticManager.error()
        }
    }

    // MARK: - Kullanici raporlama

    /// Belirtilen kullaniciyi raporlar
    func reportUser(userID: String, reason: String) async {
        guard let currentID = currentUserID else { return }

        do {
            try await profileService.reportUser(
                reporterID: currentID,
                reportedID: userID,
                reason: reason
            )
            HapticManager.success()
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            HapticManager.error()
        }
    }

    // MARK: - Oturum kapatma

    /// Mevcut oturumu kapatir
    func signOut() {
        Task {
            do {
                try await authService.signOut()
                user = nil
            } catch {
                errorMessage = error.localizedDescription
                showError = true
            }
        }
    }

    // MARK: - Hesap silme

    /// Kullanici hesabini kalici olarak siler
    func deleteAccount() async {
        guard let userID = currentUserID else { return }

        isLoading = true

        do {
            // Once veritabani kayitlarini sil
            try await profileService.deleteAccount(userID: userID)
            // Sonra auth hesabini sil
            try await authService.deleteAccount()
            user = nil
        } catch {
            errorMessage = error.localizedDescription
            showError = true
            HapticManager.error()
        }

        isLoading = false
    }

    // MARK: - Hesaplanan degerler

    /// Mevcut seviyedeki XP ilerleme yuzdesi (0.0 - 1.0)
    var levelProgress: Double {
        guard let user else { return 0 }

        let currentXP = user.xpPoints

        // Mevcut seviye basamagini bul
        let currentTier = AppConstants.Level.titles.last { $0.level <= user.level }
        let currentTierXP = currentTier?.xp ?? 0

        // Sonraki seviye basamagini bul
        let nextTier = AppConstants.Level.titles.first { $0.level > user.level }

        guard let nextTierXP = nextTier?.xp else {
            // Maksimum seviyeye ulasildi
            return 1.0
        }

        let xpInCurrentTier = currentXP - currentTierXP
        let xpNeededForNext = nextTierXP - currentTierXP

        guard xpNeededForNext > 0 else { return 1.0 }

        return min(Double(xpInCurrentTier) / Double(xpNeededForNext), 1.0)
    }

    /// Mevcut seviyeye karsilik gelen unvan
    var levelTitle: String {
        guard let user else { return "Noob" }
        return AppConstants.Level.title(for: user.level)
    }
}
