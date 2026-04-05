import SwiftUI

// MARK: - Birebir sohbet odasi ekrani
// Mesaj baloncuklari, tarih ayricilari, metin girisi ve oyun daveti destegi icerir.

struct ChatRoomView: View {

    // MARK: - Ozellikler

    let match: Match
    let currentUserID: String

    // MARK: - Gorunum modeli

    @StateObject private var viewModel = ChatViewModel()

    // MARK: - Durum

    @State private var showAttachmentMenu = false
    @State private var showGameInvite = false
    @State private var scrollProxy: ScrollViewProxy?

    // MARK: - Ortam

    @Environment(\.dismiss) private var dismiss

    // MARK: - Govde

    var body: some View {
        ZStack {
            Color.gmDarkBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Mesaj alani
                messagesScrollView

                // Alt giris cubugu
                messageInputBar
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                customNavigationBar
            }
        }
        .toolbarColorScheme(.dark, for: .navigationBar)
        .sheet(isPresented: $showGameInvite) {
            GameInviteView(
                match: match,
                currentUserID: currentUserID
            ) { invite in
                Task {
                    await viewModel.sendGameInvite(
                        matchID: match.id,
                        senderID: currentUserID,
                        invite: invite
                    )
                }
            }
        }
        .onAppear {
            viewModel.loadMessages(matchID: match.id)
        }
    }

    // MARK: - Ozel navigasyon cubugu

    private var customNavigationBar: some View {
        HStack(spacing: 10) {
            // Geri butonu
            Button {
                dismiss()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.gmPurple)
            }

            // Kucuk avatar
            AvatarView(
                imageURL: nil,
                size: 36,
                isOnline: true
            )

            // Isim ve durum bilgisi
            VStack(alignment: .leading, spacing: 1) {
                Text(match.otherUserID(currentUserID: currentUserID) ?? String(localized: "chat.list.player"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.gmTextPrimary)

                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 6, height: 6)

                    Text(String(format: String(localized: "chat.room.nowPlaying"), match.commonGames.first?.name ?? String(localized: "chat.room.unknownGame")))
                        .font(.caption2)
                        .foregroundColor(.gmGreen)
                }
            }
        }
    }

    // MARK: - Mesajlar kaydirma gorunumu

    private var messagesScrollView: some View {
        ScrollViewReader { proxy in
            ScrollView {
                LazyVStack(spacing: 4) {
                    ForEach(viewModel.groupedMessages, id: \.date) { group in
                        // Tarih ayiricisi
                        dateSeparator(text: group.date)

                        // Mesaj baloncuklari
                        ForEach(group.messages) { message in
                            MessageBubbleView(
                                message: message,
                                isFromCurrentUser: message.senderID == currentUserID
                            )
                            .id(message.id)
                            .onAppear {
                                // Karsidan gelen okunmamis mesajlari isaretle
                                if message.senderID != currentUserID && !message.isRead {
                                    Task {
                                        await viewModel.markAsRead(
                                            matchID: match.id,
                                            messageID: message.id
                                        )
                                    }
                                }
                            }
                        }
                    }
                }
                .padding(.horizontal, 12)
                .padding(.top, 8)
                .padding(.bottom, 8)
            }
            .scrollIndicators(.hidden)
            .scrollDismissesKeyboard(.interactively)
            .onAppear {
                scrollProxy = proxy
            }
            .onChange(of: viewModel.messages.count) { _, _ in
                scrollToBottom()
            }
        }
    }

    /// Tarih ayirici gorunu
    private func dateSeparator(text: String) -> some View {
        HStack {
            VStack { Divider().background(Color.gmBorder) }
            Text(text)
                .font(.caption2.weight(.medium))
                .foregroundColor(.gmTextTertiary)
                .padding(.horizontal, 10)
                .padding(.vertical, 4)
                .background(Color.gmSurface.opacity(0.6))
                .clipShape(Capsule())
            VStack { Divider().background(Color.gmBorder) }
        }
        .padding(.vertical, 8)
    }

    // MARK: - Mesaj girisi cubugu

    private var messageInputBar: some View {
        VStack(spacing: 0) {
            Divider()
                .background(Color.gmBorder)

            HStack(spacing: 10) {
                // Ek dosya butonu
                attachmentButton

                // Metin alani
                textField

                // Oyun daveti hizli buton
                gameInviteButton

                // Gonder butonu
                sendButton
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            .background(Color.gmCardBg)
        }
    }

    /// Ek dosya menüsu butonu
    private var attachmentButton: some View {
        Menu {
            Button {
                showGameInvite = true
            } label: {
                Label("chat.room.attach.gameInvite", systemImage: "gamecontroller.fill")
            }

            Button {
                // GIF secici
            } label: {
                Label("chat.room.attach.gif", systemImage: "play.rectangle.fill")
            }

            Button {
                // Klip paylasimi
            } label: {
                Label("chat.room.attach.clip", systemImage: "film.fill")
            }
        } label: {
            Image(systemName: "plus.circle.fill")
                .font(.system(size: 26))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
        }
    }

    /// Mesaj metin alani
    private var textField: some View {
        TextField("chat.room.placeholder", text: $viewModel.messageText, axis: .vertical)
            .textFieldStyle(.plain)
            .font(.subheadline)
            .foregroundColor(.gmTextPrimary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(Color.gmSurface)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gmBorder, lineWidth: 1)
            )
            .lineLimit(1...5)
    }

    /// Oyun daveti hizli butonu
    private var gameInviteButton: some View {
        Button {
            showGameInvite = true
        } label: {
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 18))
                .foregroundColor(.gmPurple)
        }
    }

    /// Gonder butonu
    private var sendButton: some View {
        Button {
            Task {
                await viewModel.sendMessage(
                    matchID: match.id,
                    senderID: currentUserID
                )
                scrollToBottom()
            }
        } label: {
            Image(systemName: "arrow.up.circle.fill")
                .font(.system(size: 30))
                .foregroundStyle(
                    viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
                    ? Color.gmTextTertiary
                    : LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ).asColor
                )
        }
        .disabled(viewModel.messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
    }

    // MARK: - Yardimci fonksiyonlar

    private func scrollToBottom() {
        guard let lastMessage = viewModel.messages.last else { return }
        withAnimation(.easeOut(duration: AppConstants.Animation.quick)) {
            scrollProxy?.scrollTo(lastMessage.id, anchor: .bottom)
        }
    }
}

// MARK: - LinearGradient renk donusturucu yardimcisi

private extension ShapeStyle where Self == LinearGradient {
    var asColor: Color {
        // Gonder butonu aktif rengini temsil eder
        Color.gmPurple
    }
}

// MARK: - Onizleme

#Preview("ChatRoomView") {
    NavigationStack {
        ChatRoomView(
            match: .preview,
            currentUserID: "user-001"
        )
    }
    .preferredColorScheme(.dark)
}
