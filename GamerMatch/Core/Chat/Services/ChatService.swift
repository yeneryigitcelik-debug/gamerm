import Foundation
import Supabase

// MARK: - Sohbet servisi protokolu
// Eslesmeler ve mesajlar icin Supabase CRUD islemlerini ve gercek zamanli dinleyicileri tanimlar.

protocol ChatServiceProtocol {
    func fetchMatches(for userID: String) async throws -> [Match]
    func fetchMessages(matchID: String) async throws -> [Message]
    func sendMessage(matchID: String, message: Message) async throws
    func sendGameInvite(matchID: String, invite: GameInvite) async throws
    func markAsRead(matchID: String, messageID: String) async throws
    func listenForMessages(matchID: String, onUpdate: @escaping ([Message]) -> Void) -> RealtimeChannelV2
    func listenForMatches(userID: String, onUpdate: @escaping ([Match]) -> Void) -> RealtimeChannelV2
}

// MARK: - Mesaj satir modeli (veritabanina yazmak icin)

private struct MessageInsertRow: Codable {
    let id: String
    let matchID: String
    let senderID: String
    let content: String
    let type: String
    let createdAt: String
    let isRead: Bool

    enum CodingKeys: String, CodingKey {
        case id
        case matchID = "match_id"
        case senderID = "sender_id"
        case content
        case type
        case createdAt = "created_at"
        case isRead = "is_read"
    }
}

// MARK: - Son mesaj guncelleme modeli

private struct LastMessageUpdate: Codable {
    let lastMessageID: String
    let lastMessageSenderID: String
    let lastMessageContent: String
    let lastMessageType: String
    let lastMessageTimestamp: String
    let lastMessageIsRead: Bool

    enum CodingKeys: String, CodingKey {
        case lastMessageID = "last_message_id"
        case lastMessageSenderID = "last_message_sender_id"
        case lastMessageContent = "last_message_content"
        case lastMessageType = "last_message_type"
        case lastMessageTimestamp = "last_message_timestamp"
        case lastMessageIsRead = "last_message_is_read"
    }
}

// MARK: - Supabase tabanli sohbet servisi

class ChatService: ChatServiceProtocol {

    // MARK: - Bagimliliklar

    private let client = SupabaseManager.shared.client

    // MARK: - Eslesmeler

    /// Kullanicinin tum aktif eslesmelerini getirir, son mesaj zamanina gore sirali
    func fetchMatches(for userID: String) async throws -> [Match] {
        // user1_id veya user2_id olarak eslesen satirlari ayri ayri cek
        let matches1: [Match] = try await client.database
            .from(SupabaseManager.Table.matches)
            .select()
            .eq("user1_id", value: userID)
            .eq("is_active", value: true)
            .execute()
            .value

        let matches2: [Match] = try await client.database
            .from(SupabaseManager.Table.matches)
            .select()
            .eq("user2_id", value: userID)
            .eq("is_active", value: true)
            .execute()
            .value

        let allMatches = matches1 + matches2

        // Son mesaj zamanina gore azalan siralama
        return allMatches.sorted { lhs, rhs in
            let lhsDate = lhs.lastMessage?.timestamp ?? lhs.matchedAt
            let rhsDate = rhs.lastMessage?.timestamp ?? rhs.matchedAt
            return lhsDate > rhsDate
        }
    }

    /// Eslesmeler icin Supabase Realtime dinleyicisi baslatir
    func listenForMatches(userID: String, onUpdate: @escaping ([Match]) -> Void) -> RealtimeChannelV2 {
        let channel = client.realtimeV2.channel("matches_\(userID)")

        let changes = channel.postgresChange(
            AnyAction.self,
            table: SupabaseManager.Table.matches
        )

        Task {
            await channel.subscribe()
            for await _ in changes {
                // Degisiklik geldiginde tum eslesmeler yeniden cekilir
                if let matches = try? await self.fetchMatches(for: userID) {
                    await MainActor.run {
                        onUpdate(matches)
                    }
                }
            }
        }

        return channel
    }

    // MARK: - Mesajlar

    /// Belirli bir eslesmenin tum mesajlarini zamana gore sirali getirir
    func fetchMessages(matchID: String) async throws -> [Message] {
        let messages: [Message] = try await client.database
            .from(SupabaseManager.Table.messages)
            .select()
            .eq("match_id", value: matchID)
            .order("created_at", ascending: true)
            .execute()
            .value

        return messages
    }

    /// Mesajlar icin Supabase Realtime dinleyicisi baslatir (canli sohbet)
    func listenForMessages(matchID: String, onUpdate: @escaping ([Message]) -> Void) -> RealtimeChannelV2 {
        let channel = client.realtimeV2.channel("messages_\(matchID)")

        let changes = channel.postgresChange(
            AnyAction.self,
            table: SupabaseManager.Table.messages,
            filter: "match_id=eq.\(matchID)"
        )

        Task {
            await channel.subscribe()
            for await _ in changes {
                // Degisiklik geldiginde tum mesajlar yeniden cekilir
                if let messages = try? await self.fetchMessages(matchID: matchID) {
                    await MainActor.run {
                        onUpdate(messages)
                    }
                }
            }
        }

        return channel
    }

    // MARK: - Mesaj gonderme

    /// Yeni bir metin mesaji gonderir ve eslesmenin lastMessage alanini gunceller
    func sendMessage(matchID: String, message: Message) async throws {
        // Mesaji messages tablosuna yaz
        let messageRow = MessageInsertRow(
            id: message.id,
            matchID: matchID,
            senderID: message.senderID,
            content: message.content,
            type: message.type.rawValue,
            createdAt: ISO8601DateFormatter().string(from: message.timestamp),
            isRead: false
        )

        try await client.database
            .from(SupabaseManager.Table.messages)
            .insert(messageRow)
            .execute()

        // Eslesmenin son mesaj onizlemesini guncelle
        let lastMessageUpdate = LastMessageUpdate(
            lastMessageID: message.id,
            lastMessageSenderID: message.senderID,
            lastMessageContent: message.content,
            lastMessageType: message.type.rawValue,
            lastMessageTimestamp: ISO8601DateFormatter().string(from: message.timestamp),
            lastMessageIsRead: false
        )

        try await client.database
            .from(SupabaseManager.Table.matches)
            .update(lastMessageUpdate)
            .eq("id", value: matchID)
            .execute()
    }

    // MARK: - Oyun daveti gonderme

    /// Oyun daveti mesaji olusturur ve gonderir
    func sendGameInvite(matchID: String, invite: GameInvite) async throws {
        // Davet bilgisini mesaj olarak kaydet
        let inviteMessage = Message(
            id: UUID().uuidString,
            senderID: invite.senderID,
            content: invite.game.name,
            type: .gameInvite,
            timestamp: Date(),
            isRead: false
        )

        try await sendMessage(matchID: matchID, message: inviteMessage)

        // Eslesme kaydindaki davet durumunu guncelle
        struct GameInviteUpdate: Codable {
            let gameInviteSent: Bool
            enum CodingKeys: String, CodingKey {
                case gameInviteSent = "game_invite_sent"
            }
        }

        try await client.database
            .from(SupabaseManager.Table.matches)
            .update(GameInviteUpdate(gameInviteSent: true))
            .eq("id", value: matchID)
            .execute()
    }

    // MARK: - Okundu isaretleme

    /// Belirli bir mesaji okundu olarak isaretler
    func markAsRead(matchID: String, messageID: String) async throws {
        struct ReadUpdate: Codable {
            let isRead: Bool
            enum CodingKeys: String, CodingKey {
                case isRead = "is_read"
            }
        }

        try await client.database
            .from(SupabaseManager.Table.messages)
            .update(ReadUpdate(isRead: true))
            .eq("id", value: messageID)
            .execute()
    }
}
