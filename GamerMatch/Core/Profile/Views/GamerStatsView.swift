import SwiftUI

// MARK: - Oyun istatistikleri ekrani
// Kullanicinin oyun istatistiklerini, rank bilgilerini ve bagli platform verilerini gosterir.
// Grid duzende istatistik kartlari, neon vurgular ve koyu oyun temasi.

struct GamerStatsView: View {

    // MARK: - Durum yonetimi

    @StateObject private var viewModel = ProfileViewModel()
    @Environment(\.dismiss) private var dismiss

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                if viewModel.isLoading && viewModel.user == nil {
                    loadingView
                } else if let user = viewModel.user {
                    statsContent(user: user)
                } else {
                    emptyStateView
                }
            }
            .navigationTitle("Oyun Istatistikleri")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Color.gmTextSecondary, Color.gmSurface)
                    }
                }
            }
            .task {
                await viewModel.loadProfile()
            }
        }
    }

    // MARK: - Istatistik icerigi

    @ViewBuilder
    private func statsContent(user: User) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 20) {

                // Gamer skor baslik karti
                gamerScoreHeader(user: user)

                // Istatistik izgarasi
                statsGrid(user: user)

                // Tur dagilimi
                genreBreakdown(profile: user.gamerProfile)

                // Steam istatistikleri (bagli ise)
                if user.gamerProfile.steamID != nil {
                    linkedPlatformSection(
                        name: "Steam",
                        icon: "gamecontroller",
                        linkedID: user.gamerProfile.steamID,
                        color: .gmCyan,
                        stats: steamStats
                    )
                }

                // Riot istatistikleri (bagli ise)
                if user.gamerProfile.riotID != nil {
                    linkedPlatformSection(
                        name: "Riot Games",
                        icon: "shield.fill",
                        linkedID: user.gamerProfile.riotID,
                        color: .gmRed,
                        stats: riotStats
                    )
                }

                // Bagli olmayan platformlar icin bagla CTA
                if user.gamerProfile.steamID == nil && user.gamerProfile.riotID == nil {
                    connectPrompt
                }

                Spacer(minLength: 32)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
    }

    // MARK: - Gamer skor baslik karti

    @ViewBuilder
    private func gamerScoreHeader(user: User) -> some View {
        VStack(spacing: 16) {
            // Skor halka gorseli
            ZStack {
                // Arka plan halkasi
                Circle()
                    .stroke(Color.gmSurface, lineWidth: 8)
                    .frame(width: 120, height: 120)

                // Ilerleme halkasi
                Circle()
                    .trim(from: 0, to: viewModel.levelProgress)
                    .stroke(
                        LinearGradient(
                            colors: [.gmPurple, .gmPink, .gmCyan],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        style: StrokeStyle(lineWidth: 8, lineCap: .round)
                    )
                    .frame(width: 120, height: 120)
                    .rotationEffect(.degrees(-90))
                    .neonGlow(color: .gmPurple, radius: 8)

                // Seviye sayisi
                VStack(spacing: 2) {
                    Text("\(user.level)")
                        .font(.system(size: 36, weight: .black, design: .rounded))
                        .foregroundColor(.gmTextPrimary)
                    Text("SEVIYE")
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.gmTextTertiary)
                }
            }

            // Unvan
            Text(viewModel.levelTitle)
                .font(.title3.weight(.bold))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            // XP bilgisi
            Text("\(user.xpPoints) XP")
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.gmTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(24)
        .background(Color.gmCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 20))
        .overlay(
            RoundedRectangle(cornerRadius: 20)
                .strokeBorder(
                    LinearGradient(
                        colors: [.gmPurple.opacity(0.5), .gmPink.opacity(0.3), .gmCyan.opacity(0.2)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 1
                )
        )
    }

    // MARK: - Istatistik izgarasi

    @ViewBuilder
    private func statsGrid(user: User) -> some View {
        LazyVGrid(
            columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ],
            spacing: 12
        ) {
            // Toplam oyun suresi
            statGridCard(
                icon: "clock.fill",
                label: "Toplam Oyun Suresi",
                value: totalPlayHours(games: user.gamerProfile.favoriteGames),
                color: .gmPurple
            )

            // Favori tur
            statGridCard(
                icon: user.gamerProfile.favoriteGenres.first?.iconName ?? "gamecontroller",
                label: "Favori Tur",
                value: user.gamerProfile.favoriteGenres.first?.displayName ?? "Belirsiz",
                color: .gmPink
            )

            // En cok oynanan
            statGridCard(
                icon: "flame.fill",
                label: "En Cok Oynanan",
                value: mostPlayedGame(games: user.gamerProfile.favoriteGames),
                color: .gmOrange
            )

            // Ana platform
            statGridCard(
                icon: user.gamerProfile.platforms.first?.iconName ?? "desktopcomputer",
                label: "Platform",
                value: user.gamerProfile.platforms.first?.displayName ?? "Belirsiz",
                color: .gmCyan
            )

            // Oyun tarzi
            statGridCard(
                icon: user.gamerProfile.gamingStyle.iconName,
                label: "Tarz",
                value: user.gamerProfile.gamingStyle.displayName,
                color: .gmGreen
            )

            // Yetenek seviyesi
            statGridCard(
                icon: user.gamerProfile.skillLevel.iconName,
                label: "Seviye",
                value: user.gamerProfile.skillLevel.displayName,
                color: .gmYellow
            )
        }
    }

    /// Tek istatistik izgara karti
    @ViewBuilder
    private func statGridCard(icon: String, label: String, value: String, color: Color) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            // Ikon
            Image(systemName: icon)
                .font(.title3.weight(.semibold))
                .foregroundColor(color)
                .frame(width: 36, height: 36)
                .background(color.opacity(0.15))
                .clipShape(RoundedRectangle(cornerRadius: 10))

            // Etiket
            Text(label)
                .font(.caption)
                .foregroundColor(.gmTextTertiary)
                .lineLimit(1)

            // Deger
            Text(value)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.gmTextPrimary)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .gamingCard()
    }

    // MARK: - Tur dagilimi

    @ViewBuilder
    private func genreBreakdown(profile: GamerProfile) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 6) {
                Image(systemName: "chart.pie.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.gmPurple)
                Text("Tur Dagilimi")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.gmTextPrimary)
            }

            if profile.favoriteGenres.isEmpty {
                Text("Henuz favori tur eklenmedi")
                    .font(.subheadline)
                    .foregroundColor(.gmTextTertiary)
            } else {
                VStack(spacing: 8) {
                    ForEach(profile.favoriteGenres.prefix(5), id: \.self) { genre in
                        genreBar(genre: genre, total: profile.favoriteGenres.count)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gamingCard()
    }

    /// Tur cubuk gostergesi
    @ViewBuilder
    private func genreBar(genre: GameGenre, total: Int) -> some View {
        let genreColors: [Color] = [.gmPurple, .gmPink, .gmCyan, .gmGreen, .gmOrange]
        let index = GameGenre.allCases.firstIndex(of: genre) ?? 0
        let barColor = genreColors[index % genreColors.count]
        let percentage = 1.0 / Double(total)

        HStack(spacing: 10) {
            Image(systemName: genre.iconName)
                .font(.caption.weight(.semibold))
                .foregroundColor(barColor)
                .frame(width: 20)

            Text(genre.displayName)
                .font(.caption.weight(.medium))
                .foregroundColor(.gmTextSecondary)
                .frame(width: 70, alignment: .leading)

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 3)
                        .fill(Color.gmSurface)
                        .frame(height: 6)

                    RoundedRectangle(cornerRadius: 3)
                        .fill(barColor)
                        .frame(width: geometry.size.width * percentage, height: 6)
                }
            }
            .frame(height: 6)

            Text("\(Int(percentage * 100))%")
                .font(.caption2.weight(.bold))
                .foregroundColor(barColor)
                .frame(width: 36, alignment: .trailing)
        }
    }

    // MARK: - Bagli platform bolumu

    @ViewBuilder
    private func linkedPlatformSection(
        name: String,
        icon: String,
        linkedID: String?,
        color: Color,
        stats: [(String, String, String)]
    ) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Baslik
            HStack(spacing: 8) {
                Image(systemName: icon)
                    .font(.headline.weight(.semibold))
                    .foregroundColor(color)

                Text("\(name) Istatistikleri")
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.gmTextPrimary)

                Spacer()

                // Bagli durumu
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.gmGreen)
                        .frame(width: 6, height: 6)
                    Text("Bagli")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.gmGreen)
                }
            }

            if let linkedID {
                Text(linkedID)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.gmTextTertiary)
                    .font(.system(.caption, design: .monospaced))
            }

            // Platform istatistikleri
            VStack(spacing: 8) {
                ForEach(stats, id: \.0) { stat in
                    HStack {
                        Image(systemName: stat.2)
                            .font(.caption.weight(.medium))
                            .foregroundColor(color.opacity(0.8))
                            .frame(width: 20)

                        Text(stat.0)
                            .font(.caption.weight(.medium))
                            .foregroundColor(.gmTextSecondary)

                        Spacer()

                        Text(stat.1)
                            .font(.caption.weight(.bold))
                            .foregroundColor(.gmTextPrimary)
                    }
                    .padding(.vertical, 2)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gamingCard()
    }

    // MARK: - Baglanti istegi

    @ViewBuilder
    private var connectPrompt: some View {
        VStack(spacing: 12) {
            Image(systemName: "link.badge.plus")
                .font(.largeTitle)
                .foregroundColor(.gmPurple.opacity(0.6))

            Text("Hesaplarini Bagla")
                .font(.headline.weight(.bold))
                .foregroundColor(.gmTextPrimary)

            Text("Steam veya Riot hesabini baglayarak detayli istatistiklerini gor.")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .multilineTextAlignment(.center)

            GlowButton(
                title: "Hesap Bagla",
                icon: "link",
                style: .secondary,
                size: .medium
            ) {
                // Hesap baglama ekranina yonlendir
            }
        }
        .frame(maxWidth: .infinity)
        .padding(20)
        .gamingCard()
    }

    // MARK: - Yukleme ve bos durum

    @ViewBuilder
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                .scaleEffect(1.5)
            Text("Istatistikler yukleniyor...")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
        }
    }

    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "chart.bar.xaxis")
                .font(.system(size: 48))
                .foregroundColor(.gmTextTertiary)
            Text("Istatistikler yuklenemedi")
                .font(.headline)
                .foregroundColor(.gmTextSecondary)
        }
    }

    // MARK: - Hesaplanan degerler

    /// Toplam oynama suresi
    private func totalPlayHours(games: [Game]) -> String {
        let total = games.compactMap { $0.hoursPlayed }.reduce(0, +)
        if total >= 1000 {
            return String(format: "%.1fK saat", Double(total) / 1000.0)
        }
        return "\(total) saat"
    }

    /// En cok oynanan oyun
    private func mostPlayedGame(games: [Game]) -> String {
        let sorted = games.sorted { ($0.hoursPlayed ?? 0) > ($1.hoursPlayed ?? 0) }
        return sorted.first?.name ?? "Belirsiz"
    }

    /// Ornek Steam istatistikleri
    private var steamStats: [(String, String, String)] {
        [
            ("Toplam Oyun", "247", "gamecontroller"),
            ("Toplam Saat", "3,847", "clock"),
            ("Son 2 Hafta", "42 saat", "calendar"),
            ("Basarim", "%78", "trophy")
        ]
    }

    /// Ornek Riot istatistikleri
    private var riotStats: [(String, String, String)] {
        [
            ("Rank", "Diamond 2", "trophy.fill"),
            ("Win Rate", "%54", "chart.line.uptrend.xyaxis"),
            ("Toplam Mac", "1,247", "gamecontroller"),
            ("Ana Rol", "Duelist", "flame.fill")
        ]
    }
}

// MARK: - Onizleme

#Preview("GamerStatsView") {
    GamerStatsView()
}
