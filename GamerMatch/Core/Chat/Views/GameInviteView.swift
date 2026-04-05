import SwiftUI

// MARK: - Oyun daveti olusturucu sayfasi
// Oyun secimi, platform, mesaj ve planlanan zaman ile davet gondermeyi saglar.

struct GameInviteView: View {

    // MARK: - Ozellikler

    let match: Match
    let currentUserID: String
    let onSend: (GameInvite) -> Void

    // MARK: - Durum

    @State private var selectedGame: Game?
    @State private var selectedPlatform: GamingPlatform = .pc
    @State private var inviteMessage = ""
    @State private var useScheduledTime = false
    @State private var scheduledDate = Date().addingTimeInterval(3600)

    // MARK: - Ortam

    @Environment(\.dismiss) private var dismiss

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 24) {
                        // Oyun secimi
                        gamePickerSection

                        // Platform secimi
                        platformPickerSection

                        // Opsiyonel mesaj
                        messageSection

                        // Zamanlama
                        scheduleSection

                        // Onizleme karti
                        if selectedGame != nil {
                            previewSection
                        }

                        // Gonder butonu
                        sendSection
                    }
                    .padding()
                    .padding(.bottom, 40)
                }
                .scrollIndicators(.hidden)
            }
            .navigationTitle("chat.invite.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button(String(localized: "common.cancel")) {
                        dismiss()
                    }
                    .foregroundColor(.gmPurple)
                }
            }
        }
    }

    // MARK: - Oyun secimi bolumu

    private var gamePickerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(titleKey: "chat.invite.chooseGame", icon: "gamecontroller.fill")

            // Ortak oyunlar gridi
            LazyVGrid(
                columns: [
                    GridItem(.flexible()),
                    GridItem(.flexible())
                ],
                spacing: 10
            ) {
                ForEach(match.commonGames) { game in
                    gameSelectionCard(game: game)
                }
            }

            // Ortak oyun yoksa bilgi mesaji
            if match.commonGames.isEmpty {
                HStack {
                    Image(systemName: "info.circle.fill")
                        .foregroundColor(.gmCyan)
                    Text("chat.invite.noCommonGames")
                        .font(.caption)
                        .foregroundColor(.gmTextSecondary)
                }
                .padding()
                .frame(maxWidth: .infinity)
                .gamingCard()
            }
        }
    }

    /// Tekil oyun secim karti
    private func gameSelectionCard(game: Game) -> some View {
        let isSelected = selectedGame?.id == game.id

        return Button {
            withAnimation(.easeInOut(duration: AppConstants.Animation.quick)) {
                selectedGame = game
            }
        } label: {
            HStack(spacing: 10) {
                // Oyun ikonu
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.gmSurface)
                    .frame(width: 40, height: 40)
                    .overlay(
                        Image(systemName: game.genre.iconName)
                            .font(.system(size: 16))
                            .foregroundColor(isSelected ? .gmCyan : .gmTextSecondary)
                    )

                // Oyun adi
                Text(game.name)
                    .font(.caption.weight(.semibold))
                    .foregroundColor(.gmTextPrimary)
                    .lineLimit(1)

                Spacer()
            }
            .padding(10)
            .background(isSelected ? Color.gmPurple.opacity(0.2) : Color.gmCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.gmPurple : Color.gmBorder, lineWidth: isSelected ? 2 : 1)
            )
        }
    }

    // MARK: - Platform secimi bolumu

    private var platformPickerSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(titleKey: "chat.invite.platform", icon: "desktopcomputer")

            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 10) {
                    ForEach(availablePlatforms, id: \.self) { platform in
                        platformChip(platform: platform)
                    }
                }
            }
        }
    }

    /// Tekil platform secim yongasi
    private func platformChip(platform: GamingPlatform) -> some View {
        let isSelected = selectedPlatform == platform

        return Button {
            withAnimation(.easeInOut(duration: AppConstants.Animation.quick)) {
                selectedPlatform = platform
            }
        } label: {
            HStack(spacing: 6) {
                Image(systemName: platform.iconName)
                    .font(.system(size: 14))
                Text(platform.displayName)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(isSelected ? .white : .gmTextSecondary)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(isSelected ? Color.gmPurple : Color.gmCardBg)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .stroke(isSelected ? Color.gmPurple : Color.gmBorder, lineWidth: 1)
            )
        }
    }

    /// Secilen oyunun destekledigi platformlar veya tum platformlar
    private var availablePlatforms: [GamingPlatform] {
        if let game = selectedGame, !game.platforms.isEmpty {
            return game.platforms
        }
        return GamingPlatform.allCases
    }

    // MARK: - Mesaj bolumu

    private var messageSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(titleKey: "chat.invite.message", icon: "text.bubble.fill")

            TextField("chat.invite.messagePlaceholder", text: $inviteMessage, axis: .vertical)
                .textFieldStyle(.plain)
                .font(.subheadline)
                .foregroundColor(.gmTextPrimary)
                .padding(14)
                .background(Color.gmSurface)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gmBorder, lineWidth: 1)
                )
                .lineLimit(1...4)
        }
    }

    // MARK: - Zamanlama bolumu

    private var scheduleSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(titleKey: "chat.invite.schedule", icon: "clock.fill")

            // Zamanlanmis oyun acma/kapama
            Toggle(isOn: $useScheduledTime) {
                Text("chat.invite.scheduleToggle")
                    .font(.subheadline)
                    .foregroundColor(.gmTextPrimary)
            }
            .tint(.gmPurple)
            .padding(14)
            .background(Color.gmCardBg)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(Color.gmBorder, lineWidth: 1)
            )

            // Tarih ve saat secici
            if useScheduledTime {
                DatePicker(
                    "chat.invite.gameTime",
                    selection: $scheduledDate,
                    in: Date()...,
                    displayedComponents: [.date, .hourAndMinute]
                )
                .datePickerStyle(.graphical)
                .tint(.gmPurple)
                .colorScheme(.dark)
                .padding(14)
                .background(Color.gmCardBg)
                .clipShape(RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gmBorder, lineWidth: 1)
                )
            }
        }
    }

    // MARK: - Onizleme bolumu

    private var previewSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            sectionHeader(titleKey: "chat.invite.preview", icon: "eye.fill")

            // Davet karti onizlemesi
            VStack(alignment: .leading, spacing: 10) {
                HStack(spacing: 8) {
                    Image(systemName: "gamecontroller.fill")
                        .font(.system(size: 18))
                        .foregroundColor(.gmCyan)

                    Text("chat.bubble.gameInviteTitle")
                        .font(.subheadline.weight(.bold))
                        .foregroundColor(.white)
                }

                HStack(spacing: 10) {
                    RoundedRectangle(cornerRadius: 8)
                        .fill(Color.gmSurface)
                        .frame(width: 44, height: 44)
                        .overlay(
                            Image(systemName: selectedGame?.genre.iconName ?? "gamecontroller")
                                .font(.system(size: 18))
                                .foregroundColor(.gmPurple)
                        )

                    VStack(alignment: .leading, spacing: 2) {
                        Text(selectedGame?.name ?? "")
                            .font(.subheadline.weight(.semibold))
                            .foregroundColor(.white)

                        HStack(spacing: 4) {
                            Image(systemName: selectedPlatform.iconName)
                                .font(.caption2)
                            Text(selectedPlatform.displayName)
                                .font(.caption)
                        }
                        .foregroundColor(.gmTextSecondary)
                    }
                }

                if !inviteMessage.isEmpty {
                    Text("\"\(inviteMessage)\"")
                        .font(.caption)
                        .foregroundColor(.gmTextSecondary)
                        .italic()
                }

                if useScheduledTime {
                    HStack(spacing: 4) {
                        Image(systemName: "clock.fill")
                            .font(.caption2)
                        Text(scheduledDate.fullString)
                            .font(.caption)
                    }
                    .foregroundColor(.gmCyan)
                }
            }
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                LinearGradient(
                    colors: [.gmPurple.opacity(0.3), .gmPink.opacity(0.15)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
            )
            .clipShape(RoundedRectangle(cornerRadius: 14))
            .overlay(
                RoundedRectangle(cornerRadius: 14)
                    .stroke(Color.gmPurple.opacity(0.5), lineWidth: 1)
            )
        }
    }

    // MARK: - Gonder bolumu

    private var sendSection: some View {
        GlowButton(
            title: String(localized: "chat.invite.sendCTA"),
            icon: "paperplane.fill",
            style: .primary,
            size: .large,
            isLoading: false
        ) {
            guard let game = selectedGame else { return }
            guard let receiverID = match.otherUserID(currentUserID: currentUserID) else { return }

            let invite = GameInvite(
                id: UUID().uuidString,
                senderID: currentUserID,
                receiverID: receiverID,
                game: game,
                platform: selectedPlatform,
                message: inviteMessage.isEmpty ? nil : inviteMessage,
                scheduledTime: useScheduledTime ? scheduledDate : nil,
                status: .pending,
                createdAt: Date()
            )

            onSend(invite)
            dismiss()
        }
        .disabled(selectedGame == nil)
        .opacity(selectedGame == nil ? 0.5 : 1.0)
    }

    // MARK: - Yardimci gorunumler

    /// Bolum basligi
    private func sectionHeader(titleKey: LocalizedStringKey, icon: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(.gmPurple)

            Text(titleKey)
                .font(.subheadline.weight(.bold))
                .foregroundColor(.gmTextPrimary)
        }
    }
}

// MARK: - Onizleme

#Preview("GameInviteView") {
    GameInviteView(
        match: .preview,
        currentUserID: "user-001"
    ) { invite in
        print("Davet gonderildi: \(invite.game.name)")
    }
    .preferredColorScheme(.dark)
}

#Preview("GameInviteView - Bos Oyun") {
    GameInviteView(
        match: Match(
            id: "empty-match",
            users: ["user-001", "user-002"],
            commonGames: [],
            compatibilityScore: 70.0,
            matchedAt: Date(),
            lastMessage: nil,
            isActive: true,
            gameInviteSent: false
        ),
        currentUserID: "user-001"
    ) { _ in }
    .preferredColorScheme(.dark)
}
