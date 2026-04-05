import SwiftUI

// MARK: - Mesaj baloncugu gorunumu
// Metin, gorsel, GIF, oyun daveti ve sesli not turlerine gore farkli gorunumler sunar.

struct MessageBubbleView: View {

    // MARK: - Ozellikler

    let message: Message
    let isFromCurrentUser: Bool

    // MARK: - Govde

    var body: some View {
        HStack(alignment: .bottom, spacing: 6) {
            if isFromCurrentUser { Spacer(minLength: 60) }

            VStack(alignment: isFromCurrentUser ? .trailing : .leading, spacing: 3) {
                // Mesaj turu bazli icerik
                bubbleContent
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(bubbleBackground)
                    .clipShape(bubbleShape)

                // Zaman damgasi ve okundu isareti
                timestampRow
            }

            if !isFromCurrentUser { Spacer(minLength: 60) }
        }
        .padding(.vertical, 2)
    }

    // MARK: - Balon icerigi (mesaj turune gore)

    @ViewBuilder
    private var bubbleContent: some View {
        switch message.type {
        case .text, .emoji:
            textContent

        case .gameInvite:
            gameInviteContent

        case .image:
            imageContent

        case .gif:
            gifContent

        case .voiceNote:
            voiceNoteContent

        default:
            textContent
        }
    }

    // MARK: - Metin mesaji

    private var textContent: some View {
        Text(message.content)
            .font(.subheadline)
            .foregroundColor(.white)
    }

    // MARK: - Oyun daveti karti

    private var gameInviteContent: some View {
        VStack(alignment: .leading, spacing: 10) {
            // Baslik
            HStack(spacing: 8) {
                Image(systemName: "gamecontroller.fill")
                    .font(.system(size: 18))
                    .foregroundColor(.gmCyan)

                Text("chat.bubble.gameInviteTitle")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.white)
            }

            // Oyun bilgisi
            HStack(spacing: 10) {
                // Oyun ikonu placeholder
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gmSurface)
                    .frame(width: 44, height: 44)
                    .overlay(
                        Image(systemName: "gamecontroller.fill")
                            .font(.system(size: 18))
                            .foregroundColor(.gmPurple)
                    )

                VStack(alignment: .leading, spacing: 2) {
                    Text(message.content)
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(.white)

                    Text("chat.bubble.gameInviteSubtitle")
                        .font(.caption)
                        .foregroundColor(.gmTextSecondary)
                }
            }

            // Kabul / Reddet butonlari (sadece karsidan gelenler icin)
            if !isFromCurrentUser {
                HStack(spacing: 10) {
                    Button {
                        // Daveti kabul et
                    } label: {
                        Text("chat.bubble.accept")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.gmGreen)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }

                    Button {
                        // Daveti reddet
                    } label: {
                        Text("chat.bubble.decline")
                            .font(.caption.weight(.bold))
                            .foregroundColor(.gmTextSecondary)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 8)
                            .background(Color.gmSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                    }
                }
            }
        }
        .frame(minWidth: 200)
    }

    // MARK: - Gorsel mesaji

    private var imageContent: some View {
        Group {
            if let url = URL(string: message.content) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                            .frame(maxWidth: 220, maxHeight: 220)
                            .clipShape(RoundedRectangle(cornerRadius: 10))

                    case .failure:
                        imagePlaceholder

                    case .empty:
                        ProgressView()
                            .frame(width: 200, height: 150)

                    @unknown default:
                        imagePlaceholder
                    }
                }
            } else {
                imagePlaceholder
            }
        }
    }

    /// Gorsel yuklenemediginde gosterilecek yedek gorunum
    private var imagePlaceholder: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color.gmSurface)
            .frame(width: 200, height: 150)
            .overlay(
                Image(systemName: "photo.fill")
                    .font(.largeTitle)
                    .foregroundColor(.gmTextTertiary)
            )
    }

    // MARK: - GIF yer tutucu

    private var gifContent: some View {
        RoundedRectangle(cornerRadius: 10)
            .fill(Color.gmSurface)
            .frame(width: 200, height: 150)
            .overlay(
                VStack(spacing: 8) {
                    Image(systemName: "play.rectangle.fill")
                        .font(.title)
                        .foregroundColor(.gmPurple)
                    Text("chat.room.attach.gif")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.gmTextSecondary)
                }
            )
    }

    // MARK: - Sesli not yer tutucu

    private var voiceNoteContent: some View {
        HStack(spacing: 10) {
            // Oynat butonu
            Button {
                // Sesli notu oynat
            } label: {
                Image(systemName: "play.circle.fill")
                    .font(.system(size: 28))
                    .foregroundColor(isFromCurrentUser ? .white : .gmPurple)
            }

            // Dalga formu yer tutucu
            HStack(spacing: 2) {
                ForEach(0..<20, id: \.self) { index in
                    RoundedRectangle(cornerRadius: 1)
                        .fill(isFromCurrentUser ? Color.white.opacity(0.7) : Color.gmPurple.opacity(0.6))
                        .frame(width: 2, height: CGFloat.random(in: 4...20))
                }
            }
            .frame(height: 24)

            // Sure
            Text("0:12")
                .font(.caption2)
                .foregroundColor(isFromCurrentUser ? .white.opacity(0.7) : .gmTextTertiary)
        }
        .frame(minWidth: 180)
    }

    // MARK: - Balon arka plani

    @ViewBuilder
    private var bubbleBackground: some View {
        if isFromCurrentUser {
            LinearGradient(
                colors: [.gmPurple, .gmPink],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        } else {
            Color.gmSurface
        }
    }

    // MARK: - Balon sekli (kuyruk yonu icin farkli kose yaricaplari)

    private var bubbleShape: some Shape {
        UnevenRoundedRectangle(
            topLeadingRadius: isFromCurrentUser ? 18 : 4,
            bottomLeadingRadius: 18,
            bottomTrailingRadius: isFromCurrentUser ? 4 : 18,
            topTrailingRadius: 18
        )
    }

    // MARK: - Zaman damgasi ve okundu isareti satiri

    private var timestampRow: some View {
        HStack(spacing: 4) {
            Text(message.timestamp.timeString)
                .font(.system(size: 10))
                .foregroundColor(.gmTextTertiary)

            // Okundu isareti (sadece gonderenin mesajlarinda)
            if isFromCurrentUser {
                Image(systemName: message.isRead ? "checkmark.circle.fill" : "checkmark.circle")
                    .font(.system(size: 10))
                    .foregroundColor(message.isRead ? .gmCyan : .gmTextTertiary)
            }
        }
    }
}

// MARK: - Onizleme

#Preview("MessageBubbleView - Metin") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 8) {
            MessageBubbleView(
                message: Message(
                    id: "1",
                    senderID: "other",
                    content: "Selam! Valorant oynayalim mi?",
                    type: .text,
                    timestamp: Date(),
                    isRead: true
                ),
                isFromCurrentUser: false
            )

            MessageBubbleView(
                message: Message(
                    id: "2",
                    senderID: "me",
                    content: "Tabii ki! Simdiki rankın ne?",
                    type: .text,
                    timestamp: Date(),
                    isRead: true
                ),
                isFromCurrentUser: true
            )

            MessageBubbleView(
                message: Message(
                    id: "3",
                    senderID: "me",
                    content: "Diamond 2'yim simdi",
                    type: .text,
                    timestamp: Date(),
                    isRead: false
                ),
                isFromCurrentUser: true
            )
        }
        .padding()
    }
}

#Preview("MessageBubbleView - Oyun Daveti") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 12) {
            MessageBubbleView(
                message: Message(
                    id: "invite-1",
                    senderID: "other",
                    content: "Valorant",
                    type: .gameInvite,
                    timestamp: Date(),
                    isRead: false
                ),
                isFromCurrentUser: false
            )

            MessageBubbleView(
                message: Message(
                    id: "invite-2",
                    senderID: "me",
                    content: "Elden Ring",
                    type: .gameInvite,
                    timestamp: Date(),
                    isRead: true
                ),
                isFromCurrentUser: true
            )
        }
        .padding()
    }
}

#Preview("MessageBubbleView - Medya") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 12) {
            MessageBubbleView(
                message: Message(
                    id: "voice-1",
                    senderID: "other",
                    content: "",
                    type: .voiceNote,
                    timestamp: Date(),
                    isRead: true
                ),
                isFromCurrentUser: false
            )

            MessageBubbleView(
                message: Message(
                    id: "gif-1",
                    senderID: "me",
                    content: "",
                    type: .gif,
                    timestamp: Date(),
                    isRead: false
                ),
                isFromCurrentUser: true
            )
        }
        .padding()
    }
}
