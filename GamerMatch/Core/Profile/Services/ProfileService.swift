import Foundation
import Supabase

// MARK: - Profil servisi protokolu
// Kullanici profili islemleri icin soyutlama katmani saglar.
// Profil okuma/yazma, fotograf yukleme, XP sistemi, engelleme ve raporlama islemlerini kapsar.

protocol ProfileServiceProtocol {

    /// Belirli bir kullaniciyi ID'sine gore getirir
    func fetchUser(userID: String) async throws -> User?

    /// Kullanici bilgilerini gunceller
    func updateUser(_ user: User) async throws

    /// Oyuncu profilini gunceller (oyunlar, platformlar, tarz vb.)
    func updateGamerProfile(userID: String, profile: GamerProfile) async throws

    /// Fotograf yukler ve indirme URL'sini dondurur
    func uploadPhoto(userID: String, imageData: Data) async throws -> String

    /// Fotografi Storage'dan ve kullanici profilinden siler
    func deletePhoto(userID: String, photoURL: String) async throws

    /// Eslesme tercihlerini gunceller
    func updatePreferences(userID: String, preferences: MatchPreferences) async throws

    /// XP ekler ve seviye atlamasi kontrolu yapar
    func addXP(userID: String, points: Int) async throws -> (newXP: Int, newLevel: Int)

    /// Bir kullaniciyi engeller
    func blockUser(currentUserID: String, blockedUserID: String) async throws

    /// Bir kullaniciyi raporlar
    func reportUser(reporterID: String, reportedID: String, reason: String) async throws

    /// Kullanici hesabini ve tum verilerini siler
    func deleteAccount(userID: String) async throws
}

// MARK: - Profil servisi hata tipleri

enum ProfileError: LocalizedError {
    case userNotFound
    case photoLimitReached
    case photoUploadFailed
    case photoDeleteFailed
    case invalidData
    case updateFailed
    case unauthorized
    case unknown(String)

    var errorDescription: String? {
        switch self {
        case .userNotFound:
            return "Kullanici bulunamadi."
        case .photoLimitReached:
            return "Maksimum fotograf sayisina ulasildi."
        case .photoUploadFailed:
            return "Fotograf yuklenemedi. Lutfen tekrar deneyin."
        case .photoDeleteFailed:
            return "Fotograf silinemedi."
        case .invalidData:
            return "Gecersiz veri formati."
        case .updateFailed:
            return "Profil guncellenemedi. Lutfen tekrar deneyin."
        case .unauthorized:
            return "Bu islemi gerceklestirme yetkiniz yok."
        case .unknown(let message):
            return message
        }
    }
}

// MARK: - Guncelleme icin yardimci Codable yapilar

private struct GamerProfileUpdate: Codable {
    let gamerProfile: GamerProfile
    enum CodingKeys: String, CodingKey {
        case gamerProfile = "gamer_profile"
    }
}

private struct PreferencesUpdate: Codable {
    let preferences: MatchPreferences
}

private struct PhotosUpdate: Codable {
    let photos: [String]
}

private struct XPUpdate: Codable {
    let xpPoints: Int
    let level: Int
    enum CodingKeys: String, CodingKey {
        case xpPoints = "xp_points"
        case level
    }
}

private struct BlockedUsersUpdate: Codable {
    let blockedUsers: [String]
    enum CodingKeys: String, CodingKey {
        case blockedUsers = "blocked_users"
    }
}

private struct ReportRow: Codable {
    let reporterID: String
    let reportedID: String
    let reason: String
    let status: String
    let createdAt: String

    enum CodingKeys: String, CodingKey {
        case reporterID = "reporter_id"
        case reportedID = "reported_id"
        case reason
        case status
        case createdAt = "created_at"
    }
}

private struct ReportCountUpdate: Codable {
    let reportCount: Int
    enum CodingKeys: String, CodingKey {
        case reportCount = "report_count"
    }
}

// MARK: - Supabase tabanli profil servisi

class ProfileService: ProfileServiceProtocol {

    // MARK: - Supabase referanslari

    private let client = SupabaseManager.shared.client

    // MARK: - Kullanici getirme

    func fetchUser(userID: String) async throws -> User? {
        do {
            let user: User = try await client.database
                .from(SupabaseManager.Table.users)
                .select()
                .eq("id", value: userID)
                .single()
                .execute()
                .value

            return user
        } catch {
            // Kayit bulunamazsa nil dondur
            return nil
        }
    }

    // MARK: - Kullanici guncelleme

    func updateUser(_ user: User) async throws {
        do {
            try await client.database
                .from(SupabaseManager.Table.users)
                .update(user)
                .eq("id", value: user.id)
                .execute()
        } catch {
            throw ProfileError.updateFailed
        }
    }

    // MARK: - Oyuncu profili guncelleme

    func updateGamerProfile(userID: String, profile: GamerProfile) async throws {
        do {
            let update = GamerProfileUpdate(gamerProfile: profile)
            try await client.database
                .from(SupabaseManager.Table.users)
                .update(update)
                .eq("id", value: userID)
                .execute()
        } catch {
            throw ProfileError.updateFailed
        }
    }

    // MARK: - Fotograf yukleme

    func uploadPhoto(userID: String, imageData: Data) async throws -> String {
        // Mevcut fotograf sayisini kontrol et
        let user = try await fetchUser(userID: userID)
        let currentPhotoCount = user?.photos.count ?? 0
        let maxPhotos = (user?.isPremium ?? false)
            ? AppConstants.Profile.maxPhotos
            : AppConstants.Profile.freeMaxPhotos

        guard currentPhotoCount < maxPhotos else {
            throw ProfileError.photoLimitReached
        }

        // Benzersiz dosya adi olustur
        let fileName = "\(UUID().uuidString).jpg"
        let storagePath = "\(userID)/\(fileName)"

        do {
            // Supabase Storage'a yukle
            try await client.storage
                .from(SupabaseManager.Bucket.photos)
                .upload(
                    storagePath,
                    data: imageData,
                    options: FileOptions(contentType: "image/jpeg")
                )

            // Public URL al
            let publicURL = try client.storage
                .from(SupabaseManager.Bucket.photos)
                .getPublicURL(path: storagePath)

            let urlString = publicURL.absoluteString

            // Kullanici kaydina URL ekle
            var updatedPhotos = user?.photos ?? []
            updatedPhotos.append(urlString)

            try await client.database
                .from(SupabaseManager.Table.users)
                .update(PhotosUpdate(photos: updatedPhotos))
                .eq("id", value: userID)
                .execute()

            return urlString
        } catch {
            throw ProfileError.photoUploadFailed
        }
    }

    // MARK: - Fotograf silme

    func deletePhoto(userID: String, photoURL: String) async throws {
        do {
            // Storage'dan sil -- URL'den dosya yolunu cikar
            if let pathComponent = extractStoragePath(from: photoURL, bucket: SupabaseManager.Bucket.photos) {
                try await client.storage
                    .from(SupabaseManager.Bucket.photos)
                    .remove(paths: [pathComponent])
            }

            // Kullanici kaydından URL'yi kaldir
            let user = try await fetchUser(userID: userID)
            var updatedPhotos = user?.photos ?? []
            updatedPhotos.removeAll { $0 == photoURL }

            try await client.database
                .from(SupabaseManager.Table.users)
                .update(PhotosUpdate(photos: updatedPhotos))
                .eq("id", value: userID)
                .execute()
        } catch {
            throw ProfileError.photoDeleteFailed
        }
    }

    // MARK: - Eslesme tercihleri guncelleme

    func updatePreferences(userID: String, preferences: MatchPreferences) async throws {
        do {
            let update = PreferencesUpdate(preferences: preferences)
            try await client.database
                .from(SupabaseManager.Table.users)
                .update(update)
                .eq("id", value: userID)
                .execute()
        } catch {
            throw ProfileError.updateFailed
        }
    }

    // MARK: - XP ekleme ve seviye kontrolu

    func addXP(userID: String, points: Int) async throws -> (newXP: Int, newLevel: Int) {
        // Kullanici verisini oku
        guard let user = try await fetchUser(userID: userID) else {
            throw ProfileError.userNotFound
        }

        let currentXP = user.xpPoints
        let currentLevel = user.level
        let newXP = currentXP + points

        // Seviye hesaplama: Level titles tablosunu ters sirayla tara
        var newLevel = currentLevel
        for tier in AppConstants.Level.titles.reversed() {
            if newXP >= tier.xp {
                newLevel = max(newLevel, tier.level)
                break
            }
        }

        // Guncelle
        let update = XPUpdate(xpPoints: newXP, level: newLevel)
        try await client.database
            .from(SupabaseManager.Table.users)
            .update(update)
            .eq("id", value: userID)
            .execute()

        return (newXP: newXP, newLevel: newLevel)
    }

    // MARK: - Kullanici engelleme

    func blockUser(currentUserID: String, blockedUserID: String) async throws {
        do {
            // Mevcut engellenen listeyi al ve yeni ID ekle
            guard let user = try await fetchUser(userID: currentUserID) else {
                throw ProfileError.userNotFound
            }

            var blockedUsers = user.blockedUsers
            guard !blockedUsers.contains(blockedUserID) else { return }
            blockedUsers.append(blockedUserID)

            let update = BlockedUsersUpdate(blockedUsers: blockedUsers)
            try await client.database
                .from(SupabaseManager.Table.users)
                .update(update)
                .eq("id", value: currentUserID)
                .execute()
        } catch let error as ProfileError {
            throw error
        } catch {
            throw ProfileError.updateFailed
        }
    }

    // MARK: - Kullanici raporlama

    func reportUser(reporterID: String, reportedID: String, reason: String) async throws {
        do {
            // Rapor kaydini olustur
            let report = ReportRow(
                reporterID: reporterID,
                reportedID: reportedID,
                reason: reason,
                status: "pending",
                createdAt: ISO8601DateFormatter().string(from: Date())
            )

            try await client.database
                .from(SupabaseManager.Table.reports)
                .insert(report)
                .execute()

            // Raporlanan kullanicinin rapor sayisini artir
            if let reportedUser = try await fetchUser(userID: reportedID) {
                let newCount = reportedUser.reportCount + 1
                try await client.database
                    .from(SupabaseManager.Table.users)
                    .update(ReportCountUpdate(reportCount: newCount))
                    .eq("id", value: reportedID)
                    .execute()
            }
        } catch {
            throw ProfileError.updateFailed
        }
    }

    // MARK: - Hesap silme

    func deleteAccount(userID: String) async throws {
        do {
            // Kullanicinin tum fotograflarini Storage'dan sil
            let user = try await fetchUser(userID: userID)
            if let photos = user?.photos {
                for photoURL in photos {
                    if let path = extractStoragePath(from: photoURL, bucket: SupabaseManager.Bucket.photos) {
                        try? await client.storage
                            .from(SupabaseManager.Bucket.photos)
                            .remove(paths: [path])
                    }
                }
            }

            // Kullanici kaydini sil (cascade tetiklenir)
            try await client.database
                .from(SupabaseManager.Table.users)
                .delete()
                .eq("id", value: userID)
                .execute()
        } catch {
            throw ProfileError.unknown(error.localizedDescription)
        }
    }

    // MARK: - Yardimci metodlar

    /// Public URL'den Storage dosya yolunu cikarir
    private func extractStoragePath(from urlString: String, bucket: String) -> String? {
        guard let url = URL(string: urlString) else { return nil }
        let pathComponents = url.pathComponents

        // "/storage/v1/object/public/{bucket}/{path...}" formatindan yolu cikar
        guard let bucketIndex = pathComponents.firstIndex(of: bucket) else { return nil }
        let pathStart = pathComponents.index(after: bucketIndex)
        guard pathStart < pathComponents.endIndex else { return nil }

        return pathComponents[pathStart...].joined(separator: "/")
    }
}
