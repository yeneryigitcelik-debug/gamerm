import SwiftUI

// MARK: - XP ilerleme cubugu
// Seviye, mevcut XP ve hedef XP bilgilerini gradient dolgulu yatay cubukla gosterir.
// Degisikliklerde animasyonlu dolgu ve parlama efekti icerir.

struct XPProgressBar: View {

    // MARK: - Ozellikler

    /// Mevcut XP miktari
    let currentXP: Int

    /// Bir sonraki seviye icin gereken XP
    let requiredXP: Int

    /// Kullanicinin mevcut seviyesi
    let level: Int

    // MARK: - Animasyon durumu

    @State private var animatedProgress: CGFloat = 0
    @State private var isGlowing = false

    // MARK: - Govde

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Ust bilgi satiri: seviye unvani ve XP metni
            HStack {
                levelTitleView
                Spacer()
                xpText
            }

            // Ilerleme cubugu
            HStack(spacing: 10) {
                levelBadge
                progressBar
            }
        }
        .onAppear {
            // Goruntulendiginde animasyonla dolgu baslar
            animateProgress()
        }
        .onChange(of: currentXP) { _, _ in
            // XP degistiginde animasyonu yeniden baslat
            animateProgress()
        }
    }

    // MARK: - Alt gorunumler

    /// Seviye unvan metni
    private var levelTitleView: some View {
        Text(AppConstants.Level.title(for: level))
            .font(.caption.weight(.bold))
            .foregroundColor(Color.gmPurple)
            .textCase(.uppercase)
    }

    /// XP bilgi metni
    private var xpText: some View {
        HStack(spacing: 2) {
            Text("\(currentXP)")
                .foregroundColor(Color.gmTextPrimary)
                .fontWeight(.bold)

            Text("/")
                .foregroundColor(Color.gmTextSecondary)

            Text("\(requiredXP) XP")
                .foregroundColor(Color.gmTextSecondary)
        }
        .font(.caption)
    }

    /// Seviye rozeti (cubuk solunda)
    private var levelBadge: some View {
        Text("\(level)")
            .font(.system(size: 14, weight: .heavy, design: .rounded))
            .foregroundColor(.white)
            .frame(width: 30, height: 30)
            .background(
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.gmPurple, Color.gmPink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            )
            .clipShape(Circle())
            .shadow(color: Color.gmPurple.opacity(0.5), radius: 4)
    }

    /// Ilerleme cubugu
    private var progressBar: some View {
        GeometryReader { geometry in
            ZStack(alignment: .leading) {
                // Arka plan cubugu
                Capsule()
                    .fill(Color.gmSurface)
                    .frame(height: barHeight)

                // Dolgulu kisim (gradient + parlama)
                Capsule()
                    .fill(
                        LinearGradient(
                            colors: [Color.gmPurple, Color.gmPink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(
                        width: max(filledWidth(in: geometry.size.width), barHeight),
                        height: barHeight
                    )
                    .shadow(color: Color.gmPurple.opacity(isGlowing ? 0.7 : 0.3), radius: isGlowing ? 8 : 3)
                    .overlay(shimmerOverlay(width: geometry.size.width))
            }
        }
        .frame(height: barHeight)
        .onAppear {
            // Parlama animasyonunu baslat
            withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                isGlowing = true
            }
        }
    }

    /// Dolgulu kisim uzerindeki isiltili katman
    private func shimmerOverlay(width: CGFloat) -> some View {
        Capsule()
            .fill(
                LinearGradient(
                    colors: [
                        .white.opacity(0),
                        .white.opacity(0.15),
                        .white.opacity(0)
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: barHeight)
    }

    // MARK: - Hesaplamalar

    /// Ilerleme orani (0.0 - 1.0)
    private var progress: CGFloat {
        guard requiredXP > 0 else { return 0 }
        return CGFloat(currentXP) / CGFloat(requiredXP)
    }

    /// Cubuk yuksekligi
    private var barHeight: CGFloat { 12 }

    /// Dolgulu kismin genisligi
    private func filledWidth(in totalWidth: CGFloat) -> CGFloat {
        return totalWidth * animatedProgress
    }

    /// Ilerleme animasyonunu baslat
    private func animateProgress() {
        withAnimation(.easeOut(duration: 0.8)) {
            animatedProgress = min(progress, 1.0)
        }
    }
}

// MARK: - Onizleme

#Preview("XPProgressBar - Cesitli Seviyeler") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 24) {
            Text("XP Ilerleme Cubugu")
                .font(.headline)
                .foregroundColor(.white)

            // Baslangic seviyesi
            XPProgressBar(currentXP: 50, requiredXP: 500, level: 1)

            // Orta seviye
            XPProgressBar(currentXP: 1250, requiredXP: 2000, level: 5)

            // Yuksek seviye
            XPProgressBar(currentXP: 4800, requiredXP: 5000, level: 10)

            // Neredeyse seviye atlama
            XPProgressBar(currentXP: 14500, requiredXP: 15000, level: 20)

            // Efsanevi seviye
            XPProgressBar(currentXP: 420, requiredXP: 2000, level: 50)
        }
        .padding()
    }
}
