import SwiftUI

// MARK: - LFG (Looking For Group) Pano Gorunumu
// Kullanicilarin takim arkadasi bulmak icin gonderi olusturup gorebildigi ana ekran.
// Filtreler, gonderi kartlari, olusturma formu ve katilma aksiyonlarini icerir.

struct LFGBoardView: View {

    // MARK: - Ozellikler

    @StateObject private var viewModel = SocialViewModel()

    /// Mevcut oturum acmis kullanicinin ID'si
    let currentUserID: String

    // MARK: - Govde

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.gmDarkBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Filtre cubugu
                filterBar

                // Icerik alani
                if viewModel.isLoading && viewModel.lfgPosts.isEmpty {
                    loadingView
                } else if viewModel.lfgPosts.isEmpty {
                    emptyStateView
                } else {
                    postListView
                }
            }

            // Gonderi olusturma butonu (sag alt kose)
            createPostFAB
                .padding(.trailing, 20)
                .padding(.bottom, 20)
        }
        .navigationTitle("lfg.title")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if viewModel.hasActiveFilters {
                    Button {
                        Task { await viewModel.clearFilters() }
                    } label: {
                        Text("common.clear")
                            .font(.subheadline.weight(.medium))
                            .foregroundColor(.gmPurple)
                    }
                }
            }
        }
        .sheet(isPresented: $viewModel.showCreatePost) {
            CreateLFGPostSheet(viewModel: viewModel, currentUserID: currentUserID)
        }
        .alert("common.error", isPresented: .constant(viewModel.errorMessage != nil)) {
            Button("common.ok") { viewModel.errorMessage = nil }
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
        .task {
            await viewModel.loadLFGPosts()
        }
    }

    // MARK: - Filtre cubugu

    private var filterBar: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 10) {
                // Oyun filtresi
                filterChip(
                    title: viewModel.selectedGame?.name ?? String(localized: "lfg.filter.game"),
                    icon: "gamecontroller.fill",
                    isActive: viewModel.selectedGame != nil
                ) {
                    // Oyun secim aksiyonu — gercek uygulamada bir picker acilir
                    viewModel.selectedGame = viewModel.selectedGame == nil ? Game.preview : nil
                    Task { await viewModel.loadLFGPosts() }
                }

                // Platform filtresi
                Menu {
                    Button("common.seeAll") {
                        viewModel.selectedPlatform = nil
                        Task { await viewModel.loadLFGPosts() }
                    }
                    ForEach(GamingPlatform.allCases, id: \.self) { platform in
                        Button {
                            viewModel.selectedPlatform = platform
                            Task { await viewModel.loadLFGPosts() }
                        } label: {
                            Label(platform.displayName, systemImage: platform.iconName)
                        }
                    }
                } label: {
                    filterChipLabel(
                        title: viewModel.selectedPlatform?.displayName ?? String(localized: "lfg.filter.platform"),
                        icon: viewModel.selectedPlatform?.iconName ?? "display",
                        isActive: viewModel.selectedPlatform != nil
                    )
                }

                // Zaman filtresi
                Menu {
                    Button("common.seeAll") {
                        viewModel.selectedTimeSlot = nil
                        Task { await viewModel.loadLFGPosts() }
                    }
                    ForEach(TimeSlot.allCases, id: \.self) { slot in
                        Button {
                            viewModel.selectedTimeSlot = slot
                            Task { await viewModel.loadLFGPosts() }
                        } label: {
                            Label(slot.displayName, systemImage: slot.iconName)
                        }
                    }
                } label: {
                    filterChipLabel(
                        title: viewModel.selectedTimeSlot?.displayName.components(separatedBy: " ").first ?? String(localized: "lfg.filter.time"),
                        icon: viewModel.selectedTimeSlot?.iconName ?? "clock.fill",
                        isActive: viewModel.selectedTimeSlot != nil
                    )
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .background(Color.gmCardBg.opacity(0.5))
    }

    // MARK: - Filtre chip buton bileşeni

    private func filterChip(
        title: String,
        icon: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            filterChipLabel(title: title, icon: icon, isActive: isActive)
        }
    }

    private func filterChipLabel(
        title: String,
        icon: String,
        isActive: Bool
    ) -> some View {
        HStack(spacing: 6) {
            Image(systemName: icon)
                .font(.system(size: 12, weight: .semibold))
            Text(title)
                .font(.caption.weight(.semibold))
        }
        .foregroundColor(isActive ? .white : .gmTextSecondary)
        .padding(.horizontal, 14)
        .padding(.vertical, 8)
        .background(
            isActive
                ? AnyShapeStyle(LinearGradient(colors: [.gmPurple, .gmPink], startPoint: .leading, endPoint: .trailing))
                : AnyShapeStyle(Color.gmSurface)
        )
        .clipShape(Capsule())
        .overlay(
            Capsule()
                .strokeBorder(isActive ? Color.clear : Color.gmBorder, lineWidth: 1)
        )
    }

    // MARK: - Gonderi listesi

    private var postListView: some View {
        ScrollView {
            LazyVStack(spacing: 16) {
                ForEach(viewModel.lfgPosts) { post in
                    lfgPostCard(post: post)
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
        }
        .refreshable {
            await viewModel.loadLFGPosts()
        }
    }

    // MARK: - LFG gonderi karti

    private func lfgPostCard(post: LFGPost) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Ust satir: Oyun + Platform
            HStack {
                GameBadgeView(game: post.game)

                Spacer()

                // Platform rozeti
                HStack(spacing: 4) {
                    Image(systemName: post.platform.iconName)
                        .font(.system(size: 11, weight: .semibold))
                    Text(post.platform.displayName)
                        .font(.caption2.weight(.semibold))
                }
                .foregroundColor(.gmCyan)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.gmCyan.opacity(0.12))
                .clipShape(Capsule())
            }

            // Baslik
            Text(post.title)
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
                .lineLimit(2)

            // Aciklama
            Text(post.description)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .lineLimit(2)

            // Yazar bilgisi
            HStack(spacing: 8) {
                AvatarView(imageURL: nil, size: 28, isOnline: true)

                Text(LocalizedStringKey(post.authorID == currentUserID ? "lfg.author.you" : "lfg.author.player"))
                    .font(.caption.weight(.medium))
                    .foregroundColor(.gmTextSecondary)

                Spacer()

                // Rank gereksinimleri (varsa)
                if let rank = post.rankRequirement {
                    HStack(spacing: 3) {
                        Image(systemName: "shield.checkered")
                            .font(.system(size: 10))
                        Text(rank)
                            .font(.caption2.weight(.bold))
                    }
                    .foregroundColor(.gmOrange)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.gmOrange.opacity(0.12))
                    .clipShape(Capsule())
                }
            }

            Divider()
                .background(Color.gmBorder)

            // Alt satir: Slot durumu + Zaman + Aksiyon
            HStack(spacing: 12) {
                // Slot durumu
                VStack(alignment: .leading, spacing: 4) {
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 11))
                        Text(String(format: String(localized: "lfg.slots.label"), post.slotsDisplayString))
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundColor(post.isFull ? .gmRed : .gmTextPrimary)

                    // Slot ilerleme cubugu
                    GeometryReader { geometry in
                        ZStack(alignment: .leading) {
                            Capsule()
                                .fill(Color.gmSurface)
                                .frame(height: 4)

                            Capsule()
                                .fill(
                                    LinearGradient(
                                        colors: post.isFull ? [.gmRed, .gmRed] : [.gmPurple, .gmPink],
                                        startPoint: .leading,
                                        endPoint: .trailing
                                    )
                                )
                                .frame(
                                    width: geometry.size.width * CGFloat(post.slotsFilled) / CGFloat(max(post.slotsTotal, 1)),
                                    height: 4
                                )
                        }
                    }
                    .frame(height: 4)
                }
                .frame(maxWidth: 120)

                // Zaman bilgisi
                scheduledTimeBadge(for: post)

                Spacer()

                // Katil/Ayril butonu
                actionButton(for: post)
            }
        }
        .padding(16)
        .background(Color.gmCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gmBorder, lineWidth: 1)
        )
        .contextMenu {
            if post.authorID == currentUserID {
                Button(role: .destructive) {
                    Task { await viewModel.deletePost(post) }
                } label: {
                    Label("lfg.deletePost", systemImage: "trash.fill")
                }
            }
        }
    }

    // MARK: - Planlanan zaman rozeti

    private func scheduledTimeBadge(for post: LFGPost) -> some View {
        Group {
            if let scheduledTime = post.scheduledTime {
                let isToday = Calendar.current.isDateInToday(scheduledTime)
                let isSoon = scheduledTime.timeIntervalSinceNow < 3600 && scheduledTime.timeIntervalSinceNow > 0

                HStack(spacing: 4) {
                    Image(systemName: isSoon ? "bolt.fill" : "clock.fill")
                        .font(.system(size: 10))
                    if isSoon {
                        Text("lfg.time.soon")
                            .font(.caption2.weight(.bold))
                    } else if isToday {
                        Text(String(format: String(localized: "lfg.time.today"), scheduledTime.timeString))
                            .font(.caption2.weight(.semibold))
                    } else {
                        Text(scheduledTime.dateString)
                            .font(.caption2.weight(.semibold))
                    }
                }
                .foregroundColor(isSoon ? .gmGreen : .gmTextSecondary)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background((isSoon ? Color.gmGreen : Color.gmSurface).opacity(0.15))
                .clipShape(Capsule())
            } else {
                HStack(spacing: 4) {
                    Image(systemName: "bolt.fill")
                        .font(.system(size: 10))
                    Text("lfg.time.now")
                        .font(.caption2.weight(.bold))
                }
                .foregroundColor(.gmGreen)
                .padding(.horizontal, 8)
                .padding(.vertical, 5)
                .background(Color.gmGreen.opacity(0.15))
                .clipShape(Capsule())
            }
        }
    }

    // MARK: - Gonderi aksiyon butonu

    @ViewBuilder
    private func actionButton(for post: LFGPost) -> some View {
        let isParticipant = post.participants.contains(currentUserID)
        let isAuthor = post.authorID == currentUserID
        let isJoining = viewModel.joiningPostID == post.id

        if isAuthor {
            // Yazar ise kucuk etiket goster
            Text("lfg.action.yours")
                .font(.caption2.weight(.bold))
                .foregroundColor(.gmPurple)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.gmPurple.opacity(0.15))
                .clipShape(Capsule())
        } else if isParticipant {
            // Zaten katilmissa ayril butonu
            Button {
                Task { await viewModel.leavePost(post, userID: currentUserID) }
            } label: {
                HStack(spacing: 4) {
                    if isJoining {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .gmRed))
                            .scaleEffect(0.6)
                    } else {
                        Image(systemName: "xmark")
                            .font(.system(size: 10, weight: .bold))
                    }
                    Text("lfg.action.leave")
                        .font(.caption.weight(.bold))
                }
                .foregroundColor(.gmRed)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(Color.gmRed.opacity(0.12))
                .clipShape(Capsule())
                .overlay(
                    Capsule()
                        .strokeBorder(Color.gmRed.opacity(0.3), lineWidth: 1)
                )
            }
            .disabled(isJoining)
        } else {
            // Katilma butonu
            Button {
                Task { await viewModel.joinPost(post, userID: currentUserID) }
            } label: {
                HStack(spacing: 4) {
                    if isJoining {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(0.6)
                    } else {
                        Image(systemName: "person.badge.plus")
                            .font(.system(size: 10, weight: .bold))
                    }
                    Text("lfg.action.join")
                        .font(.caption.weight(.bold))
                }
                .foregroundColor(.white)
                .padding(.horizontal, 14)
                .padding(.vertical, 8)
                .background(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(Capsule())
                .shadow(color: .gmPurple.opacity(0.4), radius: 6, x: 0, y: 0)
            }
            .disabled(post.isFull || isJoining)
            .opacity(post.isFull ? 0.5 : 1.0)
        }
    }

    // MARK: - Gonderi olusturma FAB

    private var createPostFAB: some View {
        Button {
            viewModel.showCreatePost = true
        } label: {
            Image(systemName: "plus")
                .font(.system(size: 22, weight: .bold))
                .foregroundColor(.white)
                .frame(width: 56, height: 56)
                .background(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .clipShape(Circle())
                .shadow(color: .gmPurple.opacity(0.6), radius: 12, x: 0, y: 4)
        }
        .buttonStyle(GlowButtonStyle())
    }

    // MARK: - Yukleme gorunumu

    private var loadingView: some View {
        VStack(spacing: 16) {
            Spacer()
            ProgressView()
                .progressViewStyle(CircularProgressViewStyle(tint: .gmPurple))
                .scaleEffect(1.2)
            Text("lfg.loading")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
            Spacer()
        }
    }

    // MARK: - Bos durum gorunumu

    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()

            Image(systemName: "person.3.fill")
                .font(.system(size: 48))
                .foregroundColor(.gmPurple.opacity(0.5))

            Text("lfg.empty.title")
                .font(.title3.weight(.bold))
                .foregroundColor(.white)

            Text("lfg.empty.message")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)

            GlowButton(
                title: String(localized: "lfg.create"),
                icon: "plus.circle.fill",
                style: .primary,
                size: .medium
            ) {
                viewModel.showCreatePost = true
            }
            .padding(.horizontal, 60)

            Spacer()
        }
    }
}

// MARK: - LFG Gonderi Olusturma Sayfasi

struct CreateLFGPostSheet: View {

    // MARK: - Ozellikler

    @ObservedObject var viewModel: SocialViewModel
    let currentUserID: String

    @Environment(\.dismiss) private var dismiss

    @State private var title = ""
    @State private var description = ""
    @State private var selectedGame: Game = .preview
    @State private var selectedPlatform: GamingPlatform = .pc
    @State private var slotsTotal: Int = 5
    @State private var hasScheduledTime = false
    @State private var scheduledDate = Date().addingTimeInterval(3600)
    @State private var rankRequirement = ""

    // MARK: - Govde

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Oyun secimi
                        formSection(title: "lfg.form.game") {
                            GameBadgeView(game: selectedGame)
                        }

                        // Platform secimi
                        formSection(title: "lfg.form.platform") {
                            Picker("lfg.form.platform", selection: $selectedPlatform) {
                                ForEach(GamingPlatform.allCases, id: \.self) { platform in
                                    Label(platform.displayName, systemImage: platform.iconName)
                                        .tag(platform)
                                }
                            }
                            .pickerStyle(.menu)
                            .tint(.gmPurple)
                        }

                        // Baslik
                        formSection(title: "lfg.form.title") {
                            TextField("lfg.form.title.placeholder", text: $title)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Aciklama
                        formSection(title: "lfg.form.description") {
                            TextField("lfg.form.description.placeholder", text: $description, axis: .vertical)
                                .lineLimit(3...6)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Oyuncu sayisi
                        formSection(title: "lfg.form.playerCount") {
                            HStack(spacing: 16) {
                                ForEach([2, 3, 4, 5, 6, 10], id: \.self) { count in
                                    Button {
                                        slotsTotal = count
                                    } label: {
                                        Text("\(count)")
                                            .font(.subheadline.weight(.bold))
                                            .foregroundColor(slotsTotal == count ? .white : .gmTextSecondary)
                                            .frame(width: 40, height: 40)
                                            .background(
                                                slotsTotal == count
                                                    ? AnyShapeStyle(LinearGradient(colors: [.gmPurple, .gmPink], startPoint: .topLeading, endPoint: .bottomTrailing))
                                                    : AnyShapeStyle(Color.gmSurface)
                                            )
                                            .clipShape(Circle())
                                            .overlay(
                                                Circle()
                                                    .strokeBorder(slotsTotal == count ? Color.clear : Color.gmBorder, lineWidth: 1)
                                            )
                                    }
                                }
                            }
                        }

                        // Planlanan zaman
                        formSection(title: "lfg.form.time") {
                            VStack(spacing: 12) {
                                Toggle("lfg.form.scheduleToggle", isOn: $hasScheduledTime)
                                    .tint(.gmPurple)
                                    .foregroundColor(.gmTextSecondary)

                                if hasScheduledTime {
                                    DatePicker(
                                        "lfg.form.dateTime",
                                        selection: $scheduledDate,
                                        in: Date()...,
                                        displayedComponents: [.date, .hourAndMinute]
                                    )
                                    .datePickerStyle(.compact)
                                    .tint(.gmPurple)
                                    .colorScheme(.dark)
                                }
                            }
                        }

                        // Rank gereksinimi
                        formSection(title: "lfg.form.rankRequirement") {
                            TextField("lfg.form.rankRequirement.placeholder", text: $rankRequirement)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Olustur butonu
                        GlowButton(
                            title: String(localized: "lfg.create"),
                            icon: "paperplane.fill",
                            style: .primary,
                            size: .large,
                            isLoading: viewModel.isCreating
                        ) {
                            Task {
                                await viewModel.createPost(
                                    game: selectedGame,
                                    platform: selectedPlatform,
                                    title: title,
                                    description: description,
                                    slots: slotsTotal,
                                    scheduledTime: hasScheduledTime ? scheduledDate : nil,
                                    rankRequirement: rankRequirement.isEmpty ? nil : rankRequirement
                                )
                            }
                        }
                        .disabled(title.isEmpty || description.isEmpty)
                        .opacity(title.isEmpty || description.isEmpty ? 0.5 : 1.0)
                        .padding(.top, 8)
                    }
                    .padding(20)
                }
            }
            .navigationTitle("lfg.post.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("common.cancel") { dismiss() }
                        .foregroundColor(.gmTextSecondary)
                }
            }
        }
        .presentationDetents([.large])
        .presentationDragIndicator(.visible)
    }

    // MARK: - Form bolumu sablonu

    private func formSection<Content: View>(
        title: LocalizedStringKey,
        @ViewBuilder content: () -> Content
    ) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.gmTextSecondary)

            content()
        }
    }
}

// MARK: - Gaming metin alani stili

struct GamingTextFieldStyle: TextFieldStyle {
    func _body(configuration: TextField<_Label>) -> some View {
        configuration
            .padding(14)
            .background(Color.gmSurface)
            .foregroundColor(.white)
            .clipShape(RoundedRectangle(cornerRadius: 12))
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .strokeBorder(Color.gmBorder, lineWidth: 1)
            )
    }
}

// MARK: - Onizleme

#Preview("LFG Board - Dolu") {
    NavigationStack {
        LFGBoardView(currentUserID: "user-001")
    }
    .preferredColorScheme(.dark)
}

#Preview("LFG Board - Bos") {
    NavigationStack {
        LFGBoardView(currentUserID: "user-001")
    }
    .preferredColorScheme(.dark)
}

#Preview("Gonderi Olustur") {
    CreateLFGPostSheet(
        viewModel: SocialViewModel(),
        currentUserID: "user-001"
    )
    .preferredColorScheme(.dark)
}
