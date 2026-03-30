import Foundation

// MARK: - Eslesme Modeli
// Iki kullanici arasindaki eslesme bilgilerini, uyumluluk puanini ve son mesaji icerir.

struct Match: Codable, Identifiable, Hashable {

    // Hashable uyumu - yalnizca benzersiz ID kullanilir
    static func == (lhs: Match, rhs: Match) -> Bool {
        lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }

    let id: String

    /// Eslesen iki kullanicinin ID'leri
    let users: [String]

    /// Her iki kullanicinin da oynadigi ortak oyunlar
    var commonGames: [Game]

    /// Uyumluluk puani (0-100 arasi)
    var compatibilityScore: Double

    /// Eslesmenin gerceklestigi tarih
    var matchedAt: Date

    /// Sohbetteki son mesaj (hizli onizleme icin)
    var lastMessage: Message?

    /// Eslesmenin aktif olup olmadigi
    var isActive: Bool

    /// Oyun daveti gonderilip gonderilmedigi
    var gameInviteSent: Bool

    // MARK: - Uyumluluk puani sinirlari

    /// Minimum uyumluluk puani
    static let minCompatibilityScore: Double = 0

    /// Maksimum uyumluluk puani
    static let maxCompatibilityScore: Double = 100
}

// MARK: - Yardimci hesaplamalar

extension Match {

    /// Uyumluluk puaninin yuzde olarak gosterimi
    var compatibilityPercentage: String {
        return "\(Int(compatibilityScore))%"
    }

    /// Uyumluluk seviyesine gore etiket
    var compatibilityLabel: String {
        switch compatibilityScore {
        case 80...100:
            return "Perfect Match"
        case 60..<80:
            return "Great Match"
        case 40..<60:
            return "Good Match"
        case 20..<40:
            return "Fair Match"
        default:
            return "Low Match"
        }
    }

    /// Uyumluluk seviyesine gore SF Symbol ikonu
    var compatibilityIconName: String {
        switch compatibilityScore {
        case 80...100:
            return "star.circle.fill"
        case 60..<80:
            return "hand.thumbsup.circle.fill"
        case 40..<60:
            return "checkmark.circle.fill"
        default:
            return "circle.fill"
        }
    }

    /// Verilen kullanici ID'si icin karsi tarafin ID'sini dondurur
    func otherUserID(currentUserID: String) -> String? {
        return users.first { $0 != currentUserID }
    }
}

// MARK: - Onizleme icin ornek veri

extension Match {

    static let preview = Match(
        id: "match-preview-001",
        users: ["user-001", "user-002"],
        commonGames: [Game.preview],
        compatibilityScore: 85.0,
        matchedAt: Date(),
        lastMessage: Message.preview,
        isActive: true,
        gameInviteSent: false
    )
}
