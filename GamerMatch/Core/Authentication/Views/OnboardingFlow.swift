import SwiftUI

// MARK: - Hosgeldin karsilama akisi
// 3 sayfalik carousel ile uygulamanin ozelliklerini tanitir.
// Oyun tabanli eslestirme, takim bulma ve gercek baglantilar anlatilir.

struct OnboardingFlow: View {

    // MARK: - Ortam ve durum

    @EnvironmentObject var authViewModel: AuthViewModel

    @State private var currentPage = 0
    @State private var animateContent = false

    /// Onboarding tamamlandiginda cagrilacak aksiyon
    var onComplete: () -> Void

    // MARK: - Sayfa verileri

    private let pages: [OnboardingPage] = [
        OnboardingPage(
            icon: "heart.circle.fill",
            iconColors: [.gmPink, .gmPurple],
            title: "Oyuncu Esini Bul",
            description: "Oyun zevklerine, platformlarina ve oyun tarzina gore sana en uygun oyunculari kesifet. Ortak oyunlar uzerinden anlami baglantilar kur.",
            accentColor: .gmPink
        ),
        OnboardingPage(
            icon: "person.3.fill",
            iconColors: [.gmCyan, .gmPurple],
            title: "Birlikte Oyna",
            description: "Duo partner, raid takimi veya ranked arkadasi bul. LFG sistemiyle aninda oyun grubu olustur ve birlikte oyna.",
            accentColor: .gmCyan
        ),
        OnboardingPage(
            icon: "sparkles",
            iconColors: [.gmPurple, .gmPink, .gmCyan],
            title: "Gercek Baglantilar",
            description: "Oyun arkadasligindan gercek hayata. Ortak tutkular uzerine kurulu kalici iliskiler ve arkadasliklar edin.",
            accentColor: .gmPurple
        )
    ]

    // MARK: - Govde

    var body: some View {
        ZStack {
            // Arka plan
            backgroundView

            VStack(spacing: 0) {
                // Atla butonu
                skipButton
                    .padding(.top, 8)

                // Sayfa icerigi
                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        pageContent(pages[index])
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(.easeInOut(duration: 0.3), value: currentPage)

                // Alt kisim: nokta gostergesi ve butonlar
                bottomSection
                    .padding(.bottom, 40)
            }
        }
    }

    // MARK: - Arka plan

    private var backgroundView: some View {
        ZStack {
            Color.gmDarkBg
                .ignoresSafeArea()

            // Dinamik gradient daireler — aktif sayfaya gore renk degisir
            Circle()
                .fill(pages[currentPage].accentColor.opacity(0.12))
                .frame(width: 350, height: 350)
                .blur(radius: 90)
                .offset(y: -100)
                .animation(.easeInOut(duration: 0.8), value: currentPage)

            Circle()
                .fill(Color.gmPurple.opacity(0.08))
                .frame(width: 250, height: 250)
                .blur(radius: 70)
                .offset(x: 120, y: 300)
        }
    }

    // MARK: - Atla butonu

    private var skipButton: some View {
        HStack {
            Spacer()

            if currentPage < pages.count - 1 {
                Button {
                    onComplete()
                } label: {
                    Text("Atla")
                        .font(.subheadline.weight(.medium))
                        .foregroundColor(.gmTextTertiary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                }
                .transition(.opacity)
            }
        }
        .padding(.horizontal, 20)
        .frame(height: 44)
        .animation(.easeInOut(duration: 0.2), value: currentPage)
    }

    // MARK: - Sayfa icerigi

    private func pageContent(_ page: OnboardingPage) -> some View {
        VStack(spacing: 32) {
            Spacer()

            // Ikon
            ZStack {
                // Parlama arka plani
                Circle()
                    .fill(
                        RadialGradient(
                            colors: page.iconColors.map { $0.opacity(0.2) } + [.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)

                // Dis halka
                Circle()
                    .stroke(
                        LinearGradient(
                            colors: page.iconColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 2
                    )
                    .frame(width: 130, height: 130)

                // Ikon
                Image(systemName: page.icon)
                    .font(.system(size: 52, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: page.iconColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .neonGlow(color: page.accentColor, radius: 20)

            // Baslik ve aciklama
            VStack(spacing: 16) {
                Text(page.title)
                    .font(.system(size: 28, weight: .bold))
                    .foregroundColor(.gmTextPrimary)
                    .multilineTextAlignment(.center)

                Text(page.description)
                    .font(.body)
                    .foregroundColor(.gmTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, 24)
            }

            Spacer()
            Spacer()
        }
        .padding(.horizontal, 20)
    }

    // MARK: - Alt bolum

    private var bottomSection: some View {
        VStack(spacing: 28) {
            // Nokta gostergeleri
            HStack(spacing: 10) {
                ForEach(pages.indices, id: \.self) { index in
                    Capsule()
                        .fill(
                            index == currentPage
                                ? AnyShapeStyle(
                                    LinearGradient(
                                        colors: pages[currentPage].iconColors,
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                  )
                                : AnyShapeStyle(Color.gmBorder)
                        )
                        .frame(
                            width: index == currentPage ? 28 : 8,
                            height: 8
                        )
                        .animation(.spring(response: 0.35), value: currentPage)
                }
            }

            // Ileri / Baslayalim butonu
            if currentPage == pages.count - 1 {
                // Son sayfa — Baslayalim butonu
                GlowButton(
                    title: "Baslayalim",
                    icon: "arrow.right.circle.fill",
                    style: .primary,
                    size: .large
                ) {
                    onComplete()
                }
                .padding(.horizontal, 24)
                .transition(.scale.combined(with: .opacity))
            } else {
                // Ileri butonu
                GlowButton(
                    title: "Ileri",
                    icon: "arrow.right",
                    style: .secondary,
                    size: .medium
                ) {
                    withAnimation(.spring(response: 0.35)) {
                        currentPage += 1
                    }
                }
                .padding(.horizontal, 24)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.4), value: currentPage)
    }
}

// MARK: - Onboarding sayfa veri modeli

private struct OnboardingPage {
    let icon: String
    let iconColors: [Color]
    let title: String
    let description: String
    let accentColor: Color
}

// MARK: - Onizleme

#Preview {
    OnboardingFlow {
        print("Onboarding tamamlandi")
    }
    .environmentObject(AuthViewModel())
}
