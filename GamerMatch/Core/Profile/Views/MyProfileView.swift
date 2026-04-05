import SwiftUI

// MARK: - Kullanici profil ekrani
// Mevcut kullanicinin tum profil bilgilerini, oyuncu istatistiklerini ve seviye bilgisini gosterir.
// Koyu oyun temasinda tasarlanmis, neon vurgulara sahip ScrollView yapisi.

struct MyProfileView: View {

    // MARK: - Durum yonetimi

    @StateObject private var viewModel = ProfileViewModel()
    @State private var showEditProfile = false
    @State private var showSettings = false
    @State private var showGamerStats = false
    @State private var showGameLibrary = false

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                if viewModel.isLoading && viewModel.user == nil {
                    loadingView
                } else if let user = viewModel.user {
                    profileContent(user: user)
                } else {
                    emptyStateView
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarContent }
            .sheet(isPresented: $showEditProfile) {
                EditProfileView(viewModel: viewModel)
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(viewModel: viewModel)
            }
            .fullScreenCover(isPresented: $viewModel.showLevelUp) {
                levelUpOverlay
            }
            .alert("common.error", isPresented: $viewModel.showError) {
                Button("common.ok", role: .cancel) {}
            } message: {
                Text(viewModel.errorMessage ?? String(localized: "common.unknownError"))
            }
            .task {
                await viewModel.loadProfile()
            }
        }
    }

    // MARK: - Profil icerigi

    @ViewBuilder
    private func profileContent(user: User) -> some View {
        ScrollView(.vertical, showsIndicators: false) {
            VStack(spacing: 24) {

                // Profil fotografı ve temel bilgiler
                profileHeader(user: user)

                // XP ilerleme cubugu
                xpProgressSection(user: user)

                // Istatistik kartlari
                statsRow(user: user)

                // Hakkimda
                if user.bio.isNotEmpty {
                    aboutSection(bio: user.bio)
                }

                // Oyunlarim
                if !user.gamerProfile.favoriteGames.isEmpty {
                    gamesSection(games: user.gamerProfile.favoriteGames)
                }

                // Platformlarim
                if !user.gamerProfile.platforms.isEmpty {
                    platformsSection(platforms: user.gamerProfile.platforms)
                }

                // Oyun tarzim
                gamingStyleSection(profile: user.gamerProfile)

                // Kisilik ozellikleri
                if !user.gamerProfile.personalityTraits.isEmpty {
                    personalitySection(traits: user.gamerProfile.personalityTraits)
                }

                // Bagli hesaplar
                linkedAccountsSection(profile: user.gamerProfile)

                // Aksiyonlar
                actionButtons

                Spacer(minLength: 32)
            }
            .padding(.horizontal, 16)
            .padding(.top, 8)
        }
        .refreshable {
            await viewModel.loadProfile()
        }
    }

    // MARK: - Profil baslik alani

    @ViewBuilder
    private func profileHeader(user: User) -> some View {
        VStack(spacing: 12) {
            // Profil fotografı
            ZStack(alignment: .bottomTrailing) {
                AvatarView(
                    imageURL: user.photos.first,
                    size: 120,
                    isOnline: user.lastActive.isOnline,
                    level: user.level
                )

                // Duzenle butonu
                Button {
                    showEditProfile = true
                } label: {
                    Image(systemName: "pencil.circle.fill")
                        .font(.system(size: 28))
                        .foregroundStyle(.white, Color.gmPurple)
                        .background(Circle().fill(Color.gmDarkBg).frame(width: 24, height: 24))
                }
                .offset(x: 4, y: 4)
            }

            // Gorunen ad
            Text(user.displayName)
                .font(.title.weight(.bold))
                .foregroundColor(.gmTextPrimary)

            // Gamer tag ve dogrulama rozeti
            HStack(spacing: 6) {
                Text("@\(user.gamerTag)")
                    .font(.system(.subheadline, design: .monospaced))
                    .foregroundColor(.gmTextSecondary)

                if user.isVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .font(.subheadline)
                        .foregroundColor(.gmCyan)
                }
            }

            // Seviye unvani rozeti
            Text(viewModel.levelTitle)
                .font(.caption.weight(.bold))
                .foregroundColor(.gmPurple)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Color.gmPurple.opacity(0.15))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(Color.gmPurple.opacity(0.4), lineWidth: 1)
                )
        }
        .padding(.top, 8)
    }

    // MARK: - XP ilerleme bolumu

    @ViewBuilder
    private func xpProgressSection(user: User) -> some View {
        VStack(spacing: 8) {
            HStack {
                Text(String(format: String(localized: "profile.level"), user.level))
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.gmTextPrimary)

                Spacer()

                Text(String(format: String(localized: "profile.xp"), user.xpPoints))
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(.gmPurple)
            }

            // XP ilerleme cubugu
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Arka plan
                    RoundedRectangle(cornerRadius: 6)
                        .fill(Color.gmSurface)
                        .frame(height: 12)

                    // Ilerleme
                    RoundedRectangle(cornerRadius: 6)
                        .fill(
                            LinearGradient(
                                colors: [.gmPurple, .gmPink],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(
                            width: geometry.size.width * viewModel.levelProgress,
                            height: 12
                        )
                        .neonGlow(color: .gmPurple, radius: 6)
                        .animation(.easeInOut(duration: 0.5), value: viewModel.levelProgress)
                }
            }
            .frame(height: 12)

            // Sonraki seviye bilgisi
            let nextTier = AppConstants.Level.titles.first { $0.level > user.level }
            if let nextTier {
                Text(String(format: String(localized: "profile.nextLevel"), nextTier.title, nextTier.xp))
                    .font(.caption)
                    .foregroundColor(.gmTextTertiary)
            }
        }
        .padding(16)
        .gamingCard()
    }

    // MARK: - Istatistik satiri

    @ViewBuilder
    private func statsRow(user: User) -> some View {
        HStack(spacing: 12) {
            statCard(value: "42", label: String(localized: "profile.stats.matches"), icon: "heart.fill", color: .gmPink)
            statCard(
                value: "\(user.gamerProfile.favoriteGames.count)",
                label: String(localized: "profile.stats.games"),
                icon: "gamecontroller.fill",
                color: .gmCyan
            )
            statCard(
                value: String(format: String(localized: "profile.stats.levelValue"), user.level),
                label: String(localized: "profile.stats.level"),
                icon: "star.fill",
                color: .gmYellow
            )
        }
    }

    /// Tek istatistik karti
    @ViewBuilder
    private func statCard(value: String, label: String, icon: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title3)
                .foregroundColor(color)

            Text(value)
                .font(.headline.weight(.bold))
                .foregroundColor(.gmTextPrimary)

            Text(label)
                .font(.caption)
                .foregroundColor(.gmTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .gamingCard()
    }

    // MARK: - Hakkimda bolumu

    @ViewBuilder
    private func aboutSection(bio: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: String(localized: "profile.about"), icon: "person.text.rectangle")

            Text(bio)
                .font(.body)
                .foregroundColor(.gmTextSecondary)
                .lineSpacing(4)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gamingCard()
    }

    // MARK: - Oyunlarim bolumu

    @ViewBuilder
    private func gamesSection(games: [Game]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                sectionHeader(title: String(localized: "profile.myGames"), icon: "gamecontroller.fill")

                Spacer()

                Button {
                    showGameLibrary = true
                } label: {
                    Text("common.seeAll")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.gmPurple)
                }
            }

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    ForEach(games) { game in
                        GameBadgeView(game: game)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gamingCard()
        .sheet(isPresented: $showGameLibrary) {
            GameLibraryView()
        }
    }

    // MARK: - Platformlarim bolumu

    @ViewBuilder
    private func platformsSection(platforms: [GamingPlatform]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: String(localized: "profile.myPlatforms"), icon: "desktopcomputer")

            HStack(spacing: 12) {
                ForEach(platforms, id: \.self) { platform in
                    PlatformIconView(platform: platform)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gamingCard()
    }

    // MARK: - Oyun tarzi bolumu

    @ViewBuilder
    private func gamingStyleSection(profile: GamerProfile) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: String(localized: "profile.playstyle"), icon: "flame.fill")

            HStack(spacing: 10) {
                // Oyun tarzi rozeti
                HStack(spacing: 5) {
                    Image(systemName: profile.gamingStyle.iconName)
                        .font(.system(size: 12, weight: .bold))
                    Text(profile.gamingStyle.displayName)
                        .font(.caption.weight(.bold))
                }
                .foregroundColor(.gmOrange)
                .padding(.horizontal, 10)
                .padding(.vertical, 6)
                .background(Color.gmOrange.opacity(0.15))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(Color.gmOrange.opacity(0.3), lineWidth: 1)
                )

                // Yetenek seviyesi rozeti
                RankBadgeView(skillLevel: profile.skillLevel)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gamingCard()
    }

    // MARK: - Kisilik ozellikleri bolumu

    @ViewBuilder
    private func personalitySection(traits: [GamerTrait]) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: String(localized: "profile.personality"), icon: "sparkles")

            FlowLayout(spacing: 8) {
                ForEach(traits, id: \.self) { trait in
                    traitChip(trait: trait)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gamingCard()
    }

    /// Kisilik ozelligi chip gorunumu
    @ViewBuilder
    private func traitChip(trait: GamerTrait) -> some View {
        HStack(spacing: 4) {
            Image(systemName: trait.iconName)
                .font(.system(size: 10, weight: .semibold))
            Text(trait.displayName)
                .font(.caption2.weight(.semibold))
        }
        .foregroundColor(.gmCyan)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(Color.gmCyan.opacity(0.1))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .strokeBorder(Color.gmCyan.opacity(0.3), lineWidth: 0.5)
        )
    }

    // MARK: - Bagli hesaplar bolumu

    @ViewBuilder
    private func linkedAccountsSection(profile: GamerProfile) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            sectionHeader(title: String(localized: "profile.linkedAccounts"), icon: "link")

            VStack(spacing: 8) {
                linkedAccountRow(
                    name: "Steam",
                    icon: "gamecontroller",
                    linkedID: profile.steamID
                )
                linkedAccountRow(
                    name: "Riot Games",
                    icon: "shield.fill",
                    linkedID: profile.riotID
                )
                linkedAccountRow(
                    name: "Discord",
                    icon: "bubble.left.fill",
                    linkedID: profile.discordTag
                )
                linkedAccountRow(
                    name: "PlayStation",
                    icon: "logo.playstation",
                    linkedID: profile.psnID
                )
                linkedAccountRow(
                    name: "Xbox",
                    icon: "logo.xbox",
                    linkedID: profile.xboxGamertag
                )
                linkedAccountRow(
                    name: "Twitch",
                    icon: "video.fill",
                    linkedID: profile.twitchUsername
                )
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .gamingCard()
    }

    /// Bagli hesap satir gorunumu
    @ViewBuilder
    private func linkedAccountRow(name: String, icon: String, linkedID: String?) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.body.weight(.medium))
                .foregroundColor(linkedID != nil ? .gmGreen : .gmTextTertiary)
                .frame(width: 24)

            Text(name)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.gmTextPrimary)

            Spacer()

            if let linkedID {
                Text(linkedID)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.gmGreen)
                    .lineLimit(1)
            } else {
                Text("profile.notLinked")
                    .font(.caption)
                    .foregroundColor(.gmTextTertiary)
            }
        }
        .padding(.vertical, 4)
    }

    // MARK: - Aksiyon butonlari

    @ViewBuilder
    private var actionButtons: some View {
        VStack(spacing: 12) {
            GlowButton(
                title: String(localized: "profile.edit"),
                icon: "pencil",
                style: .primary,
                size: .large
            ) {
                showEditProfile = true
            }

            GlowButton(
                title: String(localized: "profile.gameStats"),
                icon: "chart.bar.fill",
                style: .secondary,
                size: .medium
            ) {
                showGamerStats = true
            }
        }
        .sheet(isPresented: $showGamerStats) {
            GamerStatsView()
        }
    }

    // MARK: - Yukleme gorunumu

    @ViewBuilder
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                .scaleEffect(1.5)
            Text("loading.profile")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
        }
    }

    // MARK: - Bos durum gorunumu

    @ViewBuilder
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "person.crop.circle.badge.exclamationmark")
                .font(.system(size: 48))
                .foregroundColor(.gmTextTertiary)
            Text("profile.notFound")
                .font(.headline)
                .foregroundColor(.gmTextSecondary)
            GlowButton(title: String(localized: "common.retry"), icon: "arrow.clockwise", style: .secondary, size: .medium) {
                Task { await viewModel.loadProfile() }
            }
        }
    }

    // MARK: - Seviye atlama ekrani

    @ViewBuilder
    private var levelUpOverlay: some View {
        ZStack {
            Color.black.opacity(0.85).ignoresSafeArea()

            VStack(spacing: 24) {
                Image(systemName: "star.circle.fill")
                    .font(.system(size: 80))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.gmYellow, .gmOrange],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
                    .neonGlow(color: .gmYellow, radius: 20)

                Text("profile.levelUp.title")
                    .font(.title.weight(.black))
                    .foregroundColor(.gmTextPrimary)

                Text(String(format: String(localized: "profile.level"), viewModel.newLevel))
                    .font(.largeTitle.weight(.heavy))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.gmPurple, .gmPink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )

                Text(AppConstants.Level.title(for: viewModel.newLevel))
                    .font(.title2.weight(.bold))
                    .foregroundColor(.gmCyan)

                GlowButton(title: String(localized: "profile.levelUp.awesome"), icon: "hand.thumbsup.fill", style: .primary, size: .large) {
                    viewModel.showLevelUp = false
                }
                .padding(.top, 16)
            }
            .padding(32)
        }
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarContent: some ToolbarContent {
        ToolbarItem(placement: .principal) {
            Text("profile.myProfile")
                .font(.headline.weight(.bold))
                .foregroundColor(.gmTextPrimary)
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gearshape.fill")
                    .font(.body.weight(.medium))
                    .foregroundColor(.gmTextSecondary)
            }
        }
    }

    // MARK: - Yardimci gorunumler

    /// Bolum basligi
    @ViewBuilder
    private func sectionHeader(title: String, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.gmPurple)
            Text(title)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.gmTextPrimary)
        }
    }
}

// PlatformIconView Shared/Components/PlatformIconView.swift dosyasinda tanimli

// MARK: - Onizleme

#Preview("MyProfileView") {
    MyProfileView()
}
