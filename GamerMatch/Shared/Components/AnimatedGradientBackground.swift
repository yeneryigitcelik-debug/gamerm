import SwiftUI

// MARK: - Animasyonlu gradient arka plan
// Koyu oyun temasinda yavas hareket eden gradient arka plan.
// Giris ekranlari ve eslesme popup'lari icin kullanilir.
// TimelineView ile surekli ve yumusak renk gecisi saglar.

struct AnimatedGradientBackground: View {

    // MARK: - Animasyon durumu

    @State private var animationPhase: CGFloat = 0

    // MARK: - Yapilandirma

    /// Animasyon dongusunun suresi (saniye)
    var cycleDuration: Double = 8.0

    /// Gradient opakligi (ince bir ipucu seviyesinde tutulur)
    var intensity: Double = 1.0

    // MARK: - Govde

    var body: some View {
        TimelineView(.animation) { timeline in
            let elapsed = timeline.date.timeIntervalSince1970
            let phase = elapsed.truncatingRemainder(dividingBy: cycleDuration) / cycleDuration

            Canvas { context, size in
                // Temel koyu arka plan katmani
                let backgroundRect = CGRect(origin: .zero, size: size)
                context.fill(Path(backgroundRect), with: .color(Color.gmDarkBg))

                // Animasyonlu gradient katmanlari
                drawGradientLayer(
                    context: context,
                    size: size,
                    phase: phase,
                    colors: [
                        Color.gmPurple.opacity(0.15 * intensity),
                        Color.clear
                    ],
                    center: primaryCenter(for: phase, in: size),
                    radius: size.width * 0.7
                )

                drawGradientLayer(
                    context: context,
                    size: size,
                    phase: phase,
                    colors: [
                        Color.gmPink.opacity(0.08 * intensity),
                        Color.clear
                    ],
                    center: secondaryCenter(for: phase, in: size),
                    radius: size.width * 0.6
                )

                drawGradientLayer(
                    context: context,
                    size: size,
                    phase: phase,
                    colors: [
                        Color.gmCyan.opacity(0.05 * intensity),
                        Color.clear
                    ],
                    center: tertiaryCenter(for: phase, in: size),
                    radius: size.width * 0.5
                )
            }
        }
        .ignoresSafeArea()
    }

    // MARK: - Gradient katmani cizimi

    /// Radyal gradient katmani cizer
    private func drawGradientLayer(
        context: GraphicsContext,
        size: CGSize,
        phase: Double,
        colors: [Color],
        center: CGPoint,
        radius: CGFloat
    ) {
        let gradient = Gradient(colors: colors)
        let shading = GraphicsContext.Shading.radialGradient(
            gradient,
            center: center,
            startRadius: 0,
            endRadius: radius
        )
        let rect = CGRect(origin: .zero, size: size)
        context.fill(Path(rect), with: shading)
    }

    // MARK: - Hareket hesaplamalari

    /// Birincil gradient merkezinin konumu (yavas dairesel hareket)
    private func primaryCenter(for phase: Double, in size: CGSize) -> CGPoint {
        let angle = phase * 2 * .pi
        let x = size.width * 0.5 + cos(angle) * size.width * 0.2
        let y = size.height * 0.3 + sin(angle) * size.height * 0.15
        return CGPoint(x: x, y: y)
    }

    /// Ikincil gradient merkezinin konumu (ters yonde hareket)
    private func secondaryCenter(for phase: Double, in size: CGSize) -> CGPoint {
        let angle = phase * 2 * .pi * -1 + .pi / 3
        let x = size.width * 0.6 + cos(angle) * size.width * 0.15
        let y = size.height * 0.7 + sin(angle) * size.height * 0.1
        return CGPoint(x: x, y: y)
    }

    /// Ucuncu gradient merkezinin konumu (yavasce yukari asagi)
    private func tertiaryCenter(for phase: Double, in size: CGSize) -> CGPoint {
        let angle = phase * 2 * .pi * 0.5 + .pi
        let x = size.width * 0.3 + cos(angle) * size.width * 0.1
        let y = size.height * 0.5 + sin(angle) * size.height * 0.2
        return CGPoint(x: x, y: y)
    }
}

// MARK: - Kullanim kolayligi icin View modifier

extension View {

    /// Animasyonlu gradient arka plan ekler
    func animatedGradientBackground(
        cycleDuration: Double = 8.0,
        intensity: Double = 1.0
    ) -> some View {
        self.background(
            AnimatedGradientBackground(
                cycleDuration: cycleDuration,
                intensity: intensity
            )
        )
    }
}

// MARK: - Onizleme

#Preview("AnimatedGradientBackground") {
    ZStack {
        AnimatedGradientBackground()

        VStack(spacing: 16) {
            Text("GamerMatch")
                .font(.largeTitle.weight(.black))
                .foregroundStyle(
                    LinearGradient(
                        colors: [Color.gmPurple, Color.gmPink, Color.gmCyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )

            Text("Find Your Player Two")
                .font(.title3)
                .foregroundColor(Color.gmTextSecondary)
        }
    }
}
