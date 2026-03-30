import Foundation
import Supabase

// MARK: - Kimlik dogrulama servisi protokolu
// Tum kimlik dogrulama islemleri icin soyutlama katmani saglar.
// Mock testleri ve dependency injection icin kullanilir.

protocol AuthServiceProtocol {

    /// Oturum acmis olan mevcut kullanicinin ID'si
    var currentUserID: String? { get }

    /// Kullanicinin oturum acip acmadigini kontrol eder
    var isLoggedIn: Bool { get }

    /// E-posta ve sifre ile oturum acar
    /// - Parameters:
    ///   - email: Kullanicinin e-posta adresi
    ///   - password: Kullanicinin sifresi
    /// - Throws: Gecersiz kimlik bilgileri veya ag hatasi durumunda hata firlatir
    func signInWithEmail(email: String, password: String) async throws

    /// E-posta ve sifre ile yeni hesap olusturur
    /// - Parameters:
    ///   - email: Kullanicinin e-posta adresi
    ///   - password: Kullanicinin sifresi
    /// - Returns: Olusturulan kullanicinin UID'si
    /// - Throws: Zaten mevcut e-posta veya zayif sifre durumunda hata firlatir
    func signUpWithEmail(email: String, password: String) async throws -> String

    /// Apple ile oturum acar
    /// - Parameters:
    ///   - idToken: Apple'dan alinan kimlik tokeni
    ///   - nonce: Guvenlik icin kullanilan rastgele dize
    /// - Throws: Gecersiz token veya ag hatasi durumunda hata firlatir
    func signInWithApple(idToken: String, nonce: String) async throws

    /// Mevcut oturumu kapatir
    /// - Throws: Oturum kapatma basarisiz olursa hata firlatir
    func signOut() async throws

    /// Sifre sifirlama e-postasi gonderir
    /// - Parameter email: Sifre sifirlama baglantisinin gonderilecegi e-posta
    /// - Throws: Gecersiz e-posta veya ag hatasi durumunda hata firlatir
    func resetPassword(email: String) async throws

    /// Kullanici hesabini kalici olarak siler
    /// - Throws: Yeniden kimlik dogrulama gerekirse veya ag hatasi durumunda hata firlatir
    func deleteAccount() async throws
}

// MARK: - Kimlik dogrulama hatalarini yoneten enum

enum AuthError: LocalizedError {
    case invalidCredentials
    case emailAlreadyInUse
    case weakPassword
    case userNotFound
    case networkError
    case requiresRecentLogin
    case invalidEmail
    case tooManyRequests
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .invalidCredentials:
            return "E-posta veya sifre hatali. Lutfen tekrar deneyin."
        case .emailAlreadyInUse:
            return "Bu e-posta adresi zaten kullanimda."
        case .weakPassword:
            return "Sifre en az 6 karakter olmalidir."
        case .userNotFound:
            return "Bu e-posta adresine ait bir hesap bulunamadi."
        case .networkError:
            return "Baglanti hatasi. Internet baglantinizi kontrol edin."
        case .requiresRecentLogin:
            return "Bu islem icin tekrar giris yapmaniz gerekiyor."
        case .invalidEmail:
            return "Gecersiz e-posta adresi."
        case .tooManyRequests:
            return "Cok fazla deneme yapildi. Lutfen biraz bekleyin."
        case .unknown(let message):
            return message
        }
    }
}

// MARK: - Supabase tabanli kimlik dogrulama servisi

@MainActor
class AuthService: AuthServiceProtocol {

    // MARK: - Ozellikler

    private var client: SupabaseClient { SupabaseManager.shared.client }

    var currentUserID: String? {
        SupabaseManager.shared.currentUserID
    }

    var isLoggedIn: Bool {
        SupabaseManager.shared.isLoggedIn
    }

    // MARK: - E-posta ile giris

    func signInWithEmail(email: String, password: String) async throws {
        do {
            try await client.auth.signIn(email: email, password: password)
        } catch {
            throw mapSupabaseError(error)
        }
    }

    // MARK: - E-posta ile kayit

    func signUpWithEmail(email: String, password: String) async throws -> String {
        do {
            let response = try await client.auth.signUp(email: email, password: password)
            let userID = response.user.id.uuidString
            guard !userID.isEmpty else {
                throw AuthError.unknown("Kullanici olusturulamadi.")
            }
            return userID
        } catch let error as AuthError {
            throw error
        } catch {
            throw mapSupabaseError(error)
        }
    }

    // MARK: - Apple ile giris

    func signInWithApple(idToken: String, nonce: String) async throws {
        do {
            try await client.auth.signInWithIdToken(
                credentials: .init(
                    provider: .apple,
                    idToken: idToken,
                    nonce: nonce
                )
            )
        } catch {
            throw mapSupabaseError(error)
        }
    }

    // MARK: - Oturumu kapat

    func signOut() async throws {
        do {
            try await client.auth.signOut()
        } catch {
            throw mapSupabaseError(error)
        }
    }

    // MARK: - Sifre sifirlama

    func resetPassword(email: String) async throws {
        do {
            try await client.auth.resetPasswordForEmail(email)
        } catch {
            throw mapSupabaseError(error)
        }
    }

    // MARK: - Hesap silme

    func deleteAccount() async throws {
        guard let userID = currentUserID else {
            throw AuthError.userNotFound
        }
        do {
            // Kullanici veritabani kaydini sil (cascade tetiklenir)
            try await client.database
                .from(SupabaseManager.Table.users)
                .delete()
                .eq("id", value: userID)
                .execute()

            // Oturumu kapat
            try await client.auth.signOut()
        } catch {
            throw mapSupabaseError(error)
        }
    }

    // MARK: - Supabase hata eslemesi

    /// Supabase hatasini uygulama icindeki AuthError'a donusturur
    private func mapSupabaseError(_ error: Error) -> AuthError {
        let message = error.localizedDescription.lowercased()

        if message.contains("invalid login credentials") || message.contains("invalid_credentials") {
            return .invalidCredentials
        } else if message.contains("already registered") || message.contains("already been registered") {
            return .emailAlreadyInUse
        } else if message.contains("password") && (message.contains("weak") || message.contains("short") || message.contains("at least")) {
            return .weakPassword
        } else if message.contains("user not found") || message.contains("no user") {
            return .userNotFound
        } else if message.contains("network") || message.contains("connection") || message.contains("timeout") {
            return .networkError
        } else if message.contains("invalid email") || message.contains("invalid_email") {
            return .invalidEmail
        } else if message.contains("rate limit") || message.contains("too many requests") || message.contains("429") {
            return .tooManyRequests
        } else {
            return .unknown(error.localizedDescription)
        }
    }
}
