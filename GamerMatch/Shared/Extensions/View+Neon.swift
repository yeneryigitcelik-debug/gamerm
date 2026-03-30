import SwiftUI

// MARK: - Neon glow efektleri ve gaming gorunum degistiricileri
extension View {

    /// Neon parlama efekti uygular
    /// - Parameters:
    ///   - color: Parlama rengi (varsayilan: gmPurple)
    ///   - radius: Parlama yaricapi (varsayilan: 10)
    func neonGlow(color: Color = .gmPurple, radius: CGFloat = 10) -> some View {
        self
            .shadow(color: color.opacity(0.6), radius: radius / 2, x: 0, y: 0)
            .shadow(color: color.opacity(0.3), radius: radius, x: 0, y: 0)
    }

    /// Gaming kart stilini uygular (arka plan, kenarlık, kose yuvarlama)
    func gamingCard() -> some View {
        self
            .background(Color.gmCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.gmBorder, lineWidth: 1)
            )
    }

    /// Glassmorphism (cam efekti) uygular
    func glassEffect() -> some View {
        self
            .background(.ultraThinMaterial)
            .clipShape(RoundedRectangle(cornerRadius: 16))
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.white.opacity(0.15), lineWidth: 1)
            )
    }

    /// Neon renkte kenarlik ekler
    /// - Parameters:
    ///   - color: Kenarlik rengi (varsayilan: gmPurple)
    ///   - width: Kenarlik kalinligi (varsayilan: 1)
    func neonBorder(color: Color = .gmPurple, width: CGFloat = 1) -> some View {
        self
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(color, lineWidth: width)
            )
            .shadow(color: color.opacity(0.4), radius: 4, x: 0, y: 0)
    }

    /// Animasyonlu cok renkli gradient kenarlik
    /// - Parameter colors: Gradient renkleri (varsayilan: mor, pembe, cam gobegi)
    func animatedBorder(colors: [Color] = [.gmPurple, .gmPink, .gmCyan]) -> some View {
        self.modifier(AnimatedBorderModifier(colors: colors))
    }

    /// Shimmer (parlama) yukleme efekti
    func shimmer() -> some View {
        self.modifier(ShimmerModifier())
    }
}

// MARK: - Animasyonlu kenarlik ViewModifier
private struct AnimatedBorderModifier: ViewModifier {
    let colors: [Color]
    @State private var rotation: Double = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        AngularGradient(
                            gradient: Gradient(colors: colors + [colors.first ?? .gmPurple]),
                            center: .center,
                            angle: .degrees(rotation)
                        ),
                        lineWidth: 2
                    )
            )
            .onAppear {
                withAnimation(
                    .linear(duration: 3)
                    .repeatForever(autoreverses: false)
                ) {
                    rotation = 360
                }
            }
    }
}

// MARK: - Shimmer efekti ViewModifier
struct ShimmerModifier: ViewModifier {
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                LinearGradient(
                    colors: [
                        .clear,
                        Color.white.opacity(0.15),
                        .clear
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
                .offset(x: phase)
                .mask(content)
            )
            .onAppear {
                withAnimation(
                    .linear(duration: 1.5)
                    .repeatForever(autoreverses: false)
                ) {
                    phase = UIScreen.main.bounds.width
                }
            }
    }
}
