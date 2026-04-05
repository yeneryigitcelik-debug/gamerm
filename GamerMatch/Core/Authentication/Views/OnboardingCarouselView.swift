import SwiftUI

// MARK: - Ilk acilis karsilama akisi (4 sayfali carousel)
// Kullanici kaydolmadan once uygulamanin dort ana pilotunu tanitan, kayarak gezilebilen ekran.
// Her sayfa kendi gradient arka plani, parlama efektli ikonu ve animasyonlu girisiyle gelir.

struct OnboardingCarouselView: View {

    // MARK: - Bagliliklar

    /// Akis tamamlandiginda cagrilacak kapanis islevi.
    var onComplete: () -> Void

    // MARK: - Durum

    @State private var currentPage: Int = 0
    @State private var appearedPages: Set<Int> = [0]

    // MARK: - Sayfa verileri

    private var pages: [OnboardingPage] {
        [
            OnboardingPage(
                icon: "magnifyingglass.circle.fill",
                iconColors: [.gmCyan, .gmPurple],
                accentColor: .gmCyan,
                title: String(localized: "onboarding.page1.title"),
                description: String(localized: "onboarding.page1.desc")
            ),
            OnboardingPage(
                icon: "heart.circle.fill",
                iconColors: [.gmPink, .gmPurple],
                accentColor: .gmPink,
                title: String(localized: "onboarding.page2.title"),
                description: String(localized: "onboarding.page2.desc")
            ),
            OnboardingPage(
                icon: "gamecontroller.fill",
                iconColors: [.gmPurple, .gmCyan],
                accentColor: .gmPurple,
                title: String(localized: "onboarding.page3.title"),
                description: String(localized: "onboarding.page3.desc")
            ),
            OnboardingPage(
                icon: "person.crop.circle.badge.checkmark",
                iconColors: [.gmOrange, .gmPink],
                accentColor: .gmOrange,
                title: String(localized: "onboarding.page4.title"),
                description: String(localized: "onboarding.page4.desc")
            )
        ]
    }

    // MARK: - Govde

    var body: some View {
        ZStack {
            backgroundView

            VStack(spacing: 0) {
                topBar
                    .padding(.top, Theme.Spacing.xs)

                TabView(selection: $currentPage) {
                    ForEach(pages.indices, id: \.self) { index in
                        pageContent(pages[index], index: index)
                            .tag(index)
                    }
                }
                .tabViewStyle(.page(indexDisplayMode: .never))
                .animation(Theme.Motion.standard, value: currentPage)

                bottomBar
                    .padding(.bottom, Theme.Spacing.xxxl)
            }
        }
        .onChange(of: currentPage) { _, newValue in
            HapticManager.selection()
            appearedPages.insert(newValue)
        }
    }

    // MARK: - Arka plan

    private var backgroundView: some View {
        ZStack {
            Color.gmDarkBg
                .ignoresSafeArea()

            // Aktif sayfa vurgusu - yumusak gradient parlama
            Circle()
                .fill(pages[currentPage].accentColor.opacity(0.18))
                .frame(width: 380, height: 380)
                .blur(radius: 110)
                .offset(x: -60, y: -180)
                .animation(.easeInOut(duration: 0.8), value: currentPage)

            Circle()
                .fill(pages[currentPage].iconColors.last?.opacity(0.12) ?? .clear)
                .frame(width: 300, height: 300)
                .blur(radius: 90)
                .offset(x: 120, y: 260)
                .animation(.easeInOut(duration: 0.8), value: currentPage)
        }
    }

    // MARK: - Ust bar (Atla)

    private var topBar: some View {
        HStack {
            Spacer()

            if currentPage < pages.count - 1 {
                Button {
                    HapticManager.light()
                    onComplete()
                } label: {
                    Text("onboarding.skip")
                        .font(GMFont.labelMedium)
                        .foregroundColor(.gmTextTertiary)
                        .padding(.horizontal, Theme.Spacing.md)
                        .padding(.vertical, Theme.Spacing.xs)
                }
                .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
        .frame(height: 44)
        .animation(Theme.Motion.fast, value: currentPage)
    }

    // MARK: - Sayfa icerigi

    private func pageContent(_ page: OnboardingPage, index: Int) -> some View {
        let isAppeared = appearedPages.contains(index)

        return VStack(spacing: Theme.Spacing.xxl) {
            Spacer()

            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: page.iconColors.map { $0.opacity(0.25) } + [.clear],
                            center: .center,
                            startRadius: 10,
                            endRadius: 100
                        )
                    )
                    .frame(width: 200, height: 200)

                Circle()
                    .stroke(
                        LinearGradient(
                            colors: page.iconColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: Theme.Stroke.thick
                    )
                    .frame(width: 140, height: 140)

                Image(systemName: page.icon)
                    .font(.system(size: 60, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: page.iconColors,
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
            .neonGlow(color: page.accentColor, radius: 24)
            .scaleEffect(isAppeared ? 1.0 : 0.7)
            .opacity(isAppeared ? 1.0 : 0.0)
            .animation(.spring(response: 0.55, dampingFraction: 0.72).delay(0.05), value: isAppeared)

            VStack(spacing: Theme.Spacing.md) {
                Text(page.title)
                    .font(GMFont.displayMedium)
                    .foregroundColor(.gmTextPrimary)
                    .multilineTextAlignment(.center)
                    .offset(y: isAppeared ? 0 : 16)
                    .opacity(isAppeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.45).delay(0.15), value: isAppeared)

                Text(page.description)
                    .font(GMFont.bodyLarge)
                    .foregroundColor(.gmTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(5)
                    .padding(.horizontal, Theme.Spacing.xl)
                    .offset(y: isAppeared ? 0 : 16)
                    .opacity(isAppeared ? 1 : 0)
                    .animation(.easeOut(duration: 0.45).delay(0.25), value: isAppeared)
            }

            Spacer()
            Spacer()
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }

    // MARK: - Alt bar (nokta gostergesi + ileri/baslayalim)

    private var bottomBar: some View {
        VStack(spacing: Theme.Spacing.xxl) {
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
                        .animation(Theme.Motion.bouncy, value: currentPage)
                }
            }

            if currentPage == pages.count - 1 {
                GlowButton(
                    title: String(localized: "onboarding.getStarted"),
                    icon: "arrow.right.circle.fill",
                    style: .primary,
                    size: .large
                ) {
                    HapticManager.success()
                    onComplete()
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .transition(.scale.combined(with: .opacity))
            } else {
                GlowButton(
                    title: String(localized: "onboarding.next"),
                    icon: "arrow.right",
                    style: .secondary,
                    size: .large
                ) {
                    withAnimation(Theme.Motion.bouncy) {
                        currentPage += 1
                    }
                }
                .padding(.horizontal, Theme.Spacing.xl)
                .transition(.scale.combined(with: .opacity))
            }
        }
        .animation(.spring(response: 0.45, dampingFraction: 0.82), value: currentPage)
    }
}

// MARK: - Sayfa veri modeli

private struct OnboardingPage {
    let icon: String
    let iconColors: [Color]
    let accentColor: Color
    let title: String
    let description: String
}

// MARK: - Onizleme

#Preview {
    OnboardingCarouselView {
        print("Onboarding completed")
    }
    .preferredColorScheme(.dark)
}
