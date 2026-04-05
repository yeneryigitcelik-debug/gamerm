import SwiftUI

// MARK: - Eslesme Kutlama Popup Gorunumu
// Karsilikli begeni sonrasi gosterilen tam ekran eslesme kutlama ekrani.
// Iki avatar, ortak oyunlar, uyumluluk puani ve aksiyon butonlari icerir.

struct MatchPopupView: View {

    // MARK: - Ozellikler

    let matchedUser: User
    let commonGames: [Game]
    let compatibilityScore: Double

    /// Mesaj gonderme aksiyonu
    let onSendMessage: () -> Void

    /// Oyun daveti gonderme aksiyonu
    let onSendGameInvite: () -> Void

    /// Kapatma aksiyonu
    let onDismiss: () -> Void

    // MARK: - Animasyon durumlari

    @State private var showTitle = false
    @State private var showAvatars = false
    @State private var showDetails = false
    @State private var showButtons = false
    @State private var glowPulse = false
    @State private var connectingLineProgress: CGFloat = 0
    @State private var showConfetti = false

    // MARK: - Govde

    var body: some View {
        ZStack {
            // Koyu arka plan
            Color.black.opacity(0.85)
                .ignoresSafeArea()
                .onTapGesture {
                    // Bos alana dokunma ile kapatmayi engelle
                }

            // Konfeti animasyonu - eslesme kutlamasi
            if showConfetti {
                ConfettiOverlay()
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
            }

            VStack(spacing: 28) {
                Spacer()

                // Baslik
                titleSection
                    .opacity(showTitle ? 1 : 0)
                    .scaleEffect(showTitle ? 1 : 0.5)
                    .offset(y: showTitle ? 0 : -30)

                // Avatarlar
                avatarSection
                    .opacity(showAvatars ? 1 : 0)
                    .scaleEffect(showAvatars ? 1 : 0.6)

                // Detaylar (ortak oyunlar, uyumluluk)
                detailsSection
                    .opacity(showDetails ? 1 : 0)
                    .offset(y: showDetails ? 0 : 20)

                // Aksiyon butonlari
                buttonsSection
                    .opacity(showButtons ? 1 : 0)
                    .offset(y: showButtons ? 0 : 30)

                // Sonra butonu
                Button {
                    onDismiss()
                } label: {
                    Text("match.later")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.gmTextTertiary)
                        .padding(.vertical, 8)
                }
                .opacity(showButtons ? 1 : 0)

                Spacer()
            }
            .padding(.horizontal, 32)
        }
        .onAppear {
            startAnimationSequence()
        }
    }

    // MARK: - Baslik

    private var titleSection: some View {
        VStack(spacing: 8) {
            Text("match.title")
                .font(.system(size: 36, weight: .heavy, design: .rounded))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink, .gmCyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .shadow(color: .gmPurple.opacity(glowPulse ? 0.8 : 0.3), radius: glowPulse ? 20 : 8)

            HStack(spacing: 4) {
                Text("🎮")
                    .font(.title2)
                Text("💜")
                    .font(.title2)
            }
        }
        .onAppear {
            withAnimation(
                .easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
            ) {
                glowPulse = true
            }
        }
    }

    // MARK: - Avatar bolumu

    private var avatarSection: some View {
        HStack(spacing: 0) {
            // Mevcut kullanici avatari
            matchAvatar(
                imageURL: nil, // Mevcut kullanicinin fotosu icin ayri veri gerekli
                borderColors: [.gmPurple, .gmPink]
            )

            // Baglanti cizgisi
            connectingLine
                .frame(width: 60)

            // Eslesen kullanici avatari
            matchAvatar(
                imageURL: matchedUser.avatarURL,
                borderColors: [.gmCyan, .gmPurple]
            )
        }
    }

    private func matchAvatar(
        imageURL: String?,
        borderColors: [Color]
    ) -> some View {
        Group {
            if let imageURL, let url = URL(string: imageURL) {
                AsyncImage(url: url) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .scaledToFill()
                    default:
                        avatarPlaceholder
                    }
                }
            } else {
                avatarPlaceholder
            }
        }
        .frame(width: 100, height: 100)
        .clipShape(Circle())
        .overlay(
            Circle()
                .strokeBorder(
                    LinearGradient(
                        colors: borderColors,
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ),
                    lineWidth: 3
                )
        )
        .shadow(color: borderColors[0].opacity(0.5), radius: 12)
    }

    private var avatarPlaceholder: some View {
        Circle()
            .fill(Color.gmSurface)
            .overlay(
                Image(systemName: "person.fill")
                    .font(.system(size: 36))
                    .foregroundColor(.gmTextTertiary)
            )
    }

    // MARK: - Baglanti cizgisi animasyonu

    private var connectingLine: some View {
        GeometryReader { geo in
            ZStack {
                // Arka plan cizgisi
                Path { path in
                    path.move(to: CGPoint(x: 0, y: geo.size.height / 2))
                    path.addLine(to: CGPoint(x: geo.size.width, y: geo.size.height / 2))
                }
                .stroke(Color.gmBorder, style: StrokeStyle(lineWidth: 2, dash: [4, 4]))

                // Animasyonlu parlayan cizgi
                Path { path in
                    path.move(to: CGPoint(x: 0, y: geo.size.height / 2))
                    path.addLine(
                        to: CGPoint(
                            x: geo.size.width * connectingLineProgress,
                            y: geo.size.height / 2
                        )
                    )
                }
                .stroke(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 2
                )

                // Orta kalp ikonu
                Image(systemName: "heart.fill")
                    .font(.caption)
                    .foregroundColor(.gmPink)
                    .scaleEffect(connectingLineProgress >= 1 ? 1.2 : 0)
                    .position(x: geo.size.width / 2, y: geo.size.height / 2)
            }
        }
        .frame(height: 20)
    }

    // MARK: - Detay bolumu

    private var detailsSection: some View {
        VStack(spacing: 16) {
            // Ortak oyunlar
            if !commonGames.isEmpty {
                commonGamesRow
            }

            // Uyumluluk puani
            compatibilityRow
        }
        .padding(.horizontal, 8)
    }

    private var commonGamesRow: some View {
        VStack(spacing: 8) {
            Text(String(format: String(localized: "match.commonGamesCount"), commonGames.count))
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)

            HStack(spacing: 8) {
                ForEach(commonGames.prefix(4)) { game in
                    HStack(spacing: 4) {
                        Image(systemName: game.genre.iconName)
                            .font(.caption2)
                            .foregroundColor(.gmPurple)

                        Text(game.name)
                            .font(.caption.weight(.medium))
                            .foregroundColor(.white)
                            .lineLimit(1)
                    }
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(Color.gmSurface)
                    .clipShape(Capsule())
                }
            }
        }
    }

    private var compatibilityRow: some View {
        HStack(spacing: 10) {
            Image(systemName: compatibilityIcon)
                .font(.title3)
                .foregroundColor(compatibilityColor)

            VStack(alignment: .leading, spacing: 2) {
                Text(String(format: String(localized: "match.compatibilityPercent"), Int(compatibilityScore)))
                    .font(.subheadline.weight(.bold))
                    .foregroundColor(compatibilityColor)

                Text(compatibilityLabel)
                    .font(.caption2)
                    .foregroundColor(.gmTextSecondary)
            }

            Spacer()

            // Uyumluluk cubugu
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule()
                        .fill(Color.white.opacity(0.1))

                    Capsule()
                        .fill(
                            LinearGradient(
                                colors: [compatibilityColor, compatibilityColor.opacity(0.6)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geo.size.width * (compatibilityScore / 100))
                        .shadow(color: compatibilityColor.opacity(0.6), radius: 4)
                }
            }
            .frame(width: 80, height: 6)
        }
        .padding(14)
        .background(Color.gmSurface.opacity(0.6))
        .clipShape(RoundedRectangle(cornerRadius: 14))
    }

    // MARK: - Buton bolumu

    private var buttonsSection: some View {
        VStack(spacing: 12) {
            // Mesaj gonder
            GlowButton(
                title: String(localized: "match.sendMessage"),
                icon: "paperplane.fill",
                style: .primary,
                size: .large
            ) {
                HapticManager.medium()
                onSendMessage()
            }

            // Oyun daveti gonder
            GlowButton(
                title: String(localized: "match.sendGameInvite"),
                icon: "gamecontroller.fill",
                style: .secondary,
                size: .medium
            ) {
                HapticManager.medium()
                onSendGameInvite()
            }
        }
    }

    // MARK: - Animasyon sirasi

    private func startAnimationSequence() {
        HapticManager.success()

        // Konfeti animasyonunu baslat
        withAnimation(.easeIn(duration: 0.3)) {
            showConfetti = true
        }

        withAnimation(.spring(response: 0.5, dampingFraction: 0.7).delay(0.1)) {
            showTitle = true
        }

        withAnimation(.spring(response: 0.6, dampingFraction: 0.7).delay(0.4)) {
            showAvatars = true
        }

        withAnimation(.easeInOut(duration: 0.8).delay(0.7)) {
            connectingLineProgress = 1.0
        }

        withAnimation(.easeOut(duration: 0.5).delay(1.0)) {
            showDetails = true
        }

        withAnimation(.easeOut(duration: 0.5).delay(1.3)) {
            showButtons = true
        }
    }

    // MARK: - Yardimci hesaplamalar

    private var compatibilityColor: Color {
        switch compatibilityScore {
        case 90...100: return .gmPerfectMatch
        case 70..<90: return .gmGreatMatch
        default: return .gmGoodMatch
        }
    }

    private var compatibilityLabel: String {
        switch compatibilityScore {
        case 90...100: return String(localized: "match.label.perfect")
        case 70..<90: return String(localized: "match.label.great")
        case 50..<70: return String(localized: "match.label.good")
        default: return String(localized: "match.label.basic")
        }
    }

    private var compatibilityIcon: String {
        switch compatibilityScore {
        case 90...100: return "star.circle.fill"
        case 70..<90: return "hand.thumbsup.circle.fill"
        default: return "checkmark.circle.fill"
        }
    }
}

// MARK: - Konfeti Animasyonu

/// Eslesme kutlama ekraninda gosterilen yerlesik SwiftUI konfeti efekti.
/// Renkli kucuk daireler ve kareler ekranin ustunden asagiya duser.
private struct ConfettiOverlay: View {

    /// Konfeti parcaciklari
    @State private var particles: [ConfettiParticle] = []

    /// Animasyon tetikleyicisi
    @State private var animate = false

    /// Konfeti renkleri - uygulama tema renkleri
    private let colors: [Color] = [.gmPurple, .gmPink, .gmCyan, .gmOrange, .gmGreen]

    /// Toplam parcacik sayisi
    private let particleCount = 60

    var body: some View {
        GeometryReader { geo in
            ZStack {
                ForEach(particles) { particle in
                    confettiPiece(particle: particle, size: geo.size)
                }
            }
            .onAppear {
                generateParticles(in: geo.size)
                withAnimation(.linear(duration: 0.01)) {
                    animate = true
                }
            }
        }
    }

    /// Tekil konfeti parcasi gorunumu
    private func confettiPiece(particle: ConfettiParticle, size: CGSize) -> some View {
        Group {
            if particle.isCircle {
                Circle()
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size)
            } else {
                RoundedRectangle(cornerRadius: 2)
                    .fill(particle.color)
                    .frame(width: particle.size, height: particle.size * 0.6)
            }
        }
        .rotationEffect(.degrees(animate ? particle.endRotation : particle.startRotation))
        .position(
            x: animate ? particle.endX : particle.startX,
            y: animate ? particle.endY : particle.startY
        )
        .opacity(animate ? 0 : particle.opacity)
        .animation(
            .easeOut(duration: particle.duration)
            .delay(particle.delay),
            value: animate
        )
    }

    /// Rastgele konfeti parcaciklari uret
    private func generateParticles(in size: CGSize) {
        particles = (0..<particleCount).map { _ in
            let startX = CGFloat.random(in: 0...size.width)
            let startY = CGFloat.random(in: -size.height * 0.3 ... -20)
            let endX = startX + CGFloat.random(in: -80...80)
            let endY = size.height + CGFloat.random(in: 20...100)

            return ConfettiParticle(
                id: UUID().uuidString,
                startX: startX,
                startY: startY,
                endX: endX,
                endY: endY,
                size: CGFloat.random(in: 5...12),
                color: colors.randomElement() ?? .gmPurple,
                opacity: Double.random(in: 0.6...1.0),
                startRotation: Double.random(in: 0...360),
                endRotation: Double.random(in: 360...1080),
                duration: Double.random(in: 2.0...4.0),
                delay: Double.random(in: 0...0.8),
                isCircle: Bool.random()
            )
        }
    }
}

/// Tekil konfeti parcacigi verisi
private struct ConfettiParticle: Identifiable {
    let id: String
    let startX: CGFloat
    let startY: CGFloat
    let endX: CGFloat
    let endY: CGFloat
    let size: CGFloat
    let color: Color
    let opacity: Double
    let startRotation: Double
    let endRotation: Double
    let duration: Double
    let delay: Double
    let isCircle: Bool
}

// MARK: - Onizleme

#Preview("MatchPopupView") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        MatchPopupView(
            matchedUser: User.previewList[0],
            commonGames: Game.previewList,
            compatibilityScore: 85,
            onSendMessage: {},
            onSendGameInvite: {},
            onDismiss: {}
        )
    }
    .preferredColorScheme(.dark)
}

#Preview("MatchPopupView - Az Ortak") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        MatchPopupView(
            matchedUser: User.previewList[1],
            commonGames: [Game.preview],
            compatibilityScore: 62,
            onSendMessage: {},
            onSendGameInvite: {},
            onDismiss: {}
        )
    }
    .preferredColorScheme(.dark)
}
