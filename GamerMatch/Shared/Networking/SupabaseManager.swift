import Foundation
import Supabase

// MARK: - Supabase Yoneticisi
// Supabase istemcisine merkezi erisim saglayan tekil sinif.
// Hetzner uzerinde self-hosted Supabase icin yapilandirilmistir.

@MainActor
class SupabaseManager: ObservableObject {

    static let shared = SupabaseManager()

    let client: SupabaseClient

    // Oturum acildiginda guncellenen kullanici ID'si
    @Published var currentUserID: String?

    var isLoggedIn: Bool {
        currentUserID != nil
    }

    private init() {
        let supabaseURL = URL(string: SupabaseConfig.supabaseURL)!
        let supabaseKey = SupabaseConfig.supabaseAnonKey

        client = SupabaseClient(
            supabaseURL: supabaseURL,
            supabaseKey: supabaseKey
        )

        // Baslangicta mevcut oturumu kontrol et
        Task { await refreshSession() }
    }

    // Oturumu yenile ve currentUserID'yi guncelle
    func refreshSession() async {
        do {
            let session = try await client.auth.session
            currentUserID = session.user.id.uuidString
        } catch {
            currentUserID = nil
        }
    }

    // MARK: - Tablo isimleri

    enum Table {
        static let users = "users"
        static let matches = "matches"
        static let messages = "messages"
        static let swipes = "swipes"
        static let lfgPosts = "lfg_posts"
        static let events = "events"
        static let eventReminders = "event_reminders"
        static let reports = "reports"
        static let gameCatalog = "game_catalog"
        static let notifications = "notifications"
    }

    // MARK: - Storage Bucket isimleri

    enum Bucket {
        static let avatars = "avatars"
        static let photos = "photos"
        static let gameCovers = "game-covers"
    }
}
