import SwiftUI

// MARK: - Siralama Tablosu Gorunumu
// Kullanicilarin cesitli kategorilerde siralandigini gosteren ekran.
// Podyum stili ilk 3, liste stili 4+ ve kullanici konumu gostergesi icerir.

struct LeaderboardView: View {

    // MARK: - Ozellikler

    @StateObject private var viewModel = SocialViewModel()

    /// Mevcut oturum acmis kullanicinin ID'si
    let currentUserID: String

    // MARK: - Govde

    var body: some View {
        ZStack {
            Color.gmDarkBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Kategori secici
                leaderboardTypePicker

                // Icerik
                if viewModel.isLoading && viewModel.leaderboard.isEmpty {
                    loadingView
                } else if viewModel.leaderboard.isEmpty {
                    emptyStateView
                } else {
                    leaderboardContent
                }
            }

            // Kullanici konumu gostergesi (eger gorunur degilse)
            if let userEntry = currentUserEntry, userEntry.rank > 10 {
                VStack {
                    Spacer()
                    currentUserFloatingIndicator(entry: userEntry)
                        .padding(.bottom, 16)
                        .padding(.horizontal, 16)
                }
            }
        }
        .navigationTitle("leaderboard.title")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadLeaderboard()
        }
        .onChange(of: viewModel.selectedLeaderboardType) { _, _ in
            Task { await viewModel.loadLeaderboard() }
        }
    }

    // MARK: - Mevcut kullanicinin siralama girisi

    private var currentUserEntry: LeaderboardEntry? {
        viewModel.leaderboard.first { $0.id == currentUserID }
    }

    // MARK: - Kategori secici

    private var leaderboardTypePicker: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                ForEach(LeaderboardType.allCases, id: \.self) { type in
                    Button {
                        withAnimation(.easeInOut(duration: 0.25)) {
                            viewModel.selectedLeaderboardType = type
                        }
                    } label: {
                        HStack(spacing: 6) {
                            Image(systemName: type.iconName)
                                .font(.system(size: 12, weight: .semibold))
                            Text(type.displayName)
                                .font(.caption.weight(.bold))
                        }
                        .foregroundColor(
                            viewModel.selectedLeaderboardType == type ? .white : .gmTextSecondary
                        )
                        .padding(.horizontal, 16)
                        .padding(.vertical, 10)
                        .background(
                            viewModel.selectedLeaderboardType == type
                                ? AnyShapeStyle(
                                    LinearGradient(
                                        colors: [.gmPurple, .gmPink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                : AnyShapeStyle(Color.gmSurface)
                        )
                        .clipShape(Capsule())
                        .overlay(
                            Capsule()
                                .strokeBorder(
                                    viewModel.selectedLeaderboardType == type ? Color.clear : Color.gmBorder,
                                    lineWidth: 1
                                )
                        )
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.gmCardBg.opacity(0.5))
    }

    // MARK: - Siralama icerik alani

    private var leaderboardContent: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Podyum (ilk 3)
                if viewModel.leaderboard.count >= 3 {
                    podiumView
                        .padding(.top, 16)
                }

                // Liste (4+)
                let remainingEntries = Array(viewModel.leaderboard.dropFirst(min(3, viewModel.leaderboard.count)))
                if !remainingEntries.isEmpty {
                    VStack(spacing: 4) {
                        ForEach(remainingEntries) { entry in
                            leaderboardRow(entry: entry)
                        }
                    }
                    .padding(.horizontal, 16)
                }

                // Alt bosluk (floating gosterge icin)
                Spacer().frame(height: 80)
            }
            .padding(.bottom, 16)
        }
        .refreshable {
            await viewModel.loadLeaderboard()
        }
    }

    // MARK: - Podyum gorunumu (1. | 2. | 3.)

    private var podiumView: some View {
        HStack(alignment: .bottom, spacing: 12) {
            // 2. siradaki (sol)
            if viewModel.leaderboard.count > 1 {
                podiumEntry(
                    entry: viewModel.leaderboard[1],
                    crownColor: .gray,
                    crownIcon: "medal.fill",
                    podiumHeight: 80,
                    avatarSize: 64
                )
            }

            // 1. siradaki (orta, en yuksek)
            if viewModel.leaderboard.count > 0 {
                podiumEntry(
                    entry: viewModel.leaderboard[0],
                    crownColor: .gmYellow,
                    crownIcon: "crown.fill",
                    podiumHeight: 110,
                    avatarSize: 80
                )
            }

            // 3. siradaki (sag)
            if viewModel.leaderboard.count > 2 {
                podiumEntry(
                    entry: viewModel.leaderboard[2],
                    crownColor: .gmOrange,
                    crownIcon: "medal.fill",
                    podiumHeight: 60,
                    avatarSize: 56
                )
            }
        }
        .padding(.horizontal, 24)
    }

    // MARK: - Podyum girisi

    private func podiumEntry(
        entry: LeaderboardEntry,
        crownColor: Color,
        crownIcon: String,
        podiumHeight: CGFloat,
        avatarSize: CGFloat
    ) -> some View {
        VStack(spacing: 8) {
            // Tac/madalya ikonu
            ZStack {
                Image(systemName: crownIcon)
                    .font(.system(size: entry.rank == 1 ? 28 : 22, weight: .bold))
                    .foregroundColor(crownColor)
                    .shadow(color: crownColor.opacity(0.6), radius: entry.rank == 1 ? 10 : 6, x: 0, y: 0)
            }

            // Avatar
            ZStack {
                // Neon parlama halesi (1. siradaki icin ekstra belirgin)
                if entry.rank == 1 {
                    Circle()
                        .fill(crownColor.opacity(0.15))
                        .frame(width: avatarSize + 20, height: avatarSize + 20)

                    Circle()
                        .stroke(
                            AngularGradient(
                                colors: [.gmPurple, .gmPink, .gmCyan, .gmPurple],
                                center: .center
                            ),
                            lineWidth: 3
                        )
                        .frame(width: avatarSize + 10, height: avatarSize + 10)
                }

                AvatarView(
                    imageURL: entry.user.avatarURL,
                    size: avatarSize,
                    isOnline: entry.user.lastActive.isOnline,
                    level: entry.user.level
                )
            }

            // Isim
            Text(entry.user.displayName)
                .font(.caption.weight(.bold))
                .foregroundColor(.white)
                .lineLimit(1)

            // GamerTag
            Text("@\(entry.user.gamerTag)")
                .font(.caption2)
                .foregroundColor(.gmTextTertiary)
                .lineLimit(1)

            // Puan
            Text(formattedScore(entry.score))
                .font(.subheadline.weight(.heavy))
                .foregroundColor(crownColor)

            // Podyum sutunu
            RoundedRectangle(cornerRadius: 8)
                .fill(
                    LinearGradient(
                        colors: [crownColor.opacity(0.3), crownColor.opacity(0.1)],
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .frame(height: podiumHeight)
                .overlay(
                    Text("#\(entry.rank)")
                        .font(.title3.weight(.black))
                        .foregroundColor(crownColor.opacity(0.6))
                )
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .strokeBorder(crownColor.opacity(0.3), lineWidth: 1)
                )
        }
        .frame(maxWidth: .infinity)
    }

    // MARK: - Siralama satiri (4+)

    private func leaderboardRow(entry: LeaderboardEntry) -> some View {
        let isCurrentUser = entry.id == currentUserID

        return HStack(spacing: 14) {
            // Sira numarasi
            Text("#\(entry.rank)")
                .font(.subheadline.weight(.heavy))
                .foregroundColor(isCurrentUser ? .gmPurple : .gmTextTertiary)
                .frame(width: 40, alignment: .leading)

            // Avatar
            AvatarView(
                imageURL: entry.user.avatarURL,
                size: 42,
                isOnline: entry.user.lastActive.isOnline
            )

            // Isim ve gamerTag
            VStack(alignment: .leading, spacing: 2) {
                Text(entry.user.displayName)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)

                Text("@\(entry.user.gamerTag)")
                    .font(.caption2)
                    .foregroundColor(.gmTextTertiary)
                    .lineLimit(1)
            }

            Spacer()

            // Puan
            Text(formattedScore(entry.score))
                .font(.subheadline.weight(.bold))
                .foregroundColor(isCurrentUser ? .gmPurple : .gmTextSecondary)

            // Seviye rozeti
            levelBadge(level: entry.user.level)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            isCurrentUser ? Color.gmPurple.opacity(0.08) : Color.gmCardBg
        )
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(
                    isCurrentUser ? Color.gmPurple.opacity(0.4) : Color.gmBorder,
                    lineWidth: isCurrentUser ? 1.5 : 0.5
                )
        )
    }

    // MARK: - Seviye rozeti

    private func levelBadge(level: Int) -> some View {
        HStack(spacing: 3) {
            Image(systemName: "star.fill")
                .font(.system(size: 8))
            Text(String(format: String(localized: "leaderboard.levelShort"), level))
                .font(.caption2.weight(.bold))
        }
        .foregroundColor(.gmYellow)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.gmYellow.opacity(0.12))
        .clipShape(Capsule())
    }

    // MARK: - Kullanici konumu gostergesi (floating)

    private func currentUserFloatingIndicator(entry: LeaderboardEntry) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "person.fill")
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(.gmPurple)

            Text(String(format: String(localized: "leaderboard.youRank"), entry.rank))
                .font(.subheadline.weight(.heavy))
                .foregroundColor(.white)

            Spacer()

            Text(formattedScore(entry.score))
                .font(.subheadline.weight(.bold))
                .foregroundColor(.gmPurple)

            Image(systemName: "chevron.up")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.gmTextTertiary)
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(.ultraThinMaterial)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(
                    LinearGradient(
                        colors: [.gmPurple.opacity(0.5), .gmPink.opacity(0.3)],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 1.5
                )
        )
        .shadow(color: .gmPurple.opacity(0.3), radius: 10, x: 0, y: 4)
    }

    // MARK: - Yukleme gorunumu

    private var loadingView: some View {
        VStack(spacing: 16) {
            Spacer()
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                .scaleEffect(1.2)
            Text("leaderboard.loading")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
            Spacer()
        }
    }

    // MARK: - Bos durum gorunumu

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "chart.bar.fill")
                .font(.system(size: 48))
                .foregroundColor(.gmPurple.opacity(0.5))

            Text("leaderboard.empty.title")
                .font(.title3.weight(.bold))
                .foregroundColor(.white)

            Text("leaderboard.empty.message")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            Spacer()
        }
    }

    // MARK: - Yardimci metodlar

    /// Puani okunabilir formata cevirir (ornegin: 1250 -> "1.2K")
    private func formattedScore(_ score: Int) -> String {
        if score >= 10000 {
            let thousands = Double(score) / 1000.0
            return String(format: "%.1fK", thousands)
        } else if score >= 1000 {
            let thousands = Double(score) / 1000.0
            return String(format: "%.1fK", thousands)
        }
        return "\(score)"
    }
}

// MARK: - Onizleme

#Preview("Siralama Tablosu") {
    NavigationStack {
        LeaderboardView(currentUserID: "preview-user-001")
    }
    .preferredColorScheme(.dark)
}
