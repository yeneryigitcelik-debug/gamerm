import Foundation
import Supabase

// MARK: - Sohbet gorunum modeli
// Eslesmeler listesi ve birebir mesajlasma ekranlari icin veri yonetimi ve is mantigi saglar.

@MainActor
class ChatViewModel: ObservableObject {

    // MARK: - Yayinlanan ozellikler

    @Published var matches: [Match] = []
    @Published var messages: [Message] = []
    @Published var isLoading = false
    @Published var messageText = ""
    @Published var errorMessage: String?

    // MARK: - Bagimliliklar

    private let chatService: ChatServiceProtocol
    private var messagesChannel: RealtimeChannelV2?
    private var matchesChannel: RealtimeChannelV2?

    // MARK: - Yasam dongusu

    init(chatService: ChatServiceProtocol = ChatService()) {
        self.chatService = chatService
    }

    nonisolated deinit {
    }

    // MARK: - Eslesmeler

    /// Kullanicinin eslesmelerini yukler ve gercek zamanli dinleyici baslatir
    func loadMatches(userID: String) async {
        isLoading = true
        errorMessage = nil

        do {
            matches = try await chatService.fetchMatches(for: userID)
        } catch {
            errorMessage = String(format: String(localized: "chat.error.loadMatches"), error.localizedDescription)
        }

        isLoading = false

        // Gercek zamanli guncellemeler icin Supabase Realtime kanali
        Task { await matchesChannel?.unsubscribe() }
        matchesChannel = chatService.listenForMatches(userID: userID) { [weak self] updatedMatches in
            Task { @MainActor in
                self?.matches = updatedMatches
            }
        }
    }

    // MARK: - Mesajlar

    /// Belirli bir eslesmenin mesajlarini gercek zamanli dinler
    func loadMessages(matchID: String) {
        Task { await messagesChannel?.unsubscribe() }
        messagesChannel = chatService.listenForMessages(matchID: matchID) { [weak self] updatedMessages in
            Task { @MainActor in
                self?.messages = updatedMessages
            }
        }
    }

    /// Metin mesaji gonderir
    func sendMessage(matchID: String, senderID: String) async {
        let trimmed = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        let message = Message(
            id: UUID().uuidString,
            senderID: senderID,
            content: trimmed,
            type: .text,
            timestamp: Date(),
            isRead: false
        )

        // Hemen ekrana ekle (iyimser guncelleme)
        messages.append(message)
        messageText = ""

        do {
            try await chatService.sendMessage(matchID: matchID, message: message)
        } catch {
            // Basarisiz olursa mesaji kaldır
            messages.removeAll { $0.id == message.id }
            errorMessage = String(format: String(localized: "chat.error.sendMessage"), error.localizedDescription)
        }
    }

    /// Oyun daveti gonderir
    func sendGameInvite(matchID: String, senderID: String, invite: GameInvite) async {
        do {
            try await chatService.sendGameInvite(matchID: matchID, invite: invite)
        } catch {
            errorMessage = String(format: String(localized: "chat.error.sendInvite"), error.localizedDescription)
        }
    }

    /// Mesaji okundu olarak isaretler
    func markAsRead(matchID: String, messageID: String) async {
        do {
            try await chatService.markAsRead(matchID: matchID, messageID: messageID)
        } catch {
            print("ChatViewModel: Okundu isareti hata — \(error.localizedDescription)")
        }
    }

    // MARK: - Dinleyicileri kaldirma

    private func removeListeners() {
        Task {
            await messagesChannel?.unsubscribe()
            await matchesChannel?.unsubscribe()
        }
        messagesChannel = nil
        matchesChannel = nil
    }

    // MARK: - Yardimci hesaplamalar

    /// Mesajlari tarihe gore gruplandirarak geri dondurur
    var groupedMessages: [(date: String, messages: [Message])] {
        let calendar = Calendar.current
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "tr_TR")

        let grouped = Dictionary(grouping: messages) { message -> String in
            if calendar.isDateInToday(message.timestamp) {
                return "Bugun"
            } else if calendar.isDateInYesterday(message.timestamp) {
                return "Dun"
            } else {
                formatter.dateFormat = "d MMMM yyyy"
                return formatter.string(from: message.timestamp)
            }
        }

        // Kronolojik siralama (eski gunler once)
        return grouped
            .sorted { lhs, rhs in
                let lhsDate = lhs.value.first?.timestamp ?? Date.distantPast
                let rhsDate = rhs.value.first?.timestamp ?? Date.distantPast
                return lhsDate < rhsDate
            }
            .map { (date: $0.key, messages: $0.value) }
    }

    /// Belirli bir eslesme icin okunmamis mesaj sayisini hesaplar
    func unreadCount(for match: Match, currentUserID: String) -> Int {
        guard let lastMessage = match.lastMessage else { return 0 }
        if lastMessage.senderID == currentUserID { return 0 }
        return lastMessage.isRead ? 0 : 1
    }

    /// Yeni eslesmeler (henuz mesaj gonderilmemis)
    func newMatches(currentUserID: String) -> [Match] {
        matches.filter { $0.lastMessage == nil }
    }

    /// Aktif sohbetler (en az bir mesaj var)
    func activeChats(currentUserID: String) -> [Match] {
        matches.filter { $0.lastMessage != nil }
    }
}
