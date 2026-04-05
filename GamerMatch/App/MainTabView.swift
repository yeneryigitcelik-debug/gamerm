import SwiftUI

struct MainTabView: View {
    @State private var selectedTab: Tab = .discover
    @EnvironmentObject var authViewModel: AuthViewModel
    @StateObject private var matchingVM = MatchingViewModel()
    @StateObject private var chatVM = ChatViewModel()
    @StateObject private var profileVM = ProfileViewModel()
    @StateObject private var socialVM = SocialViewModel()

    /// Ilk giristen sonra rehberli turun gosterilip gosterilmedigini takip eder.
    @AppStorage("hasSeenTutorial") private var hasSeenTutorial: Bool = false

    enum Tab: String, CaseIterable {
        case discover, matches, lfg, chat, profile

        var title: LocalizedStringKey {
            switch self {
            case .discover: "tab.discover"
            case .matches: "tab.matches"
            case .lfg: "tab.lfg"
            case .chat: "tab.chat"
            case .profile: "tab.profile"
            }
        }

        var icon: String {
            switch self {
            case .discover: "gamecontroller.fill"
            case .matches: "heart.fill"
            case .lfg: "person.3.fill"
            case .chat: "bubble.left.and.bubble.right.fill"
            case .profile: "person.crop.circle.fill"
            }
        }
    }

    var body: some View {
        ZStack {
            TabView(selection: $selectedTab) {
                if let user = authViewModel.currentUser {
                    DiscoverView(currentUser: user)
                        .tag(Tab.discover)
                        .tabItem {
                            Label(Tab.discover.title, systemImage: Tab.discover.icon)
                        }
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.gmDarkBg)
                        .tag(Tab.discover)
                        .tabItem {
                            Label(Tab.discover.title, systemImage: Tab.discover.icon)
                        }
                }

                NavigationStack {
                    ChatListView()
                        .environmentObject(chatVM)
                }
                .tag(Tab.matches)
                .tabItem {
                    Label(Tab.matches.title, systemImage: Tab.matches.icon)
                }

                NavigationStack {
                    LFGBoardView(currentUserID: authViewModel.currentUser?.id ?? "")
                        .environmentObject(socialVM)
                }
                .tag(Tab.lfg)
                .tabItem {
                    Label(Tab.lfg.title, systemImage: Tab.lfg.icon)
                }

                NavigationStack {
                    ChatListView()
                        .environmentObject(chatVM)
                }
                .tag(Tab.chat)
                .tabItem {
                    Label(Tab.chat.title, systemImage: Tab.chat.icon)
                }

                NavigationStack {
                    MyProfileView()
                        .environmentObject(profileVM)
                }
                .tag(Tab.profile)
                .tabItem {
                    Label(Tab.profile.title, systemImage: Tab.profile.icon)
                }
            }
            .tint(.gmPurple)
            .onAppear {
                configureTabBarAppearance()
            }

            // Ilk giriste coach marks gosterimi
            if !hasSeenTutorial {
                TutorialHostView {
                    withAnimation(Theme.Motion.standard) {
                        hasSeenTutorial = true
                    }
                }
                .transition(.opacity)
            }
        }
        .animation(Theme.Motion.standard, value: hasSeenTutorial)
    }

    private func configureTabBarAppearance() {
        let appearance = UITabBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(Color.gmDarkBg)

        let itemAppearance = UITabBarItemAppearance()
        itemAppearance.normal.iconColor = .gray
        itemAppearance.normal.titleTextAttributes = [.foregroundColor: UIColor.gray]
        itemAppearance.selected.iconColor = UIColor(Color.gmPurple)
        itemAppearance.selected.titleTextAttributes = [.foregroundColor: UIColor(Color.gmPurple)]

        appearance.stackedLayoutAppearance = itemAppearance
        appearance.inlineLayoutAppearance = itemAppearance
        appearance.compactInlineLayoutAppearance = itemAppearance

        UITabBar.appearance().standardAppearance = appearance
        UITabBar.appearance().scrollEdgeAppearance = appearance
    }
}

#Preview {
    MainTabView()
        .environmentObject(AuthViewModel())
}
