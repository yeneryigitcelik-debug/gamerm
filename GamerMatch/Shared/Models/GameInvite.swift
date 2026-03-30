import Foundation

// MARK: - Oyun Daveti Modeli
// Bir kullanicinin digerine gonderdigi oyun davetini temsil eder.

struct GameInvite: Codable, Identifiable {

    let id: String

    /// Daveti gonderen kullanicinin ID'si
    let senderID: String

    /// Daveti alan kullanicinin ID'si
    let receiverID: String

    /// Davet edilen oyun
    let game: Game

    /// Oynanacak platform
    let platform: GamingPlatform

    /// Opsiyonel davet mesaji
    var message: String?

    /// Planlanan oyun zamani (opsiyonel)
    var scheduledTime: Date?

    /// Davetin durumu
    var status: InviteStatus

    /// Davetin olusturulma tarihi
    var createdAt: Date
}

// MARK: - Davet Durumu

enum InviteStatus: String, Codable {
    case pending
    case accepted
    case declined
    case expired

    /// Kullanici arayuzunde gosterilecek durum adi
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .accepted:
            return "Accepted"
        case .declined:
            return "Declined"
        case .expired:
            return "Expired"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .pending:
            return "clock.fill"
        case .accepted:
            return "checkmark.circle.fill"
        case .declined:
            return "xmark.circle.fill"
        case .expired:
            return "exclamationmark.triangle.fill"
        }
    }

    /// Durum rengi icin kullanilabilecek semantik etiket
    var colorLabel: String {
        switch self {
        case .pending:
            return "orange"
        case .accepted:
            return "green"
        case .declined:
            return "red"
        case .expired:
            return "gray"
        }
    }
}

// MARK: - Yardimci hesaplamalar

extension GameInvite {

    /// Davetin beklemede olup olmadigi
    var isPending: Bool {
        return status == .pending
    }

    /// Planlanan zamanin okunabilir formati
    var formattedScheduledTime: String? {
        guard let scheduledTime = scheduledTime else { return nil }
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: scheduledTime)
    }

    /// Davetin suresi dolmus mu kontrolu
    /// Olusturulma tarihinden itibaren 24 saat gecmisse suresi dolmus sayilir.
    var isExpired: Bool {
        let expirationInterval: TimeInterval = 24 * 60 * 60 // 24 saat
        return Date().timeIntervalSince(createdAt) > expirationInterval
    }
}

// MARK: - Onizleme icin ornek veri

extension GameInvite {

    static let preview = GameInvite(
        id: "invite-preview-001",
        senderID: "user-001",
        receiverID: "user-002",
        game: Game.preview,
        platform: .pc,
        message: "Bu aksam Valorant oynayalim mi? Diamond lobisinde rank atacagiz.",
        scheduledTime: Date().addingTimeInterval(3600),
        status: .pending,
        createdAt: Date()
    )
}
