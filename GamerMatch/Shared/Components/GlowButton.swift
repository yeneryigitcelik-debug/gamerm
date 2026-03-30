import SwiftUI

// MARK: - Neon parlama efektli yeniden kullanilabilir buton
// Gradient arka plan, yukleme durumu, haptic geri bildirim ve olcekleme animasyonu icerir.

struct GlowButton: View {

    // MARK: - Buton stili

    enum Style {
        case primary
        case secondary
        case danger
    }

    // MARK: - Buton boyutu

    enum Size {
        case small
        case medium
        case large

        /// Buton yuksekligi
        var height: CGFloat {
            switch self {
            case .small: return 36
            case .medium: return 48
            case .large: return 56
            }
        }

        /// Yatay ic bosluk
        var horizontalPadding: CGFloat {
            switch self {
            case .small: return 16
            case .medium: return 24
            case .large: return 32
            }
        }

        /// Yazi tipi boyutu
        var font: Font {
            switch self {
            case .small: return .subheadline.weight(.semibold)
            case .medium: return .body.weight(.bold)
            case .large: return .title3.weight(.bold)
            }
        }

        /// Ikon boyutu
        var iconSize: CGFloat {
            switch self {
            case .small: return 14
            case .medium: return 18
            case .large: return 22
            }
        }
    }

    // MARK: - Ozellikler

    let title: String
    var icon: String? = nil
    var style: Style = .primary
    var size: Size = .medium
    var isLoading: Bool = false
    let action: () -> Void

    // MARK: - Govde

    var body: some View {
        Button(action: {
            // Dokunma hissiyati olustur
            let generator = UIImpactFeedbackGenerator(style: hapticStyle)
            generator.impactOccurred()
            action()
        }) {
            HStack(spacing: 8) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                        .scaleEffect(size == .small ? 0.7 : 0.85)
                } else {
                    if let icon {
                        Image(systemName: icon)
                            .font(.system(size: size.iconSize, weight: .semibold))
                    }
                    Text(title)
                        .font(size.font)
                }
            }
            .foregroundColor(foregroundColor)
            .frame(maxWidth: .infinity)
            .frame(height: size.height)
            .padding(.horizontal, size.horizontalPadding)
            .background(backgroundView)
            .clipShape(Capsule())
            .overlay(overlayView)
            .shadow(color: glowColor.opacity(0.6), radius: glowRadius, x: 0, y: 0)
        }
        .buttonStyle(GlowButtonStyle())
        .disabled(isLoading)
        .opacity(isLoading ? 0.8 : 1.0)
    }

    // MARK: - Stil hesaplamalari

    /// Arka plan gradient veya rengi
    @ViewBuilder
    private var backgroundView: some View {
        switch style {
        case .primary:
            LinearGradient(
                colors: [Color.gmPurple, Color.gmPink],
                startPoint: .leading,
                endPoint: .trailing
            )
        case .secondary:
            Color.clear
        case .danger:
            LinearGradient(
                colors: [Color.red, Color.red.opacity(0.7)],
                startPoint: .leading,
                endPoint: .trailing
            )
        }
    }

    /// Secondary stil icin neon cerceve
    @ViewBuilder
    private var overlayView: some View {
        switch style {
        case .secondary:
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.gmPurple, Color.gmCyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 2
                )
        default:
            EmptyView()
        }
    }

    /// Yazi rengi
    private var foregroundColor: Color {
        switch style {
        case .primary: return .white
        case .secondary: return Color.gmCyan
        case .danger: return .white
        }
    }

    /// Parlama golge rengi
    private var glowColor: Color {
        switch style {
        case .primary: return Color.gmPurple
        case .secondary: return Color.gmCyan
        case .danger: return .red
        }
    }

    /// Parlama yaricapi
    private var glowRadius: CGFloat {
        switch style {
        case .primary: return 12
        case .secondary: return 8
        case .danger: return 10
        }
    }

    /// Haptic geri bildirim turu
    private var hapticStyle: UIImpactFeedbackGenerator.FeedbackStyle {
        switch style {
        case .primary: return .medium
        case .secondary: return .light
        case .danger: return .heavy
        }
    }
}

// MARK: - Basildiginda olcekleme efekti icin ozel buton stili

struct GlowButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.95 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Onizleme

#Preview("GlowButton - Tum Stiller") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 20) {
            GlowButton(title: "Find Players", icon: "gamecontroller.fill", style: .primary, size: .large) {
                print("Primary tapped")
            }

            GlowButton(title: "Edit Profile", icon: "pencil", style: .secondary, size: .medium) {
                print("Secondary tapped")
            }

            GlowButton(title: "Block User", icon: "xmark.shield.fill", style: .danger, size: .medium) {
                print("Danger tapped")
            }

            GlowButton(title: "Loading...", style: .primary, size: .medium, isLoading: true) {
                print("Loading tapped")
            }

            HStack(spacing: 12) {
                GlowButton(title: "S", style: .primary, size: .small) {}
                GlowButton(title: "M", style: .primary, size: .medium) {}
                GlowButton(title: "L", style: .primary, size: .large) {}
            }
        }
        .padding()
    }
}
