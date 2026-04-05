import SwiftUI

// MARK: - Profil Karti Gorunumu
// Swipe ekraninda gosterilen kullanici profil karti.
// Tam yukseklik fotograf, gradient kaplama, kullanici bilgileri ve uyumluluk puani icerir.

struct ProfileCardView: View {

    // MARK: - Ozellikler

    let user: User
    let compatibilityScore: Double

    /// Fotograf carousel suanki indeksi
    @State private var currentPhotoIndex = 0

    /// Detay sayfasi gosteriliyor mu
    @State private var showDetail = false

    // MARK: - Govde

    var body: some View {
        GeometryReader { geometry in
            ZStack(alignment: .bottom) {
                // Arka plan fotograf
                photoBackground(size: geometry.size)

                // Fotograf carousel gostergeleri
                if user.photos.count > 1 {
                    photoIndicators
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, 12)
                }

                // Cevrimici gostergesi
                onlineIndicator
                    .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                    .padding(.top, user.photos.count > 1 ? 40 : 16)
                    .padding(.leading, 16)

                // Alt bilgi katmani
                bottomInfoOverlay

            }
            .clipShape(RoundedRectangle(cornerRadius: 20))
            .shadow(color: Color.gmPurple.opacity(0.3), radius: 16, x: 0, y: 8)
        }
        .onTapGesture {
            showDetail = true
        }
        .sheet(isPresented: $showDetail) {
            ProfileDetailSheet(user: user, compatibilityScore: compatibilityScore)
        }
    }

    // MARK: - Fotograf arka plani

    @ViewBuilder
    private func photoBackground(size: CGSize) -> some View {
        if let urlString = user.photos[safe: currentPhotoIndex],
           let url = URL(string: urlString) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: size.width, height: size.height)
                        .clipped()
                case .failure:
                    photoPlaceholder(size: size)
                case .empty:
                    photoPlaceholder(size: size)
                        .overlay(
                            ProgressView()
                                .progressViewStyle(
                                    CircularProgressViewStyle(tint: .gmPurple)
                                )
                                .scaleEffect(1.2)
                        )
                @unknown default:
                    photoPlaceholder(size: size)
                }
            }
        } else {
            photoPlaceholder(size: size)
        }
    }

    private func photoPlaceholder(size: CGSize) -> some View {
        Rectangle()
            .fill(
                LinearGradient(
                    colors: [.gmCardBg, .gmSurface, .gmCardBg],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .frame(width: size.width, height: size.height)
            .overlay(
                VStack(spacing: 12) {
                    Image(systemName: "person.fill")
                        .font(.system(size: 60))
                        .foregroundColor(.gmTextTertiary)
                    Text(user.displayName)
                        .font(.title3.weight(.medium))
                        .foregroundColor(.gmTextSecondary)
                }
            )
    }

    // MARK: - Fotograf carousel gostergeleri

    private var photoIndicators: some View {
        HStack(spacing: 4) {
            ForEach(0..<user.photos.count, id: \.self) { index in
                Capsule()
                    .fill(index == currentPhotoIndex
                          ? Color.white
                          : Color.white.opacity(0.4))
                    .frame(height: 3)
                    .onTapGesture {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            currentPhotoIndex = index
                        }
                    }
            }
        }
        .padding(.horizontal, 16)
    }

    // MARK: - Cevrimici gostergesi

    @State private var onlinePulse = false

    private var onlineIndicator: some View {
        Group {
            if isOnline {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 10, height: 10)
                        .shadow(
                            color: .green.opacity(0.8),
                            radius: onlinePulse ? 6 : 2
                        )
                        .onAppear {
                            withAnimation(
                                .easeInOut(duration: 1.2)
                                .repeatForever(autoreverses: true)
                            ) {
                                onlinePulse = true
                            }
                        }

                    Text("profileCard.online")
                        .font(.caption2.weight(.semibold))
                        .foregroundColor(.green)
                }
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(.ultraThinMaterial)
                .clipShape(Capsule())
            }
        }
    }

    // MARK: - Alt bilgi katmani

    private var bottomInfoOverlay: some View {
        VStack(spacing: 0) {
            // Gradient gecis
            LinearGradient(
                colors: [.clear, .black.opacity(0.85)],
                startPoint: .top,
                endPoint: .bottom
            )
            .frame(height: 120)

            // Bilgi icerigi
            VStack(alignment: .leading, spacing: 10) {
                // Isim, yas, cevrimici
                nameAgeRow

                // GamerTag
                gamerTagRow

                // Seviye rozeti + platformlar
                levelAndPlatformsRow

                // Favori oyunlar
                topGamesRow

                // Oyun tarzi + uyumluluk
                styleAndCompatibilityRow
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 20)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.black.opacity(0.85))
        }
        .background(.ultraThinMaterial.opacity(0.3))
    }

    // MARK: - Bilgi satirlari

    private var nameAgeRow: some View {
        HStack(alignment: .firstTextBaseline, spacing: 8) {
            Text(user.displayName)
                .font(.title.weight(.bold))
                .foregroundColor(.white)

            Text("\(user.age)")
                .font(.title2.weight(.medium))
                .foregroundColor(.gmTextSecondary)

            if user.isVerified {
                Image(systemName: "checkmark.seal.fill")
                    .font(.subheadline)
                    .foregroundColor(.gmCyan)
            }

            Spacer()
        }
    }

    private var gamerTagRow: some View {
        Text("@\(user.gamerTag)")
            .font(.system(.subheadline, design: .monospaced).weight(.medium))
            .foregroundColor(.gmPurple)
    }

    private var levelAndPlatformsRow: some View {
        HStack(spacing: 12) {
            // Seviye rozeti
            HStack(spacing: 4) {
                Image(systemName: "star.fill")
                    .font(.caption2)
                    .foregroundColor(.gmYellow)

                Text(String(format: String(localized: "profileCard.level"), user.level))
                    .font(.caption.weight(.bold))
                    .foregroundColor(.gmYellow)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.gmYellow.opacity(0.15))
            .clipShape(Capsule())

            // Platform ikonlari
            HStack(spacing: 6) {
                ForEach(user.gamerProfile.platforms, id: \.self) { platform in
                    Image(systemName: platform.iconName)
                        .font(.caption)
                        .foregroundColor(.gmTextSecondary)
                        .frame(width: 22, height: 22)
                        .background(Color.gmSurface.opacity(0.6))
                        .clipShape(Circle())
                }
            }

            Spacer()
        }
    }

    private var topGamesRow: some View {
        HStack(spacing: 6) {
            let topGames = Array(user.gamerProfile.favoriteGames.prefix(3))
            ForEach(topGames) { game in
                GameBadgeSmall(game: game)
            }
            Spacer()
        }
    }

    private var styleAndCompatibilityRow: some View {
        HStack(spacing: 10) {
            // Oyun tarzi rozeti
            HStack(spacing: 4) {
                Image(systemName: user.gamerProfile.gamingStyle.iconName)
                    .font(.caption2)
                Text(user.gamerProfile.gamingStyle.displayName)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(.gmCyan)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(Color.gmCyan.opacity(0.12))
            .clipShape(Capsule())

            Spacer()

            // Uyumluluk puani
            compatibilityBar
        }
    }

    // MARK: - Uyumluluk gostergesi

    private var compatibilityBar: some View {
        HStack(spacing: 6) {
            Text("\(Int(compatibilityScore))%")
                .font(.caption.weight(.heavy))
                .foregroundColor(compatibilityColor)

            Text("profileCard.match")
                .font(.caption2.weight(.medium))
                .foregroundColor(.gmTextSecondary)

            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.15))
                        .frame(height: 5)

                    Capsule()
                        .fill(compatibilityColor)
                        .frame(
                            width: geo.size.width * (compatibilityScore / 100),
                            height: 5
                        )
                        .shadow(color: compatibilityColor.opacity(0.6), radius: 4)
                }
            }
            .frame(width: 60, height: 5)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(Color.white.opacity(0.08))
        .clipShape(Capsule())
    }

    // MARK: - Yardimci ozellikler

    private var isOnline: Bool {
        let fiveMinutesAgo = Date().addingTimeInterval(-5 * 60)
        return user.lastActive > fiveMinutesAgo
    }

    private var compatibilityColor: Color {
        switch compatibilityScore {
        case 90...100:
            return .gmPerfectMatch
        case 70..<90:
            return .gmGreatMatch
        default:
            return .gmGoodMatch
        }
    }
}

// MARK: - Kucuk oyun rozeti

struct GameBadgeSmall: View {
    let game: Game

    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: game.genre.iconName)
                .font(.system(size: 9))
            Text(game.name)
                .font(.caption2.weight(.medium))
                .lineLimit(1)
        }
        .foregroundColor(.gmTextPrimary)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(Color.gmSurface.opacity(0.7))
        .clipShape(Capsule())
    }
}

// MARK: - Profil detay sayfasi (sheet)

struct ProfileDetailSheet: View {
    let user: User
    let compatibilityScore: Double

    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Fotograflar carousel
                    photoCarousel

                    VStack(alignment: .leading, spacing: 16) {
                        // Temel bilgiler
                        headerSection

                        Divider()
                            .overlay(Color.gmBorder)

                        // Bio
                        if !user.bio.isEmpty {
                            bioSection
                        }

                        // Oyuncu bilgileri
                        gamerInfoSection

                        // Favori oyunlar
                        favoriteGamesSection

                        // Kisilik ozellikleri
                        traitsSection
                    }
                    .padding(.horizontal, 16)
                }
                .padding(.bottom, 40)
            }
            .background(Color.gmDarkBg)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .font(.title3)
                            .foregroundColor(.gmTextSecondary)
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
    }

    // MARK: - Detay alt gorunumler

    private var photoCarousel: some View {
        TabView {
            ForEach(user.photos, id: \.self) { urlString in
                AsyncImage(url: URL(string: urlString)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        Rectangle()
                            .fill(Color.gmSurface)
                            .overlay(
                                Image(systemName: "photo")
                                    .font(.largeTitle)
                                    .foregroundColor(.gmTextTertiary)
                            )
                    }
                }
            }
        }
        .tabViewStyle(.page)
        .frame(height: 420)
        .clipShape(RoundedRectangle(cornerRadius: 0))
    }

    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(alignment: .firstTextBaseline) {
                Text(user.displayName)
                    .font(.title.weight(.bold))
                    .foregroundColor(.white)

                Text("\(user.age)")
                    .font(.title2)
                    .foregroundColor(.gmTextSecondary)

                if user.isVerified {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.gmCyan)
                }

                Spacer()

                // Uyumluluk
                VStack(spacing: 2) {
                    Text("\(Int(compatibilityScore))%")
                        .font(.title3.weight(.heavy))
                        .foregroundColor(compatibilityColor)
                    Text("profileCard.compatibility")
                        .font(.caption2)
                        .foregroundColor(.gmTextTertiary)
                }
            }

            Text("@\(user.gamerTag)")
                .font(.system(.subheadline, design: .monospaced))
                .foregroundColor(.gmPurple)

            HStack(spacing: 8) {
                Label(String(format: String(localized: "profileCard.level"), user.level), systemImage: "star.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.gmYellow)

                Text("--")
                    .foregroundColor(.gmTextTertiary)
                    .font(.caption)

                Text(user.gamerProfile.gamingStyle.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmCyan)

                Text("--")
                    .foregroundColor(.gmTextTertiary)
                    .font(.caption)

                Text(user.gamerProfile.skillLevel.displayName)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmOrange)
            }
        }
    }

    private var bioSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("profileCard.about")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)

            Text(user.bio)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .lineSpacing(4)
        }
    }

    private var gamerInfoSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("profileCard.gamerInfo")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)

            // Platformlar
            detailRow(
                icon: "desktopcomputer",
                title: String(localized: "profileCard.platforms"),
                value: user.gamerProfile.platforms
                    .map { $0.displayName }
                    .joined(separator: ", ")
            )

            // Oyun zamani
            detailRow(
                icon: user.gamerProfile.playSchedule.preferredTimeSlot.iconName,
                title: String(localized: "profileCard.playTime"),
                value: user.gamerProfile.playSchedule.preferredTimeSlot.displayName
            )

            // Haftalik saat
            detailRow(
                icon: "clock.fill",
                title: String(localized: "profileCard.weekly"),
                value: user.gamerProfile.weeklyPlayHours.displayString
            )

            // Aranan
            if !user.gamerProfile.lookingFor.isEmpty {
                detailRow(
                    icon: "magnifyingglass",
                    title: String(localized: "profileCard.lookingFor"),
                    value: user.gamerProfile.lookingFor
                        .map { $0.displayName }
                        .joined(separator: ", ")
                )
            }
        }
    }

    private func detailRow(icon: String, title: String, value: String) -> some View {
        HStack(spacing: 10) {
            Image(systemName: icon)
                .font(.caption)
                .foregroundColor(.gmPurple)
                .frame(width: 24)

            Text(title)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.medium))
                .foregroundColor(.white)
                .multilineTextAlignment(.trailing)
        }
    }

    private var favoriteGamesSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("profileCard.favoriteGames")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)

            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 8
            ) {
                ForEach(user.gamerProfile.favoriteGames) { game in
                    HStack(spacing: 6) {
                        Image(systemName: game.genre.iconName)
                            .font(.caption)
                            .foregroundColor(.gmPurple)

                        Text(game.name)
                            .font(.caption.weight(.medium))
                            .foregroundColor(.white)
                            .lineLimit(1)

                        Spacer()
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 8)
                    .background(Color.gmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 10))
                }
            }
        }
    }

    private var traitsSection: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("profileCard.personality")
                .font(.headline.weight(.bold))
                .foregroundColor(.white)

            FlowLayout(spacing: 8) {
                ForEach(user.gamerProfile.personalityTraits, id: \.self) { trait in
                    HStack(spacing: 4) {
                        Image(systemName: trait.iconName)
                            .font(.caption2)
                        Text(trait.displayName)
                            .font(.caption.weight(.medium))
                    }
                    .foregroundColor(.gmPurple)
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.gmPurple.opacity(0.12))
                    .clipShape(Capsule())
                }
            }
        }
    }

    private var compatibilityColor: Color {
        switch compatibilityScore {
        case 90...100: return .gmPerfectMatch
        case 70..<90: return .gmGreatMatch
        default: return .gmGoodMatch
        }
    }
}

// FlowLayout GameBadgeView.swift dosyasinda tanimli — ortak kullanilir

// MARK: - Guvenli dizi indeksleme

extension Collection {
    subscript(safe index: Index) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}

// MARK: - Onizleme

#Preview("ProfileCardView") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        ProfileCardView(
            user: User.previewList[0],
            compatibilityScore: 78
        )
        .padding(.horizontal, 16)
        .padding(.vertical, 60)
    }
    .preferredColorScheme(.dark)
}

#Preview("ProfileDetailSheet") {
    ProfileDetailSheet(
        user: User.previewList[0],
        compatibilityScore: 85
    )
    .preferredColorScheme(.dark)
}
