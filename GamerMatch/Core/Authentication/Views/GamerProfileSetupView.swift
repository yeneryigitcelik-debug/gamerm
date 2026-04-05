import SwiftUI

// MARK: - Oyuncu profili kurulum ekrani
// Kayit sonrasi 7 adimli kurulum akisi.
// Platform secimi, favori oyunlar, turler, oyun tarzi, seviye, arama tercihi ve hesap baglama.

struct GamerProfileSetupView: View {

    // MARK: - Ortam ve durum

    @EnvironmentObject var authViewModel: AuthViewModel

    /// Mevcut adim (1-7)
    @State private var currentStep = 1

    /// Toplam adim sayisi
    private let totalSteps = 7

    // MARK: - Adim 1: Platform secimi

    @State private var selectedPlatforms: Set<GamingPlatform> = []

    // MARK: - Adim 2: Favori oyunlar

    @State private var gameSearchText = ""
    @State private var selectedGames: [Game] = []

    // MARK: - Adim 3: Oyun turleri

    @State private var selectedGenres: Set<GameGenre> = []

    // MARK: - Adim 4: Oyun tarzi

    @State private var selectedStyle: GamingStyle? = nil

    // MARK: - Adim 5: Yetenek seviyesi

    @State private var selectedSkillLevel: SkillLevel? = nil

    // MARK: - Adim 6: Ne ariyorsun

    @State private var selectedLookingFor: Set<LookingFor> = []

    // MARK: - Adim 7: Hesap baglama

    @State private var steamID = ""
    @State private var riotID = ""
    @State private var discordTag = ""

    /// Animasyon icin gradient fazi
    @State private var animateGradient = false

    // MARK: - Populer oyun listesi (arama icin)

    private let popularGames: [Game] = [
        Game(id: "valorant", name: "Valorant", coverImageURL: nil, genre: .fps, platforms: [.pc], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "lol", name: "League of Legends", coverImageURL: nil, genre: .moba, platforms: [.pc], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "cs2", name: "Counter-Strike 2", coverImageURL: nil, genre: .fps, platforms: [.pc], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "fortnite", name: "Fortnite", coverImageURL: nil, genre: .battleRoyale, platforms: [.pc, .playstation, .xbox, .mobile], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "apex", name: "Apex Legends", coverImageURL: nil, genre: .battleRoyale, platforms: [.pc, .playstation, .xbox], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "minecraft", name: "Minecraft", coverImageURL: nil, genre: .sandbox, platforms: [.pc, .playstation, .xbox, .nintendo, .mobile], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "genshin", name: "Genshin Impact", coverImageURL: nil, genre: .rpg, platforms: [.pc, .playstation, .mobile], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "elden-ring", name: "Elden Ring", coverImageURL: nil, genre: .soulslike, platforms: [.pc, .playstation, .xbox], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "cod-warzone", name: "Call of Duty: Warzone", coverImageURL: nil, genre: .fps, platforms: [.pc, .playstation, .xbox], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "overwatch2", name: "Overwatch 2", coverImageURL: nil, genre: .fps, platforms: [.pc, .playstation, .xbox], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "dota2", name: "Dota 2", coverImageURL: nil, genre: .moba, platforms: [.pc], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "pubg", name: "PUBG", coverImageURL: nil, genre: .battleRoyale, platforms: [.pc, .playstation, .xbox, .mobile], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "rocketleague", name: "Rocket League", coverImageURL: nil, genre: .sports, platforms: [.pc, .playstation, .xbox, .nintendo], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "fifa", name: "EA FC 25", coverImageURL: nil, genre: .sports, platforms: [.pc, .playstation, .xbox, .nintendo], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "wow", name: "World of Warcraft", coverImageURL: nil, genre: .mmorpg, platforms: [.pc], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "tft", name: "Teamfight Tactics", coverImageURL: nil, genre: .strategy, platforms: [.pc, .mobile], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "zelda-totk", name: "Zelda: Tears of the Kingdom", coverImageURL: nil, genre: .rpg, platforms: [.nintendo], hoursPlayed: nil, rank: nil, isFavorite: true),
        Game(id: "deadlock", name: "Deadlock", coverImageURL: nil, genre: .moba, platforms: [.pc], hoursPlayed: nil, rank: nil, isFavorite: true),
    ]

    /// Arama metnine gore filtrelenmis oyunlar
    private var filteredGames: [Game] {
        if gameSearchText.isEmpty {
            return popularGames
        }
        return popularGames.filter {
            $0.name.localizedCaseInsensitiveContains(gameSearchText)
        }
    }

    /// Mevcut adimin ilerleme yuzdesi
    private var progress: CGFloat {
        CGFloat(currentStep) / CGFloat(totalSteps)
    }

    /// Ileri butonunun aktif olup olmadigini kontrol eder
    private var canProceed: Bool {
        switch currentStep {
        case 1: return !selectedPlatforms.isEmpty
        case 2: return selectedGames.count >= AppConstants.Profile.minFavoriteGames
        case 3: return !selectedGenres.isEmpty
        case 4: return selectedStyle != nil
        case 5: return selectedSkillLevel != nil
        case 6: return !selectedLookingFor.isEmpty
        case 7: return true // Hesap baglama opsiyonel
        default: return false
        }
    }

    // MARK: - Govde

    var body: some View {
        ZStack {
            // Arka plan
            backgroundView

            VStack(spacing: 0) {
                // Ilerleme cubugu
                progressBar
                    .padding(.top, 8)
                    .padding(.horizontal, 24)

                // Adim icerigi
                TabView(selection: $currentStep) {
                    platformStep.tag(1)
                    favoriteGamesStep.tag(2)
                    genresStep.tag(3)
                    gamingStyleStep.tag(4)
                    skillLevelStep.tag(5)
                    lookingForStep.tag(6)
                    accountLinkingStep.tag(7)
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentStep)

                // Navigasyon butonlari
                navigationButtons
                    .padding(.horizontal, 24)
                    .padding(.bottom, 32)
            }

            // Yukleme katmani
            if authViewModel.isLoading {
                loadingOverlay
            }
        }
        .alert("common.error", isPresented: $authViewModel.showError) {
            Button("common.ok", role: .cancel) {}
        } message: {
            Text(authViewModel.errorMessage ?? String(localized: "common.unknownError"))
        }
    }

    // MARK: - Arka plan

    private var backgroundView: some View {
        ZStack {
            Color.gmDarkBg
                .ignoresSafeArea()

            Circle()
                .fill(Color.gmPurple.opacity(0.1))
                .frame(width: 300, height: 300)
                .blur(radius: 80)
                .offset(x: animateGradient ? 40 : -40, y: -200)

            Circle()
                .fill(Color.gmCyan.opacity(0.08))
                .frame(width: 220, height: 220)
                .blur(radius: 60)
                .offset(x: animateGradient ? -50 : 50, y: 250)
        }
        .onAppear {
            withAnimation(.easeInOut(duration: 4).repeatForever(autoreverses: true)) {
                animateGradient.toggle()
            }
        }
    }

    // MARK: - Ilerleme cubugu

    private var progressBar: some View {
        VStack(spacing: 8) {
            HStack {
                Text(String(format: String(localized: "setup.step"), currentStep, totalSteps))
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmTextSecondary)

                Spacer()

                Text("\(Int(progress * 100))%")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.gmPurple)
            }

            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    // Arka plan cubugu
                    Capsule()
                        .fill(Color.gmSurface)
                        .frame(height: 6)

                    // Ilerleme cubugu
                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [.gmPurple, .gmPink, .gmCyan],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * progress, height: 6)
                        .animation(.spring(response: 0.4), value: progress)
                        .shadow(color: .gmPurple.opacity(0.5), radius: 4, x: 0, y: 0)
                }
            }
            .frame(height: 6)
        }
    }

    // MARK: - Adim 1: Platform secimi

    private var platformStep: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                stepHeader(
                    icon: "gamecontroller.fill",
                    title: String(localized: "setup.platforms.title"),
                    subtitle: String(localized: "setup.platforms.subtitle")
                )

                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 14) {
                    ForEach(GamingPlatform.allCases, id: \.self) { platform in
                        platformCard(platform)
                    }
                }
                .padding(.horizontal, 24)
            }
            .padding(.top, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    /// Platform secim karti
    private func platformCard(_ platform: GamingPlatform) -> some View {
        let isSelected = selectedPlatforms.contains(platform)

        return Button {
            withAnimation(.spring(response: 0.3)) {
                if isSelected {
                    selectedPlatforms.remove(platform)
                } else {
                    selectedPlatforms.insert(platform)
                }
            }
        } label: {
            VStack(spacing: 10) {
                Image(systemName: platform.iconName)
                    .font(.system(size: 28))
                    .foregroundColor(isSelected ? .white : .gmTextSecondary)

                Text(platform.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(isSelected ? .white : .gmTextSecondary)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 90)
            .background(
                isSelected
                    ? AnyShapeStyle(
                        LinearGradient(
                            colors: [Color.gmPurple.opacity(0.4), Color.gmPink.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    : AnyShapeStyle(Color.gmSurface)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isSelected ? Color.gmPurple : Color.gmBorder,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .shadow(
                color: isSelected ? Color.gmPurple.opacity(0.3) : .clear,
                radius: 8,
                x: 0,
                y: 0
            )
        }
    }

    // MARK: - Adim 2: Favori oyunlar

    private var favoriteGamesStep: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 20) {
                stepHeader(
                    icon: "star.fill",
                    title: String(localized: "setup.games.title"),
                    subtitle: String(format: String(localized: "setup.games.rangeSubtitle"), AppConstants.Profile.minFavoriteGames, AppConstants.Profile.maxFavoriteGames)
                )

                // Secim sayaci
                HStack {
                    Text(String(format: String(localized: "setup.games.selectedCount"), selectedGames.count, AppConstants.Profile.maxFavoriteGames))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(
                            selectedGames.count >= AppConstants.Profile.minFavoriteGames
                                ? .gmGreen : .gmTextTertiary
                        )
                    Spacer()
                }
                .padding(.horizontal, 24)

                // Arama alani
                HStack(spacing: 10) {
                    Image(systemName: "magnifyingglass")
                        .font(.system(size: 16))
                        .foregroundColor(.gmTextTertiary)

                    TextField(
                        "",
                        text: $gameSearchText,
                        prompt: Text("setup.games.search").foregroundColor(.gmTextTertiary)
                    )
                    .foregroundColor(.gmTextPrimary)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                    if !gameSearchText.isEmpty {
                        Button {
                            gameSearchText = ""
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.gmTextTertiary)
                        }
                    }
                }
                .padding(.horizontal, 14)
                .frame(height: 44)
                .background(Color.gmSurface)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gmBorder, lineWidth: 1)
                )
                .padding(.horizontal, 24)

                // Secilen oyunlar
                if !selectedGames.isEmpty {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(selectedGames) { game in
                                selectedGameChip(game)
                            }
                        }
                        .padding(.horizontal, 24)
                    }
                }

                // Oyun listesi
                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 10) {
                    ForEach(filteredGames) { game in
                        gameCard(game)
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
                    .frame(height: 80)
            }
            .padding(.top, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    /// Oyun secim karti
    private func gameCard(_ game: Game) -> some View {
        let isSelected = selectedGames.contains(where: { $0.id == game.id })

        return Button {
            withAnimation(.spring(response: 0.3)) {
                if isSelected {
                    selectedGames.removeAll { $0.id == game.id }
                } else if selectedGames.count < AppConstants.Profile.maxFavoriteGames {
                    selectedGames.append(game)
                }
            }
        } label: {
            HStack(spacing: 10) {
                Image(systemName: game.genre.iconName)
                    .font(.system(size: 18))
                    .foregroundColor(isSelected ? .gmPurple : .gmTextTertiary)
                    .frame(width: 28)

                Text(game.name)
                    .font(.subheadline.weight(.medium))
                    .foregroundColor(isSelected ? .white : .gmTextSecondary)
                    .lineLimit(1)

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.gmGreen)
                }
            }
            .padding(.horizontal, 12)
            .frame(height: 48)
            .background(isSelected ? Color.gmPurple.opacity(0.15) : Color.gmSurface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .stroke(
                        isSelected ? Color.gmPurple.opacity(0.5) : Color.gmBorder,
                        lineWidth: 1
                    )
            )
        }
        .disabled(!isSelected && selectedGames.count >= AppConstants.Profile.maxFavoriteGames)
        .opacity(!isSelected && selectedGames.count >= AppConstants.Profile.maxFavoriteGames ? 0.5 : 1)
    }

    /// Secilen oyun cipi
    private func selectedGameChip(_ game: Game) -> some View {
        HStack(spacing: 6) {
            Text(game.name)
                .font(.caption.weight(.semibold))
                .foregroundColor(.white)

            Button {
                withAnimation(.spring(response: 0.3)) {
                    selectedGames.removeAll { $0.id == game.id }
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 14))
                    .foregroundColor(.white.opacity(0.7))
            }
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.gmPurple.opacity(0.4))
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .stroke(Color.gmPurple, lineWidth: 1)
        )
    }

    // MARK: - Adim 3: Oyun turleri

    private var genresStep: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                stepHeader(
                    icon: "square.grid.3x3.fill",
                    title: String(localized: "setup.genres.title"),
                    subtitle: String(localized: "setup.genres.subtitle")
                )

                // Turler wrapping grid
                FlowLayout(spacing: 10) {
                    ForEach(GameGenre.allCases, id: \.self) { genre in
                        genreChip(genre)
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
                    .frame(height: 80)
            }
            .padding(.top, 24)
        }
    }

    /// Tur secim cipi
    private func genreChip(_ genre: GameGenre) -> some View {
        let isSelected = selectedGenres.contains(genre)

        return Button {
            withAnimation(.spring(response: 0.3)) {
                if isSelected {
                    selectedGenres.remove(genre)
                } else {
                    selectedGenres.insert(genre)
                }
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: genre.iconName)
                    .font(.system(size: 14))

                Text(genre.displayName)
                    .font(.subheadline.weight(.medium))
            }
            .foregroundColor(isSelected ? .white : .gmTextSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isSelected ? Color.gmPurple.opacity(0.35) : Color.gmSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.gmPurple : Color.gmBorder, lineWidth: 1)
            )
            .shadow(
                color: isSelected ? Color.gmPurple.opacity(0.2) : .clear,
                radius: 4,
                x: 0,
                y: 0
            )
        }
    }

    // MARK: - Adim 4: Oyun tarzi

    private var gamingStyleStep: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                stepHeader(
                    icon: "bolt.fill",
                    title: String(localized: "setup.style.title"),
                    subtitle: String(localized: "setup.style.subtitle")
                )

                VStack(spacing: 12) {
                    ForEach(GamingStyle.allCases, id: \.self) { style in
                        styleCard(style)
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
                    .frame(height: 80)
            }
            .padding(.top, 24)
        }
    }

    /// Oyun tarzi karti
    private func styleCard(_ style: GamingStyle) -> some View {
        let isSelected = selectedStyle == style

        return Button {
            withAnimation(.spring(response: 0.3)) {
                selectedStyle = style
            }
        } label: {
            HStack(spacing: 14) {
                // Ikon
                ZStack {
                    Circle()
                        .fill(isSelected ? Color.gmPurple.opacity(0.3) : Color.gmSurface)
                        .frame(width: 48, height: 48)

                    Image(systemName: style.iconName)
                        .font(.system(size: 20))
                        .foregroundColor(isSelected ? .gmPurple : .gmTextSecondary)
                }

                // Baslik ve aciklama
                VStack(alignment: .leading, spacing: 4) {
                    Text(style.displayName)
                        .font(.body.weight(.semibold))
                        .foregroundColor(isSelected ? .white : .gmTextPrimary)

                    Text(styleDescription(for: style))
                        .font(.caption)
                        .foregroundColor(.gmTextTertiary)
                        .lineLimit(2)
                }

                Spacer()

                // Secim gostergesi
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 22))
                        .foregroundColor(.gmPurple)
                }
            }
            .padding(14)
            .background(isSelected ? Color.gmPurple.opacity(0.1) : Color.gmCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isSelected ? Color.gmPurple : Color.gmBorder,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
    }

    /// Oyun tarzi aciklamasi
    private func styleDescription(for style: GamingStyle) -> String {
        switch style {
        case .competitive:
            return String(localized: "setup.style.competitive.desc")
        case .casual:
            return String(localized: "setup.style.casual.desc")
        case .mixed:
            return String(localized: "setup.style.mixed.desc")
        case .contentCreator:
            return String(localized: "setup.style.contentCreator.desc")
        case .speedrunner:
            return String(localized: "setup.style.speedrunner.desc")
        case .collector:
            return String(localized: "setup.style.collector.desc")
        }
    }

    // MARK: - Adim 5: Yetenek seviyesi

    private var skillLevelStep: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                stepHeader(
                    icon: "chart.bar.fill",
                    title: String(localized: "setup.skill.title"),
                    subtitle: String(localized: "setup.skill.subtitle")
                )

                VStack(spacing: 12) {
                    ForEach(SkillLevel.allCases, id: \.self) { level in
                        skillLevelCard(level)
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
                    .frame(height: 80)
            }
            .padding(.top, 24)
        }
    }

    /// Yetenek seviyesi karti
    private func skillLevelCard(_ level: SkillLevel) -> some View {
        let isSelected = selectedSkillLevel == level

        return Button {
            withAnimation(.spring(response: 0.3)) {
                selectedSkillLevel = level
            }
        } label: {
            HStack(spacing: 14) {
                // Yildiz gostergesi
                HStack(spacing: 3) {
                    ForEach(0..<5, id: \.self) { index in
                        Image(systemName: index <= level.numericValue ? "star.fill" : "star")
                            .font(.system(size: 12))
                            .foregroundColor(
                                index <= level.numericValue
                                    ? (isSelected ? .gmPurple : .gmYellow)
                                    : .gmBorder
                            )
                    }
                }
                .frame(width: 80)

                VStack(alignment: .leading, spacing: 2) {
                    Text(level.displayName)
                        .font(.body.weight(.semibold))
                        .foregroundColor(isSelected ? .white : .gmTextPrimary)

                    Text(skillDescription(for: level))
                        .font(.caption)
                        .foregroundColor(.gmTextTertiary)
                        .lineLimit(1)
                }

                Spacer()

                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 20))
                        .foregroundColor(.gmPurple)
                }
            }
            .padding(14)
            .background(isSelected ? Color.gmPurple.opacity(0.1) : Color.gmCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isSelected ? Color.gmPurple : Color.gmBorder,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
        }
    }

    /// Yetenek seviyesi aciklamasi
    private func skillDescription(for level: SkillLevel) -> String {
        switch level {
        case .noob:
            return String(localized: "setup.skill.noob.desc")
        case .casual:
            return String(localized: "setup.skill.casual.desc")
        case .average:
            return String(localized: "setup.skill.average.desc")
        case .aboveAverage:
            return String(localized: "setup.skill.aboveAverage.desc")
        case .pro:
            return String(localized: "setup.skill.pro.desc")
        case .esports:
            return String(localized: "setup.skill.esports.desc")
        }
    }

    // MARK: - Adim 6: Ne ariyorsun

    private var lookingForStep: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                stepHeader(
                    icon: "magnifyingglass.circle.fill",
                    title: String(localized: "setup.lookingFor.title"),
                    subtitle: String(localized: "setup.lookingFor.subtitle")
                )

                LazyVGrid(columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ], spacing: 12) {
                    ForEach(LookingFor.allCases, id: \.self) { item in
                        lookingForCard(item)
                    }
                }
                .padding(.horizontal, 24)

                Spacer()
                    .frame(height: 80)
            }
            .padding(.top, 24)
        }
    }

    /// Ne ariyorsun karti
    private func lookingForCard(_ item: LookingFor) -> some View {
        let isSelected = selectedLookingFor.contains(item)

        return Button {
            withAnimation(.spring(response: 0.3)) {
                if isSelected {
                    selectedLookingFor.remove(item)
                } else {
                    selectedLookingFor.insert(item)
                }
            }
        } label: {
            VStack(spacing: 10) {
                Image(systemName: item.iconName)
                    .font(.system(size: 26))
                    .foregroundColor(isSelected ? .white : .gmTextSecondary)

                Text(item.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(isSelected ? .white : .gmTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 90)
            .background(
                isSelected
                    ? AnyShapeStyle(
                        LinearGradient(
                            colors: [Color.gmPurple.opacity(0.4), Color.gmPink.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    : AnyShapeStyle(Color.gmSurface)
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(
                        isSelected ? Color.gmPurple : Color.gmBorder,
                        lineWidth: isSelected ? 2 : 1
                    )
            )
            .shadow(
                color: isSelected ? Color.gmPurple.opacity(0.25) : .clear,
                radius: 6,
                x: 0,
                y: 0
            )
        }
    }

    // MARK: - Adim 7: Hesap baglama

    private var accountLinkingStep: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                stepHeader(
                    icon: "link.circle.fill",
                    title: String(localized: "setup.linking.title"),
                    subtitle: String(localized: "setup.linking.subtitle")
                )

                VStack(spacing: 14) {
                    accountLinkField(
                        icon: "gamecontroller.fill",
                        platformName: "Steam ID",
                        placeholder: String(localized: "setup.linking.steam.placeholder"),
                        text: $steamID
                    )

                    accountLinkField(
                        icon: "shield.fill",
                        platformName: "Riot ID",
                        placeholder: String(localized: "setup.linking.riot.placeholder"),
                        text: $riotID
                    )

                    accountLinkField(
                        icon: "bubble.left.fill",
                        platformName: "Discord",
                        placeholder: String(localized: "setup.linking.discord.placeholder"),
                        text: $discordTag
                    )
                }
                .padding(.horizontal, 24)

                // Opsiyonel bilgi notu
                HStack(spacing: 8) {
                    Image(systemName: "info.circle.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.gmCyan)

                    Text("setup.linking.optionalNote")
                        .font(.caption)
                        .foregroundColor(.gmTextTertiary)
                }
                .padding(.horizontal, 28)
                .padding(.top, 8)

                Spacer()
                    .frame(height: 80)
            }
            .padding(.top, 24)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    /// Hesap baglama alani
    private func accountLinkField(
        icon: String,
        platformName: String,
        placeholder: String,
        text: Binding<String>
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(platformName)
                .font(.caption.weight(.semibold))
                .foregroundColor(.gmTextSecondary)
                .padding(.leading, 4)

            HStack(spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundColor(.gmCyan)
                    .frame(width: 20)

                TextField(
                    "",
                    text: text,
                    prompt: Text(placeholder).foregroundColor(.gmTextTertiary)
                )
                .foregroundColor(.gmTextPrimary)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
            }
            .padding(.horizontal, 16)
            .frame(height: 48)
            .background(Color.gmSurface)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gmBorder, lineWidth: 1)
            )
        }
    }

    // MARK: - Navigasyon butonlari

    private var navigationButtons: some View {
        HStack(spacing: 14) {
            // Geri butonu
            if currentStep > 1 {
                GlowButton(
                    title: String(localized: "common.back"),
                    icon: "chevron.left",
                    style: .secondary,
                    size: .medium
                ) {
                    withAnimation(.spring(response: 0.35)) {
                        currentStep -= 1
                    }
                }
            }

            // Ileri / Tamamla butonu
            if currentStep == totalSteps {
                GlowButton(
                    title: String(localized: "setup.complete"),
                    icon: "checkmark.circle.fill",
                    style: .primary,
                    size: .large,
                    isLoading: authViewModel.isLoading
                ) {
                    completeSetup()
                }
            } else {
                GlowButton(
                    title: String(localized: "common.next"),
                    icon: "chevron.right",
                    style: .primary,
                    size: .medium
                ) {
                    withAnimation(.spring(response: 0.35)) {
                        currentStep += 1
                    }
                }
                .opacity(canProceed ? 1.0 : 0.5)
                .disabled(!canProceed)
            }
        }
    }

    // MARK: - Adim baslik yardimcisi

    private func stepHeader(icon: String, title: String, subtitle: String) -> some View {
        VStack(spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 36))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple, .gmCyan],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .neonGlow(color: .gmPurple, radius: 12)

            Text(title)
                .font(.title2.weight(.bold))
                .foregroundColor(.gmTextPrimary)

            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 24)
        }
    }

    // MARK: - Yukleme katmani

    private var loadingOverlay: some View {
        ZStack {
            Color.black.opacity(0.5)
                .ignoresSafeArea()

            VStack(spacing: 16) {
                ProgressView()
                    .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                    .scaleEffect(1.5)

                Text("setup.creatingProfile")
                    .font(.subheadline)
                    .foregroundColor(.gmTextSecondary)
            }
            .padding(32)
            .background(Color.gmCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .overlay(
                RoundedRectangle(cornerRadius: 20)
                    .stroke(Color.gmBorder, lineWidth: 1)
            )
        }
    }

    // MARK: - Kurulumu tamamla

    private func completeSetup() {
        guard let style = selectedStyle, let skill = selectedSkillLevel else { return }

        let gamerProfile = GamerProfile(
            favoriteGames: selectedGames,
            platforms: Array(selectedPlatforms),
            gamingStyle: style,
            skillLevel: skill,
            playSchedule: PlaySchedule(
                preferredDays: [.friday, .saturday, .sunday],
                preferredTimeSlot: .evening,
                timezone: TimeZone.current.identifier
            ),
            steamID: steamID.isEmpty ? nil : steamID,
            riotID: riotID.isEmpty ? nil : riotID,
            xboxGamertag: nil,
            psnID: nil,
            nintendoFC: nil,
            discordTag: discordTag.isEmpty ? nil : discordTag,
            twitchUsername: nil,
            favoriteGenres: Array(selectedGenres),
            weeklyPlayHours: HoursRange(min: 5, max: 20),
            lookingFor: Array(selectedLookingFor),
            personalityTraits: []
        )

        Task {
            await authViewModel.completeOnboarding(with: gamerProfile)
        }
    }
}

// FlowLayout GameBadgeView.swift dosyasinda tanimli — ortak kullanilir

// MARK: - Onizleme

#Preview {
    GamerProfileSetupView()
        .environmentObject(AuthViewModel())
}
