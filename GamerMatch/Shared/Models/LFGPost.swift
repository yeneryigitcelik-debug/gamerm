import Foundation

// MARK: - Grup Arama Gonderisi (LFG - Looking For Group)
// Kullanicilarin belirli bir oyun icin takim arkadasi aramasini saglayan gonderi modeli.

struct LFGPost: Codable, Identifiable {

    let id: String

    /// Gonderiyi olusturan kullanicinin ID'si
    let authorID: String

    /// Oynancak oyun
    var game: Game

    /// Oynanacak platform
    var platform: GamingPlatform

    /// Gonderi basligi
    var title: String

    /// Gonderi aciklamasi
    var description: String

    /// Gereken minimum rank (opsiyonel)
    var rankRequirement: String?

    /// Toplam oyuncu slotu
    var slotsTotal: Int

    /// Doldurulmus oyuncu slotu
    var slotsFilled: Int

    /// Katilimci kullanici ID'leri
    var participants: [String]

    /// Planlanan oyun zamani (opsiyonel)
    var scheduledTime: Date?

    /// Gonderinin aktif olup olmadigi
    var isActive: Bool

    /// Gonderinin olusturulma tarihi
    var createdAt: Date
}

// MARK: - Yardimci hesaplamalar

extension LFGPost {

    /// Kalan bos slot sayisi
    var availableSlots: Int {
        return max(slotsTotal - slotsFilled, 0)
    }

    /// Tum slotlarin dolup dolmadigi
    var isFull: Bool {
        return slotsFilled >= slotsTotal
    }

    /// Slot durumunun okunabilir gosterimi (ornegin: "3/5")
    var slotsDisplayString: String {
        return "\(slotsFilled)/\(slotsTotal)"
    }

    /// Planlanan zamanin okunabilir formati
    var formattedScheduledTime: String? {
        guard let scheduledTime = scheduledTime else { return nil }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: scheduledTime)
    }

    /// Gonderinin suresi dolmus mu kontrolu (planlanan zaman gectiyse)
    var isExpired: Bool {
        guard let scheduledTime = scheduledTime else { return false }
        return scheduledTime < Date()
    }
}

// MARK: - Onizleme icin ornek veri

extension LFGPost {

    static let preview = LFGPost(
        id: "lfg-preview-001",
        authorID: "user-001",
        game: Game.preview,
        platform: .pc,
        title: "Valorant Ranked - Diamond+ Takim Araniyor",
        description: "Gece 22:00'de ranked atacagiz. Diamond ve ustu rank gerekli. Discord zorunlu.",
        rankRequirement: "Diamond+",
        slotsTotal: 5,
        slotsFilled: 3,
        participants: ["user-001", "user-003", "user-005"],
        scheduledTime: Date().addingTimeInterval(7200),
        isActive: true,
        createdAt: Date()
    )
}
