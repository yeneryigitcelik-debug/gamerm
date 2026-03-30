import Foundation

// MARK: - Mesaj Modeli
// Kullanicilar arasindaki sohbet mesajlarini temsil eder. Metin, gorsel, GIF, oyun daveti vb. destekler.

struct Message: Codable, Identifiable {

    let id: String

    /// Mesaji gonderen kullanicinin ID'si
    let senderID: String

    /// Mesaj icerigi (metin, URL veya davet bilgisi)
    var content: String

    /// Mesaj turu
    var type: MessageType

    /// Mesajin gonderildigi zaman
    var timestamp: Date

    /// Mesajin okunup okunmadigi
    var isRead: Bool
}

// MARK: - Mesaj Turu

enum MessageType: String, Codable {
    case text
    case image
    case gif
    case gameInvite
    case gameClip
    case voiceNote
    case emoji
    case sticker

    /// Kullanici arayuzunde gosterilecek tur adi
    var displayName: String {
        switch self {
        case .text:
            return "Text"
        case .image:
            return "Image"
        case .gif:
            return "GIF"
        case .gameInvite:
            return "Game Invite"
        case .gameClip:
            return "Game Clip"
        case .voiceNote:
            return "Voice Note"
        case .emoji:
            return "Emoji"
        case .sticker:
            return "Sticker"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .text:
            return "text.bubble.fill"
        case .image:
            return "photo.fill"
        case .gif:
            return "play.rectangle.fill"
        case .gameInvite:
            return "gamecontroller.fill"
        case .gameClip:
            return "film.fill"
        case .voiceNote:
            return "mic.fill"
        case .emoji:
            return "face.smiling.fill"
        case .sticker:
            return "square.on.square.fill"
        }
    }

    /// Sohbet listesinde mesaj onizlemesi icin kullanilacak kisa aciklama
    var previewPrefix: String {
        switch self {
        case .text:
            return ""
        case .image:
            return "Sent a photo"
        case .gif:
            return "Sent a GIF"
        case .gameInvite:
            return "Sent a game invite"
        case .gameClip:
            return "Shared a game clip"
        case .voiceNote:
            return "Sent a voice note"
        case .emoji:
            return ""
        case .sticker:
            return "Sent a sticker"
        }
    }
}

// MARK: - Onizleme icin ornek veri

extension Message {

    static let preview = Message(
        id: "msg-preview-001",
        senderID: "user-001",
        content: "Valorant oynayalim mi? Diamond lobisindeyim.",
        type: .text,
        timestamp: Date(),
        isRead: false
    )

    static let previewList: [Message] = [
        Message(
            id: "msg-001",
            senderID: "user-001",
            content: "Selam! Profildeki Elden Ring saatlerin cok iyi.",
            type: .text,
            timestamp: Date().addingTimeInterval(-3600),
            isRead: true
        ),
        Message(
            id: "msg-002",
            senderID: "user-002",
            content: "Tesekkurler! Beraber co-op yapalim mi?",
            type: .text,
            timestamp: Date().addingTimeInterval(-1800),
            isRead: true
        ),
        Message(
            id: "msg-003",
            senderID: "user-001",
            content: "",
            type: .gameInvite,
            timestamp: Date(),
            isRead: false
        )
    ]
}
