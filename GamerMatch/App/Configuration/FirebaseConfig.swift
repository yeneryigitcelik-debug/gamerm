import Foundation

/// Supabase yapilandirma yardimcilari
/// Hetzner uzerinde self-hosted Supabase icin yapilandirma.
/// Production: kendi domaininiz (orn: api.gamermatch.com)
/// Development: localhost veya Supabase Cloud free tier
enum SupabaseConfig {

    // MARK: - Ortam Ayarlari

    enum Environment {
        case development
        case staging
        case production
    }

    static var currentEnvironment: Environment {
        #if DEBUG
        return .development
        #else
        return .production
        #endif
    }

    // MARK: - Supabase Baglanti Bilgileri
    // ONEMLI: Bu degerleri kendi Supabase projenizin bilgileriyle degistirin.
    // Supabase Dashboard > Settings > API sayfasindan alabilirsiniz.

    static var supabaseURL: String {
        switch currentEnvironment {
        case .development:
            return "https://your-project.supabase.co"
        case .staging:
            return "https://your-staging-project.supabase.co"
        case .production:
            return "https://your-production-project.supabase.co"
        }
    }

    static var supabaseAnonKey: String {
        switch currentEnvironment {
        case .development:
            return "your-anon-key"
        case .staging:
            return "your-staging-anon-key"
        case .production:
            return "your-production-anon-key"
        }
    }

    // MARK: - API Anahtarlari

    static let steamAPIKey = ""
    static let riotAPIKey = ""

    // MARK: - Veritabani Tablo Bilgileri

    // - users: kullanici profilleri ve oyuncu bilgileri
    // - matches: eslesmeler ve uyumluluk puanlari
    // - messages: sohbet mesajlari (match_id ile iliskilendirilir)
    // - swipes: kullanici swipe kayitlari
    // - lfg_posts: LFG gonderileri
    // - events: oyun etkinlikleri
    // - reports: kullanici raporlari

    // MARK: - Storage Bucket Bilgileri

    // - photos: kullanici fotograflari -- Max 6 foto, max 5MB each
    // - avatars: profil resimleri
    // - game-covers: oyun kapak gorselleri
    // Sadece sahip olan kullanici yukleyebilir/silebilir (RLS ile)
}
