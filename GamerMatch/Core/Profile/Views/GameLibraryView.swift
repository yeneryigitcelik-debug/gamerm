import SwiftUI

// MARK: - Oyun kutuphanesi ekrani
// Kullanicinin oyun koleksiyonunu izgarada gosterir.
// Siralama, filtreleme, favori yonetimi ve oyun ekleme islemlerini kapsar.

struct GameLibraryView: View {

    // MARK: - Durum yonetimi

    @StateObject private var viewModel = ProfileViewModel()
    @Environment(\.dismiss) private var dismiss

    // MARK: - Filtre ve siralama durumlari

    @State private var searchText = ""
    @State private var selectedSort: SortOption = .name
    @State private var selectedPlatformFilter: GamingPlatform?
    @State private var selectedGenreFilter: GameGenre?
    @State private var showAddGame = false
    @State private var selectedGame: Game?
    @State private var showGameDetail = false

    // MARK: - Siralama secenekleri

    enum SortOption: String, CaseIterable {
        case name
        case hours
        case recent

        var icon: String {
            switch self {
            case .name: return "textformat.abc"
            case .hours: return "clock"
            case .recent: return "calendar"
            }
        }

        var displayName: String {
            switch self {
            case .name: return String(localized: "library.sort.name")
            case .hours: return String(localized: "library.sort.hours")
            case .recent: return String(localized: "library.sort.recent")
            }
        }
    }

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Arama cubugu
                    searchBar

                    // Filtre ve siralama
                    filterBar

                    // Oyun izgarasi
                    if filteredGames.isEmpty {
                        emptyState
                    } else {
                        gameGrid
                    }
                }
            }
            .navigationTitle("library.myLibrary")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { toolbarItems }
            .sheet(isPresented: $showAddGame) {
                addGameSheet
            }
            .sheet(isPresented: $showGameDetail) {
                if let game = selectedGame {
                    gameDetailSheet(game: game)
                }
            }
            .task {
                await viewModel.loadProfile()
            }
        }
    }

    // MARK: - Arama cubugu

    @ViewBuilder
    private var searchBar: some View {
        HStack(spacing: 10) {
            Image(systemName: "magnifyingglass")
                .font(.body)
                .foregroundColor(.gmTextTertiary)

            TextField("", text: $searchText, prompt: Text("library.searchPlaceholder").foregroundColor(.gmTextTertiary))
                .font(.body)
                .foregroundColor(.gmTextPrimary)
                .autocorrectionDisabled()

            if !searchText.isEmpty {
                Button {
                    searchText = ""
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .font(.body)
                        .foregroundColor(.gmTextTertiary)
                }
            }
        }
        .padding(12)
        .background(Color.gmSurface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .strokeBorder(Color.gmBorder, lineWidth: 1)
        )
        .padding(.horizontal, 16)
        .padding(.top, 8)
    }

    // MARK: - Filtre cubugu

    @ViewBuilder
    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Siralama secenekleri
                ForEach(SortOption.allCases, id: \.self) { option in
                    sortChip(option: option)
                }

                Divider()
                    .frame(height: 24)
                    .background(Color.gmBorder)

                // Platform filtresi
                filterChip(
                    title: selectedPlatformFilter?.displayName ?? String(localized: "library.platform"),
                    icon: "desktopcomputer",
                    isActive: selectedPlatformFilter != nil
                ) {
                    // Platform secim menusunu acmak yerine cycle yapiyoruz
                    if let current = selectedPlatformFilter,
                       let index = GamingPlatform.allCases.firstIndex(of: current) {
                        let nextIndex = GamingPlatform.allCases.index(after: index)
                        if nextIndex < GamingPlatform.allCases.endIndex {
                            selectedPlatformFilter = GamingPlatform.allCases[nextIndex]
                        } else {
                            selectedPlatformFilter = nil
                        }
                    } else {
                        selectedPlatformFilter = GamingPlatform.allCases.first
                    }
                }

                // Tur filtresi
                filterChip(
                    title: selectedGenreFilter?.displayName ?? String(localized: "library.genre"),
                    icon: "gamecontroller",
                    isActive: selectedGenreFilter != nil
                ) {
                    if let current = selectedGenreFilter,
                       let index = GameGenre.allCases.firstIndex(of: current) {
                        let nextIndex = GameGenre.allCases.index(after: index)
                        if nextIndex < GameGenre.allCases.endIndex {
                            selectedGenreFilter = GameGenre.allCases[nextIndex]
                        } else {
                            selectedGenreFilter = nil
                        }
                    } else {
                        selectedGenreFilter = GameGenre.allCases.first
                    }
                }

                // Filtreleri temizle
                if selectedPlatformFilter != nil || selectedGenreFilter != nil {
                    Button {
                        selectedPlatformFilter = nil
                        selectedGenreFilter = nil
                        HapticManager.light()
                    } label: {
                        Image(systemName: "xmark.circle")
                            .font(.caption.weight(.semibold))
                            .foregroundColor(.gmRed)
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
    }

    /// Siralama chip'i
    @ViewBuilder
    private func sortChip(option: SortOption) -> some View {
        let isSelected = selectedSort == option
        Button {
            selectedSort = option
            HapticManager.selection()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: option.icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(option.displayName)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(isSelected ? .gmPurple : .gmTextSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isSelected ? Color.gmPurple.opacity(0.15) : Color.gmSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(isSelected ? Color.gmPurple : Color.gmBorder, lineWidth: 1)
            )
        }
    }

    /// Filtre chip'i
    @ViewBuilder
    private func filterChip(title: String, icon: String, isActive: Bool, action: @escaping () -> Void) -> some View {
        Button {
            action()
            HapticManager.selection()
        } label: {
            HStack(spacing: 4) {
                Image(systemName: icon)
                    .font(.system(size: 11, weight: .semibold))
                Text(title)
                    .font(.caption.weight(.semibold))
                Image(systemName: "chevron.down")
                    .font(.system(size: 8, weight: .bold))
            }
            .foregroundColor(isActive ? .gmCyan : .gmTextSecondary)
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(isActive ? Color.gmCyan.opacity(0.1) : Color.gmSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(isActive ? Color.gmCyan : Color.gmBorder, lineWidth: 1)
            )
        }
    }

    // MARK: - Oyun izgarasi

    @ViewBuilder
    private var gameGrid: some View {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVGrid(
                columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ],
                spacing: 12
            ) {
                ForEach(filteredGames) { game in
                    gameCard(game: game)
                        .onTapGesture {
                            selectedGame = game
                            showGameDetail = true
                            HapticManager.light()
                        }
                }
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 32)
        }
    }

    /// Oyun karti gorunumu
    @ViewBuilder
    private func gameCard(game: Game) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            // Kapak gorseli
            ZStack(alignment: .topTrailing) {
                if let coverURL = game.coverImageURL, let url = URL(string: coverURL) {
                    AsyncImage(url: url) { phase in
                        switch phase {
                        case .success(let image):
                            image
                                .resizable()
                                .scaledToFill()
                        case .failure, .empty:
                            gameCoverPlaceholder(genre: game.genre)
                        @unknown default:
                            gameCoverPlaceholder(genre: game.genre)
                        }
                    }
                } else {
                    gameCoverPlaceholder(genre: game.genre)
                }

                // Favori yildizi
                if game.isFavorite {
                    Image(systemName: "star.fill")
                        .font(.caption)
                        .foregroundColor(.gmYellow)
                        .padding(6)
                        .background(Color.black.opacity(0.5))
                        .clipShape(Circle())
                        .padding(6)
                }
            }
            .frame(height: 140)
            .clipShape(RoundedRectangle(cornerRadius: 12))

            // Oyun bilgileri
            VStack(alignment: .leading, spacing: 4) {
                Text(game.name)
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(.gmTextPrimary)
                    .lineLimit(1)

                // Oynama suresi
                if let hours = game.formattedHoursPlayed {
                    HStack(spacing: 4) {
                        Image(systemName: "clock")
                            .font(.system(size: 10))
                        Text(hours)
                            .font(.caption2)
                    }
                    .foregroundColor(.gmTextTertiary)
                }

                // Platform ikonlari
                HStack(spacing: 4) {
                    ForEach(game.platforms, id: \.self) { platform in
                        Image(systemName: platform.iconName)
                            .font(.system(size: 10))
                            .foregroundColor(.gmPurple.opacity(0.7))
                    }
                }
            }
            .padding(.horizontal, 4)
        }
        .padding(8)
        .gamingCard()
    }

    /// Oyun kapak placeholder
    @ViewBuilder
    private func gameCoverPlaceholder(genre: GameGenre) -> some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [Color.gmSurface, Color.gmCardBg],
                    startPoint: .top,
                    endPoint: .bottom
                )
            )
            .overlay(
                Image(systemName: genre.iconName)
                    .font(.largeTitle)
                    .foregroundColor(.gmPurple.opacity(0.3))
            )
    }

    // MARK: - Bos durum

    @ViewBuilder
    private var emptyState: some View {
        VStack(spacing: 16) {
            Spacer()

            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 48))
                .foregroundColor(.gmTextTertiary)

            if searchText.isEmpty {
                Text("library.empty.title")
                    .font(.headline)
                    .foregroundColor(.gmTextSecondary)
                Text("library.empty.message")
                    .font(.subheadline)
                    .foregroundColor(.gmTextTertiary)
            } else {
                Text("library.noResults")
                    .font(.headline)
                    .foregroundColor(.gmTextSecondary)
                Text(String(format: String(localized: "library.noResultsFor"), searchText))
                    .font(.subheadline)
                    .foregroundColor(.gmTextTertiary)
            }

            GlowButton(
                title: String(localized: "library.addGame"),
                icon: "plus.circle.fill",
                style: .primary,
                size: .medium
            ) {
                showAddGame = true
            }
            .frame(width: 200)

            Spacer()
        }
        .frame(maxWidth: .infinity)
        .padding(32)
    }

    // MARK: - Oyun ekleme sheet

    @ViewBuilder
    private var addGameSheet: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                VStack(spacing: 16) {
                    // Oyun arama alani
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .foregroundColor(.gmTextTertiary)
                        TextField("", text: .constant(""), prompt: Text("library.searchPlaceholder").foregroundColor(.gmTextTertiary))
                            .font(.body)
                            .foregroundColor(.gmTextPrimary)
                    }
                    .padding(12)
                    .background(Color.gmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.gmBorder, lineWidth: 1)
                    )
                    .padding(.horizontal, 16)

                    // Oyun katalogu listesi (ornek)
                    ScrollView {
                        LazyVStack(spacing: 8) {
                            ForEach(Game.previewList) { game in
                                catalogGameRow(game: game)
                            }
                        }
                        .padding(.horizontal, 16)
                    }
                }
            }
            .navigationTitle("library.addGame")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("common.close") { showAddGame = false }
                        .foregroundColor(.gmTextSecondary)
                }
            }
        }
    }

    /// Katalog oyun satiri
    @ViewBuilder
    private func catalogGameRow(game: Game) -> some View {
        HStack(spacing: 12) {
            // Oyun ikonu
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.gmSurface)
                .frame(width: 48, height: 48)
                .overlay(
                    Image(systemName: game.genre.iconName)
                        .font(.title3)
                        .foregroundColor(.gmPurple)
                )

            // Bilgiler
            VStack(alignment: .leading, spacing: 2) {
                Text(game.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.gmTextPrimary)
                Text(game.genre.displayName)
                    .font(.caption)
                    .foregroundColor(.gmTextTertiary)
            }

            Spacer()

            // Ekle butonu
            Button {
                // Oyunu kutuhaneye ekle
                HapticManager.success()
                showAddGame = false
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.gmPurple)
            }
        }
        .padding(12)
        .gamingCard()
    }

    // MARK: - Oyun detay sheet

    @ViewBuilder
    private func gameDetailSheet(game: Game) -> some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Kapak gorseli
                        if let coverURL = game.coverImageURL, let url = URL(string: coverURL) {
                            AsyncImage(url: url) { phase in
                                if case .success(let image) = phase {
                                    image
                                        .resizable()
                                        .scaledToFill()
                                }
                            }
                            .frame(height: 200)
                            .clipShape(RoundedRectangle(cornerRadius: 16))
                        } else {
                            gameCoverPlaceholder(genre: game.genre)
                                .frame(height: 200)
                                .clipShape(RoundedRectangle(cornerRadius: 16))
                        }

                        // Oyun adi
                        Text(game.name)
                            .font(.title.weight(.bold))
                            .foregroundColor(.gmTextPrimary)

                        // Detaylar
                        VStack(spacing: 12) {
                            detailRow(label: String(localized: "library.genre"), value: game.genre.displayName, icon: game.genre.iconName)
                            detailRow(label: String(localized: "library.platform"), value: game.platformsDisplayString, icon: "desktopcomputer")
                            if let hours = game.formattedHoursPlayed {
                                detailRow(label: String(localized: "library.playtime"), value: hours, icon: "clock")
                            }
                            if let rank = game.rank {
                                detailRow(label: String(localized: "library.rankLabel"), value: rank, icon: "trophy.fill")
                            }
                        }
                        .padding(16)
                        .gamingCard()

                        // Favorilere ekle/cikar
                        GlowButton(
                            title: game.isFavorite ? String(localized: "library.removeFromFavorites") : String(localized: "library.addToFavorites"),
                            icon: game.isFavorite ? "star.slash" : "star.fill",
                            style: game.isFavorite ? .secondary : .primary,
                            size: .medium
                        ) {
                            // Favori durumunu degistir
                            HapticManager.medium()
                        }
                    }
                    .padding(16)
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        showGameDetail = false
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundStyle(Color.gmTextSecondary, Color.gmSurface)
                    }
                }
            }
        }
    }

    /// Detay satiri
    @ViewBuilder
    private func detailRow(label: String, value: String, icon: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.body.weight(.medium))
                .foregroundColor(.gmPurple)
                .frame(width: 24)

            Text(label)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.gmTextPrimary)
        }
        .padding(.vertical, 2)
    }

    // MARK: - Toolbar

    @ToolbarContentBuilder
    private var toolbarItems: some ToolbarContent {
        ToolbarItem(placement: .topBarLeading) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.title3)
                    .foregroundStyle(Color.gmTextSecondary, Color.gmSurface)
            }
        }

        ToolbarItem(placement: .topBarTrailing) {
            Button {
                showAddGame = true
            } label: {
                Image(systemName: "plus.circle.fill")
                    .font(.title3)
                    .foregroundColor(.gmPurple)
            }
        }
    }

    // MARK: - Filtrelenmis ve siralanmis oyunlar

    private var filteredGames: [Game] {
        var games = viewModel.user?.gamerProfile.favoriteGames ?? []

        // Arama filtresi
        if !searchText.isEmpty {
            games = games.filter {
                $0.name.localizedCaseInsensitiveContains(searchText)
            }
        }

        // Platform filtresi
        if let platformFilter = selectedPlatformFilter {
            games = games.filter { $0.platforms.contains(platformFilter) }
        }

        // Tur filtresi
        if let genreFilter = selectedGenreFilter {
            games = games.filter { $0.genre == genreFilter }
        }

        // Siralama
        switch selectedSort {
        case .name:
            games.sort { $0.name.localizedCompare($1.name) == .orderedAscending }
        case .hours:
            games.sort { ($0.hoursPlayed ?? 0) > ($1.hoursPlayed ?? 0) }
        case .recent:
            // Saat bazinda ters siralama (en cok oynanan = en son oynanan varsayimi)
            games.sort { ($0.hoursPlayed ?? 0) > ($1.hoursPlayed ?? 0) }
        }

        return games
    }
}

// MARK: - Onizleme

#Preview("GameLibraryView") {
    GameLibraryView()
}
