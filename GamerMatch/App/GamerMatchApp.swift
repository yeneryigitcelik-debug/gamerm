import SwiftUI

@main
struct GamerMatchApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    @StateObject private var authViewModel = AuthViewModel()
    @StateObject private var networkMonitor = NetworkMonitor()

    /// Ilk acilisin gosterilip gosterilmedigini takip eder.
    @AppStorage("hasSeenOnboarding") private var hasSeenOnboarding = false

    var body: some Scene {
        WindowGroup {
            Group {
                switch authViewModel.authState {
                case .unauthenticated:
                    if hasSeenOnboarding {
                        LoginView()
                    } else {
                        OnboardingCarouselView {
                            withAnimation(Theme.Motion.standard) {
                                hasSeenOnboarding = true
                            }
                        }
                    }
                case .onboarding:
                    GamerProfileSetupView()
                case .authenticated:
                    MainTabView()
                }
            }
            .environmentObject(authViewModel)
            .environmentObject(networkMonitor)
            .preferredColorScheme(.dark)
        }
    }
}
