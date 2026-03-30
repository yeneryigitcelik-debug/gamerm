import SwiftUI

// MARK: - Kesfet / Swipe Ana Ekrani
// Profil kartlarini swipe ile gosterir, begeni/gecme/super like butonlari ve swipe hakki sayaci icerir.

struct DiscoverView: View {

    // MARK: - Ozellikler

    @StateObject private var viewModel: MatchingViewModel
    let currentUser: User

    /// Kart suruklenme durumu
    @State private var dragOffset: CGSize = .zero

    /// Suruklenme sirasinda kart ustunde gosterilen overlay turu
    @State private var swipeOverlay: SwipeOverlayType = .none

    /// Eslesme sonrasi mesajlasma ekranina yonlendirme icin kullanici
    @State private var navigateToChatWithUser: User?

    /// Oyun daveti gosterme icin kullanici
    @State private var showGameInviteForUser: User?

    /// Bildirimler ekranini gosterme durumu
    @State private var showNotifications = false

    // MARK: - Baslatma

    init(currentUser: User, matchingService: MatchingServiceProtocol = MatchingService()) {
        self.currentUser = currentUser
        self._viewModel = StateObject(
            wrappedValue: MatchingViewModel(matchingService: matchingService)
        )
    }

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                // Arka plan
                Color.gmDarkBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Navigasyon cubugu
                    navigationBar
                        .padding(.horizontal, 16)
                        .padding(.top, 8)

                    // Swipe hakki sayaci
                    if !currentUser.isPremium {
                        swipeCounter
                            .padding(.top, 8)
                    }

                    // Kart alani
                    ZStack {
                        if viewModel.isLoading {
                            loadingView
                        } else if !viewModel.hasMoreProfiles {
                            emptyStateView
                        } else {
                            cardStack
                        }
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .padding(.horizontal, 12)
                    .padding(.top, 8)

                    // Alt buton satiri
                    if viewModel.hasMoreProfiles && !viewModel.isLoading {
                        actionButtons
                            .padding(.horizontal, 24)
                            .padding(.bottom, 16)
                            .padding(.top, 8)
                    }
                }

                // Hata mesaji
                if let error = viewModel.errorMessage {
                    errorBanner(message: error)
                        .frame(maxHeight: .infinity, alignment: .top)
                        .padding(.top, 100)
                        .transition(.move(edge: .top).combined(with: .opacity))
                        .onAppear {
                            DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                                withAnimation { viewModel.errorMessage = nil }
                            }
                        }
                }
            }
            .overlay {
                // Eslesme popup
                if viewModel.showMatchPopup, let matchedUser = viewModel.matchedUser {
                    MatchPopupView(
                        matchedUser: matchedUser,
                        commonGames: viewModel.matchedCommonGames,
                        compatibilityScore: viewModel.matchedCompatibilityScore,
                        onSendMessage: {
                            // Eslesen kullaniciyi sakla ve popup'i kapat, sonra sohbete yonlendir
                            let user = matchedUser
                            viewModel.dismissMatchPopup()
                            navigateToChatWithUser = user
                        },
                        onSendGameInvite: {
                            // Eslesen kullaniciyi sakla ve popup'i kapat, sonra oyun daveti goster
                            let user = matchedUser
                            viewModel.dismissMatchPopup()
                            showGameInviteForUser = user
                        },
                        onDismiss: {
                            viewModel.dismissMatchPopup()
                        }
                    )
                    .transition(.opacity.combined(with: .scale(scale: 0.8)))
                }
            }
            .sheet(isPresented: $viewModel.showFilters) {
                FiltersView(preferences: currentUser.preferences) { updatedPreferences in
                    Task {
                        // Guncel tercihleri Firebase'e kaydet
                        let profileService = ProfileService()
                        try? await profileService.updatePreferences(
                            userID: currentUser.id,
                            preferences: updatedPreferences
                        )
                        // Yeni tercihlerle profilleri yeniden yukle
                        await viewModel.loadProfiles(for: currentUser)
                    }
                }
            }
            // Eslesen kullaniciyla sohbet ekranina yonlendirme
            .sheet(item: $navigateToChatWithUser) { user in
                NavigationStack {
                    ChatRoomView(
                        match: Match(
                            id: "\(currentUser.id)_\(user.id)",
                            users: [currentUser.id, user.id],
                            commonGames: viewModel.commonGames(for: user, currentUser: currentUser),
                            compatibilityScore: viewModel.compatibilityScore(for: user, currentUser: currentUser),
                            matchedAt: Date(),
                            lastMessage: nil,
                            isActive: true,
                            gameInviteSent: false
                        ),
                        currentUserID: currentUser.id
                    )
                }
            }
            // Oyun daveti sheet'i
            .sheet(item: $showGameInviteForUser) { user in
                GameInviteView(
                    match: Match(
                        id: "\(currentUser.id)_\(user.id)",
                        users: [currentUser.id, user.id],
                        commonGames: viewModel.commonGames(for: user, currentUser: currentUser),
                        compatibilityScore: viewModel.compatibilityScore(for: user, currentUser: currentUser),
                        matchedAt: Date(),
                        lastMessage: nil,
                        isActive: true,
                        gameInviteSent: false
                    ),
                    currentUserID: currentUser.id
                ) { invite in
                    // Oyun daveti gonderildi
                    HapticManager.success()
                }
            }
            // Bildirimler ekranina navigasyon
            .navigationDestination(isPresented: $showNotifications) {
                NotificationsView()
            }
        }
        .task {
            await viewModel.loadProfiles(for: currentUser)
        }
        .refreshable {
            await viewModel.loadProfiles(for: currentUser)
        }
    }

    // MARK: - Navigasyon cubugu

    private var navigationBar: some View {
        HStack {
            // Filtre butonu
            Button {
                viewModel.showFilters = true
            } label: {
                Image(systemName: "slider.horizontal.3")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.gmTextSecondary)
                    .frame(width: 40, height: 40)
                    .background(Color.gmSurface)
                    .clipShape(Circle())
            }

            Spacer()

            // Logo
            HStack(spacing: 6) {
                Image(systemName: "gamecontroller.fill")
                    .font(.title3)
                    .foregroundColor(.gmPurple)

                Text("GamerMatch")
                    .font(.title2.weight(.heavy))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.gmPurple, .gmPink],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            }

            Spacer()

            // Bildirim butonu
            Button {
                showNotifications = true
            } label: {
                Image(systemName: "bell.fill")
                    .font(.title3.weight(.semibold))
                    .foregroundColor(.gmTextSecondary)
                    .frame(width: 40, height: 40)
                    .background(Color.gmSurface)
                    .clipShape(Circle())
            }
        }
    }

    // MARK: - Swipe hakki sayaci

    private var swipeCounter: some View {
        HStack(spacing: 6) {
            Image(systemName: "hand.draw.fill")
                .font(.caption2)
                .foregroundColor(.gmPurple)

            Text("Swipe hakkin: \(viewModel.remainingSwipes)")
                .font(.caption.weight(.semibold))
                .foregroundColor(.gmTextSecondary)

            if viewModel.remainingSuperLikes > 0 {
                Text("|")
                    .foregroundColor(.gmBorder)
                    .font(.caption)

                Image(systemName: "star.fill")
                    .font(.caption2)
                    .foregroundColor(.gmOrange)

                Text("\(viewModel.remainingSuperLikes)")
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmOrange)
            }
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 6)
        .background(Color.gmSurface.opacity(0.6))
        .clipShape(Capsule())
    }

    // MARK: - Kart yigini

    private var cardStack: some View {
        ZStack {
            // Arka plandaki kartlar (sonraki 2 profil)
            ForEach(
                Array(viewModel.potentialMatches
                    .enumerated()
                    .dropFirst(viewModel.currentIndex)
                    .prefix(3)
                    .reversed()),
                id: \.element.id
            ) { index, user in
                let offset = index - viewModel.currentIndex
                let isTopCard = offset == 0

                ProfileCardView(
                    user: user,
                    compatibilityScore: viewModel.compatibilityScore(
                        for: user,
                        currentUser: currentUser
                    )
                )
                .scaleEffect(isTopCard ? 1.0 : 1.0 - Double(offset) * 0.04)
                .offset(y: isTopCard ? 0 : CGFloat(offset) * 8)
                .opacity(isTopCard ? 1.0 : max(1.0 - Double(offset) * 0.25, 0.5))
                .zIndex(Double(100 - offset))
                .allowsHitTesting(isTopCard)
                .overlay {
                    if isTopCard {
                        swipeOverlayBadge
                    }
                }
                .offset(x: isTopCard ? dragOffset.width : 0)
                .rotationEffect(
                    isTopCard
                        ? .degrees(Double(dragOffset.width / 20))
                        : .zero
                )
                .gesture(isTopCard ? dragGesture : nil)
            }
        }
    }

    // MARK: - Suruklenme hareketi

    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { gesture in
                dragOffset = gesture.translation

                // Overlay turunu belirle
                if dragOffset.width > 50 {
                    swipeOverlay = .like
                } else if dragOffset.width < -50 {
                    swipeOverlay = .nope
                } else if dragOffset.height < -80 {
                    swipeOverlay = .superLike
                } else {
                    swipeOverlay = .none
                }
            }
            .onEnded { gesture in
                let threshold: CGFloat = 120
                let verticalThreshold: CGFloat = -150

                if gesture.translation.width > threshold {
                    // Saga kaydir - begeni
                    performSwipeRight()
                } else if gesture.translation.width < -threshold {
                    // Sola kaydir - gecme
                    performSwipeLeft()
                } else if gesture.translation.height < verticalThreshold {
                    // Yukari kaydir - super like
                    performSuperLike()
                } else {
                    // Yetersiz hareket - geri don
                    withAnimation(.spring(response: 0.4, dampingFraction: 0.7)) {
                        dragOffset = .zero
                        swipeOverlay = .none
                    }
                }
            }
    }

    // MARK: - Swipe overlay rozeti

    private var swipeOverlayBadge: some View {
        ZStack {
            switch swipeOverlay {
            case .like:
                swipeBadge(
                    text: "LIKE",
                    color: .gmGreen,
                    icon: "heart.fill",
                    rotation: -15
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
                .padding(.top, 40)
                .padding(.leading, 24)

            case .nope:
                swipeBadge(
                    text: "NOPE",
                    color: .gmRed,
                    icon: "xmark",
                    rotation: 15
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                .padding(.top, 40)
                .padding(.trailing, 24)

            case .superLike:
                swipeBadge(
                    text: "SUPER",
                    color: .gmOrange,
                    icon: "star.fill",
                    rotation: 0
                )
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)

            case .none:
                EmptyView()
            }
        }
        .allowsHitTesting(false)
    }

    private func swipeBadge(
        text: String,
        color: Color,
        icon: String,
        rotation: Double
    ) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.title2.weight(.bold))
            Text(text)
                .font(.title.weight(.heavy))
        }
        .foregroundColor(color)
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color, lineWidth: 4)
        )
        .rotationEffect(.degrees(rotation))
        .opacity(min(abs(dragOffset.width) / CGFloat(100), 1))
    }

    // MARK: - Aksiyon butonlari

    private var actionButtons: some View {
        HStack(spacing: 20) {
            // Nope butonu (X, kirmizi)
            ActionCircleButton(
                icon: "xmark",
                color: .gmRed,
                size: 56
            ) {
                performSwipeLeft()
            }

            // Super Like butonu (yildiz, turuncu)
            ActionCircleButton(
                icon: "star.fill",
                color: .gmOrange,
                size: 48
            ) {
                performSuperLike()
            }

            // Oyun Daveti butonu (gamecontroller, cam gobegi)
            ActionCircleButton(
                icon: "gamecontroller.fill",
                color: .gmCyan,
                size: 48
            ) {
                // Suanki profil icin oyun daveti sayfasini goster
                if let profile = viewModel.currentProfile {
                    showGameInviteForUser = profile
                }
                HapticManager.light()
            }

            // Like butonu (kalp, yesil)
            ActionCircleButton(
                icon: "heart.fill",
                color: .gmGreen,
                size: 56
            ) {
                performSwipeRight()
            }
        }
    }

    // MARK: - Bos durum gorunumu

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            // Animasyonlu oyun kontrolcusu ikonu
            Image(systemName: "gamecontroller.fill")
                .font(.system(size: 64))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .symbolEffect(.pulse, options: .repeating)

            Text("Yeni oyuncular yukleniyor...")
                .font(.title3.weight(.semibold))
                .foregroundColor(.white)

            Text("Yakinindaki tum profilleri gordun.\nBirazdan yeni oyuncular gelecek!")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)

            Button {
                Task {
                    await viewModel.loadProfiles(for: currentUser)
                }
            } label: {
                HStack(spacing: 8) {
                    Image(systemName: "arrow.clockwise")
                    Text("Yenile")
                }
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.gmPurple)
                .padding(.horizontal, 24)
                .padding(.vertical, 12)
                .background(Color.gmPurple.opacity(0.15))
                .clipShape(Capsule())
            }
            .padding(.top, 8)
        }
        .padding(32)
    }

    // MARK: - Yukleniyor gorunumu

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                .scaleEffect(1.5)

            Text("Profiller yukleniyor...")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
        }
    }

    // MARK: - Hata banneri

    private func errorBanner(message: String) -> some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.gmOrange)

            Text(message)
                .font(.caption.weight(.medium))
                .foregroundColor(.white)

            Spacer()

            Button {
                withAnimation { viewModel.errorMessage = nil }
            } label: {
                Image(systemName: "xmark")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.gmTextSecondary)
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color.gmSurface)
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .padding(.horizontal, 16)
    }

    // MARK: - Swipe islemleri

    private func performSwipeRight() {
        guard let profile = viewModel.currentProfile else { return }

        withAnimation(.easeOut(duration: 0.3)) {
            dragOffset = CGSize(width: 500, height: 0)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dragOffset = .zero
            swipeOverlay = .none
            Task {
                await viewModel.swipeRight(on: profile, currentUser: currentUser)
            }
        }
    }

    private func performSwipeLeft() {
        guard let profile = viewModel.currentProfile else { return }

        withAnimation(.easeOut(duration: 0.3)) {
            dragOffset = CGSize(width: -500, height: 0)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dragOffset = .zero
            swipeOverlay = .none
            Task {
                await viewModel.swipeLeft(on: profile, currentUser: currentUser)
            }
        }
    }

    private func performSuperLike() {
        guard let profile = viewModel.currentProfile else { return }

        withAnimation(.easeOut(duration: 0.3)) {
            dragOffset = CGSize(width: 0, height: -600)
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            dragOffset = .zero
            swipeOverlay = .none
            Task {
                await viewModel.superLike(on: profile, currentUser: currentUser)
            }
        }
    }
}

// MARK: - Swipe overlay turu

private enum SwipeOverlayType {
    case like
    case nope
    case superLike
    case none
}

// MARK: - Dairesel aksiyon butonu

struct ActionCircleButton: View {
    let icon: String
    let color: Color
    var size: CGFloat = 56
    let action: () -> Void

    @State private var isPressed = false

    var body: some View {
        Button {
            action()
        } label: {
            Image(systemName: icon)
                .font(.system(size: size * 0.38, weight: .bold))
                .foregroundColor(color)
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(Color.gmCardBg)
                        .overlay(
                            Circle()
                                .stroke(color.opacity(0.3), lineWidth: 2)
                        )
                        .shadow(
                            color: color.opacity(0.4),
                            radius: 8,
                            x: 0,
                            y: 0
                        )
                )
        }
        .buttonStyle(ActionButtonStyle())
    }
}

// MARK: - Aksiyon butonu animasyon stili

private struct ActionButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.85 : 1.0)
            .animation(.easeInOut(duration: 0.15), value: configuration.isPressed)
    }
}

// MARK: - Onizleme

#Preview("DiscoverView") {
    DiscoverView(
        currentUser: User.preview,
        matchingService: MockMatchingService()
    )
    .preferredColorScheme(.dark)
}

#Preview("DiscoverView - Bos Durum") {
    let emptyService = EmptyMockMatchingService()
    DiscoverView(
        currentUser: User.preview,
        matchingService: emptyService
    )
    .preferredColorScheme(.dark)
}

// MARK: - Bos sonuc mock servisi

private class EmptyMockMatchingService: MatchingServiceProtocol {
    func fetchPotentialMatches(for user: User) async throws -> [User] { [] }
    func swipeRight(currentUserID: String, targetUserID: String) async throws -> Bool { false }
    func swipeLeft(currentUserID: String, targetUserID: String) async throws {}
    func superLike(currentUserID: String, targetUserID: String) async throws -> Bool { false }
    func calculateCompatibility(user1: User, user2: User) -> Double { 0 }
    func undoLastSwipe(userID: String) async throws {}
}
