import SwiftUI

// MARK: - Oyun platformu ikon gorunumu
// Her platform icin uygun SF Symbol ikonu ve renk ile gosterir.
// Istege bagli etiket metni icerir.

struct PlatformIconView: View {

    // MARK: - Ozellikler

    /// Gosterilecek oyun platformu
    let platform: GamingPlatform

    /// Ikon boyutu
    var size: CGFloat = 24

    /// Ikon altinda etiket gosterilsin mi
    var showLabel: Bool = false

    // MARK: - Govde

    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: iconName)
                .font(.system(size: size, weight: .medium))
                .foregroundColor(iconColor)
                .frame(width: size * 1.4, height: size * 1.4)
                .background(
                    Circle()
                        .fill(iconColor.opacity(0.12))
                )
                .shadow(color: iconColor.opacity(0.3), radius: 4)

            if showLabel {
                Text(platform.displayName)
                    .font(.system(size: max(size * 0.4, 9), weight: .medium))
                    .foregroundColor(Color.gmTextSecondary)
                    .lineLimit(1)
            }
        }
    }

    // MARK: - Platform bazli ikon ve renk

    /// Platforma uygun SF Symbol ikon adi
    /// Not: logo.playstation ve logo.xbox iOS 17+ ile kullanilabilir.
    /// Kullanilabilir degilse fallback olarak gamecontroller.fill kullanilir.
    private var iconName: String {
        switch platform {
        case .pc:
            return "desktopcomputer"
        case .playstation:
            return "logo.playstation"
        case .xbox:
            return "logo.xbox"
        case .nintendo:
            return "gamecontroller.fill"
        case .mobile:
            return "iphone"
        case .steamDeck:
            return "gamecontroller.fill"
        }
    }

    /// Platforma uygun marka rengi
    private var iconColor: Color {
        switch platform {
        case .pc:
            return Color.gmCyan
        case .playstation:
            return .blue
        case .xbox:
            return .green
        case .nintendo:
            return .red
        case .mobile:
            return Color.gmPink
        case .steamDeck:
            return Color.gmPurple
        }
    }
}

// MARK: - Onizleme

#Preview("PlatformIconView - Tum Platformlar") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 24) {
            Text("Platform Ikonlari")
                .font(.headline)
                .foregroundColor(.white)

            // Etiketsiz ikonlar (kucuk)
            HStack(spacing: 16) {
                ForEach(GamingPlatform.allCases, id: \.self) { platform in
                    PlatformIconView(platform: platform, size: 20)
                }
            }

            Divider()
                .background(Color.gmBorder)

            // Etiketli ikonlar (orta)
            HStack(spacing: 20) {
                ForEach(GamingPlatform.allCases, id: \.self) { platform in
                    PlatformIconView(platform: platform, size: 28, showLabel: true)
                }
            }

            Divider()
                .background(Color.gmBorder)

            // Buyuk ikonlar
            HStack(spacing: 24) {
                PlatformIconView(platform: .pc, size: 40, showLabel: true)
                PlatformIconView(platform: .playstation, size: 40, showLabel: true)
                PlatformIconView(platform: .xbox, size: 40, showLabel: true)
            }
        }
        .padding()
    }
}
