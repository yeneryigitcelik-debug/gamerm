import SwiftUI
import Supabase

// MARK: - Kimlik dogrulama ViewModel
// Tum auth islemlerini yonetir, kullanici oturumunu takip eder ve profil verilerini ceker.
// @MainActor ile isaretlenerek tum UI guncellemelerinin ana thread'de gerceklesmesi saglanir.

@MainActor
class AuthViewModel: ObservableObject {

    // MARK: - Kimlik dogrulama durumu

    enum AuthState: Equatable {
        case unauthenticated
        case authenticated
        case onboarding
    }

    // MARK: - Yayinlanan ozellikler

    /// Mevcut oturumdaki kullanici ID'si
    @Published var userSessionID: String?

    /// Uygulama icindeki kullanici modeli
    @Published var currentUser: User?

    /// Yukleme durumu gostergesi
    @Published var isLoading = false

    /// Hata mesaji
    @Published var errorMessage: String?

    /// Hata gosterme durumu
    @Published var showError = false

    /// Onboarding tamamlanma durumu
    @Published var isOnboardingComplete = false

    /// Mevcut kimlik dogrulama durumu
    @Published var authState: AuthState = .unauthenticated

    // MARK: - Ozel ozellikler

    private let authService: AuthServiceProtocol
    private let client = SupabaseManager.shared.client

    /// Auth durumu degisikliklerini dinleyen Task
    private var authStateTask: Task<Void, Never>?

    // MARK: - Baslatma

    init(authService: AuthServiceProtocol? = nil) {
        let resolvedService = authService ?? AuthService()
        self.authService = resolvedService
        self.userSessionID = SupabaseManager.shared.currentUserID
        setupAuthStateListener()
        checkAuthState()
    }

    deinit {
        authStateTask?.cancel()
    }

    // MARK: - Auth durumu dinleyicisi

    /// Supabase auth durumu degisikliklerini dinler
    private func setupAuthStateListener() {
        authStateTask = Task { [weak self] in
            guard let self else { return }
            for await (event, session) in self.client.auth.authStateChanges {
                guard !Task.isCancelled else { break }
                await MainActor.run {
                    if let session {
                        self.userSessionID = session.user.id.uuidString
                    } else {
                        self.userSessionID = nil
                    }

                    switch event {
                    case .signedIn:
                        Task {
                            await self.fetchUser()
                        }
                    case .signedOut:
                        self.currentUser = nil
                        self.authState = .unauthenticated
                    default:
                        break
                    }
                }
            }
        }
    }

    // MARK: - Giris yap

    /// E-posta ve sifre ile oturum acar
    /// - Parameters:
    ///   - email: Kullanicinin e-posta adresi
    ///   - password: Kullanicinin sifresi
    func signIn(email: String, password: String) async {
        guard !email.isEmpty, !password.isEmpty else {
            showErrorMessage(String(localized: "auth.error.emptyFields"))
            return
        }

        isLoading = true
        do {
            try await authService.signInWithEmail(email: email, password: password)
            self.userSessionID = authService.currentUserID
            await fetchUser()
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        isLoading = false
    }

    // MARK: - Kayit ol

    /// E-posta ve sifre ile yeni hesap olusturur
    /// - Parameters:
    ///   - email: Kullanicinin e-posta adresi
    ///   - password: Kullanicinin sifresi
    ///   - displayName: Kullanicinin gorunen adi
    ///   - gamerTag: Kullanicinin oyuncu etiketi
    ///   - age: Kullanicinin yasi
    ///   - gender: Kullanicinin cinsiyeti
    func signUp(
        email: String,
        password: String,
        displayName: String,
        gamerTag: String,
        age: Int,
        gender: Gender
    ) async {
        guard !email.isEmpty, !password.isEmpty, !displayName.isEmpty else {
            showErrorMessage(String(localized: "auth.error.emptyFields"))
            return
        }

        guard age >= AppConstants.App.minAge else {
            showErrorMessage(String(format: String(localized: "auth.error.minAge"), AppConstants.App.minAge))
            return
        }

        isLoading = true
        do {
            let uid = try await authService.signUpWithEmail(email: email, password: password)
            self.userSessionID = authService.currentUserID

            // Supabase users tablosunda kullanici profili olustur
            let newUser = createNewUser(
                uid: uid,
                displayName: displayName,
                gamerTag: gamerTag,
                age: age,
                gender: gender
            )
            try await saveUserToSupabase(newUser)

            self.currentUser = newUser
            self.authState = .onboarding
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        isLoading = false
    }

    // MARK: - Apple ile giris

    /// Apple ile oturum acar
    /// - Parameters:
    ///   - idToken: Apple'dan alinan kimlik tokeni
    ///   - nonce: Guvenlik icin kullanilan rastgele dize
    func signInWithApple(idToken: String, nonce: String) async {
        isLoading = true
        do {
            try await authService.signInWithApple(idToken: idToken, nonce: nonce)
            self.userSessionID = authService.currentUserID
            await fetchUser()
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        isLoading = false
    }

    // MARK: - Oturumu kapat

    /// Mevcut oturumu kapatir ve unauthenticated durumuna gecer
    func signOut() async {
        do {
            try await authService.signOut()
            self.userSessionID = nil
            self.currentUser = nil
            self.authState = .unauthenticated
            self.isOnboardingComplete = false
        } catch {
            showErrorMessage(error.localizedDescription)
        }
    }

    // MARK: - Sifre sifirlama

    /// Sifre sifirlama e-postasi gonderir
    /// - Parameter email: Sifre sifirlama baglantisinin gonderilecegi e-posta
    func resetPassword(email: String) async {
        guard !email.isEmpty else {
            showErrorMessage(String(localized: "auth.error.emailRequired"))
            return
        }

        isLoading = true
        do {
            try await authService.resetPassword(email: email)
            showErrorMessage(String(localized: "auth.resetPassword.sentMessage"))
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        isLoading = false
    }

    // MARK: - Hesap silme

    /// Kullanici hesabini kalici olarak siler
    func deleteAccount() async {
        isLoading = true
        do {
            guard let uid = userSessionID else { return }

            // Supabase users tablosundan kullanici kaydini sil
            try await client.database
                .from(SupabaseManager.Table.users)
                .delete()
                .eq("id", value: uid)
                .execute()

            // Supabase Auth'dan oturumu kapat
            try await authService.signOut()

            self.userSessionID = nil
            self.currentUser = nil
            self.authState = .unauthenticated
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        isLoading = false
    }

    // MARK: - Onboarding tamamlama

    /// Oyuncu profili bilgileriyle onboarding'i tamamlar
    /// - Parameter gamerProfile: Kurulum sirasinda olusturulan oyuncu profili
    func completeOnboarding(with gamerProfile: GamerProfile) async {
        guard var user = currentUser else { return }

        isLoading = true
        user.gamerProfile = gamerProfile
        user.isVerified = false

        do {
            try await saveUserToSupabase(user)
            self.currentUser = user
            self.isOnboardingComplete = true
            self.authState = .authenticated
        } catch {
            showErrorMessage(error.localizedDescription)
        }
        isLoading = false
    }

    // MARK: - Auth durumu kontrolu

    /// Mevcut kimlik dogrulama durumunu kontrol eder ve uygun sekilde yonlendirir
    private func checkAuthState() {
        guard userSessionID != nil else {
            authState = .unauthenticated
            return
        }

        Task {
            await fetchUser()
        }
    }

    // MARK: - Kullanici verisi cekme

    /// Supabase users tablosundan kullanici kaydini ceker
    private func fetchUser() async {
        guard let uid = userSessionID else {
            authState = .unauthenticated
            return
        }

        do {
            let user: User = try await client.database
                .from(SupabaseManager.Table.users)
                .select()
                .eq("id", value: uid)
                .single()
                .execute()
                .value

            self.currentUser = user

            // Oyuncu profili doldurulmus mu kontrol et
            if user.gamerProfile.favoriteGames.isEmpty {
                self.authState = .onboarding
            } else {
                self.isOnboardingComplete = true
                self.authState = .authenticated
            }
        } catch {
            // Kayit yok -- muhtemelen Apple ile ilk giris veya henuz profil olusturulmamis
            print("[AuthViewModel] Kullanici cekme hatasi: \(error.localizedDescription)")
            self.authState = .onboarding
        }
    }

    // MARK: - Yardimci metodlar

    /// Yeni kullanici modeli olusturur
    private func createNewUser(
        uid: String,
        displayName: String,
        gamerTag: String,
        age: Int,
        gender: Gender
    ) -> User {
        User(
            id: uid,
            authID: nil,
            displayName: displayName,
            gamerTag: gamerTag,
            age: age,
            gender: gender,
            bio: "",
            photos: [],
            avatarURL: nil,
            latitude: nil,
            longitude: nil,
            gamerProfile: GamerProfile(
                favoriteGames: [],
                platforms: [],
                gamingStyle: .casual,
                skillLevel: .average,
                playSchedule: PlaySchedule(
                    preferredDays: [],
                    preferredTimeSlot: .evening,
                    timezone: TimeZone.current.identifier
                ),
                steamID: nil,
                riotID: nil,
                xboxGamertag: nil,
                psnID: nil,
                nintendoFC: nil,
                discordTag: nil,
                twitchUsername: nil,
                favoriteGenres: [],
                weeklyPlayHours: HoursRange(min: 0, max: 10),
                lookingFor: [],
                personalityTraits: []
            ),
            preferences: MatchPreferences.default,
            isPremium: false,
            xpPoints: 0,
            level: 1,
            lastActive: Date(),
            createdAt: Date(),
            isVerified: false,
            reportCount: 0,
            blockedUsers: []
        )
    }

    /// Kullanici kaydini Supabase users tablosuna yazar (upsert)
    private func saveUserToSupabase(_ user: User) async throws {
        try await client.database
            .from(SupabaseManager.Table.users)
            .upsert(user)
            .execute()
    }

    /// Hata mesajini ayarlar ve gosterir
    private func showErrorMessage(_ message: String) {
        self.errorMessage = message
        self.showError = true
    }
}
