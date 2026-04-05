import SwiftUI

// MARK: - Sohbet listesi ekrani
// Yeni eslesmeler yatay kaydirici ve aktif sohbetler listesi icerir.

struct ChatListView: View {

    // MARK: - Gorunum modeli

    @StateObject private var viewModel = ChatViewModel()

    // MARK: - Durum

    @State private var searchText = ""

    // MARK: - Gecici sabit (auth entegrasyonundan sonra degisecek)

    private let currentUserID = FirebaseManager.shared.currentUserID ?? "preview-user-001"

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                if viewModel.isLoading {
                    loadingView
                } else if viewModel.matches.isEmpty {
                    emptyStateView
                } else {
                    chatListContent
                }
            }
            .navigationTitle("chat.list.title")
            .navigationBarTitleDisplayMode(.large)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .searchable(
                text: $searchText,
                placement: .navigationBarDrawer(displayMode: .always),
                prompt: Text("chat.list.search")
            )
            .task {
                await viewModel.loadMatches(userID: currentUserID)
            }
        }
    }

    // MARK: - Sohbet listesi icerigi

    private var chatListContent: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // Yeni eslesmeler bolumu
                if !newMatches.isEmpty {
                    newMatchesSection
                }

                // Aktif sohbetler bolumu
                if !activeChats.isEmpty {
                    activeChatsSection
                }
            }
            .padding(.bottom, 80)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Yeni eslesmeler yatay kaydirici

    private var newMatchesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("chat.list.newMatches")
                .font(.headline.weight(.bold))
                .foregroundColor(.gmTextPrimary)
                .padding(.horizontal)

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 16) {
                    ForEach(newMatches) { match in
                        NavigationLink(value: match) {
                            newMatchAvatar(match: match)
                        }
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.top, 8)
        .padding(.bottom, 16)
        .navigationDestination(for: Match.self) { match in
            ChatRoomView(match: match, currentUserID: currentUserID)
        }
    }

    /// Yeni eslesme avatar gorunu
    private func newMatchAvatar(match: Match) -> some View {
        VStack(spacing: 6) {
            AvatarView(
                imageURL: nil,
                size: 64,
                isOnline: true
            )

            Text(match.otherUserID(currentUserID: currentUserID) ?? String(localized: "chat.list.player"))
                .font(.caption)
                .foregroundColor(.gmTextSecondary)
                .lineLimit(1)
                .frame(width: 64)
        }
    }

    // MARK: - Aktif sohbetler listesi

    private var activeChatsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("chat.list.conversations")
                .font(.headline.weight(.bold))
                .foregroundColor(.gmTextPrimary)
                .padding(.horizontal)

            ForEach(activeChats) { match in
                NavigationLink(value: match) {
                    chatRow(match: match)
                }
            }
            .onDelete(perform: deleteChat)
            .navigationDestination(for: Match.self) { match in
                ChatRoomView(match: match, currentUserID: currentUserID)
            }
        }
    }

    /// Tekil sohbet satiri
    private func chatRow(match: Match) -> some View {
        HStack(spacing: 12) {
            // Avatar
            AvatarView(
                imageURL: nil,
                size: 52,
                isOnline: true
            )

            // Isim ve son mesaj onizlemesi
            VStack(alignment: .leading, spacing: 4) {
                Text(match.otherUserID(currentUserID: currentUserID) ?? String(localized: "chat.list.player"))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.gmTextPrimary)
                    .lineLimit(1)

                lastMessagePreview(for: match)
            }

            Spacer()

            // Zaman damgasi ve okunmamis rozeti
            VStack(alignment: .trailing, spacing: 6) {
                if let timestamp = match.lastMessage?.timestamp {
                    Text(timestamp.relativeTime)
                        .font(.caption2)
                        .foregroundColor(.gmTextTertiary)
                }

                let unread = viewModel.unreadCount(for: match, currentUserID: currentUserID)
                if unread > 0 {
                    unreadBadge(count: unread)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(Color.gmCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.gmBorder, lineWidth: 1)
        )
        .padding(.horizontal)
        .padding(.vertical, 3)
    }

    /// Son mesaj onizleme metni
    private func lastMessagePreview(for match: Match) -> some View {
        Group {
            if let lastMessage = match.lastMessage {
                if lastMessage.type == .text {
                    Text(lastMessage.content)
                } else {
                    HStack(spacing: 4) {
                        Image(systemName: lastMessage.type.iconName)
                            .font(.caption2)
                        Text(lastMessage.type.previewPrefix)
                    }
                }
            } else {
                Text("chat.list.startPrompt")
            }
        }
        .font(.caption)
        .foregroundColor(.gmTextTertiary)
        .lineLimit(1)
    }

    /// Okunmamis mesaj sayisi rozeti
    private func unreadBadge(count: Int) -> some View {
        Text("\(count)")
            .font(.system(size: 11, weight: .bold, design: .rounded))
            .foregroundColor(.white)
            .frame(minWidth: 20, minHeight: 20)
            .background(Color.gmPink)
            .clipShape(Circle())
    }

    // MARK: - Bos durum gorunumu

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 64))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .neonGlow(color: .gmPurple, radius: 16)

            Text("chat.list.empty.title")
                .font(.title3.weight(.bold))
                .foregroundColor(.gmTextPrimary)

            Text("chat.list.empty.message")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .multilineTextAlignment(.center)
        }
        .padding(40)
    }

    // MARK: - Yukleniyor gorunumu

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                .scaleEffect(1.2)
            Text("loading.chats")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
        }
    }

    // MARK: - Filtrelenmis veriler

    private var newMatches: [Match] {
        let list = viewModel.newMatches(currentUserID: currentUserID)
        if searchText.isEmpty { return list }
        return list.filter { match in
            match.otherUserID(currentUserID: currentUserID)?
                .localizedCaseInsensitiveContains(searchText) ?? false
        }
    }

    private var activeChats: [Match] {
        let list = viewModel.activeChats(currentUserID: currentUserID)
        if searchText.isEmpty { return list }
        return list.filter { match in
            match.otherUserID(currentUserID: currentUserID)?
                .localizedCaseInsensitiveContains(searchText) ?? false
        }
    }

    // MARK: - Silme islemi

    private func deleteChat(at offsets: IndexSet) {
        // Sohbet arsivleme / silme mantigi
    }
}

// MARK: - Onizleme

#Preview("ChatListView") {
    ChatListView()
        .preferredColorScheme(.dark)
}

#Preview("ChatListView - Bos Durum") {
    ChatListView()
        .preferredColorScheme(.dark)
}
