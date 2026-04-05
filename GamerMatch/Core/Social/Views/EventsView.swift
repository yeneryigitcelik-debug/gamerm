import SwiftUI

// MARK: - Etkinlikler Gorunum Modeli
// Etkinlik listeleme, filtreleme, katilma/ayrilma ve olusturma islemlerini yonetir.

@MainActor
class EventViewModel: ObservableObject {

    // MARK: - Yayinlanan ozellikler

    /// Yaklasan etkinlik listesi
    @Published var upcomingEvents: [GamingEvent] = []

    /// Kullanicinin katildigi etkinlikler
    @Published var myEvents: [GamingEvent] = []

    /// Gecmis etkinlikler
    @Published var pastEvents: [GamingEvent] = []

    /// Secili etkinlik turu filtresi
    @Published var selectedEventType: EventType?

    /// Aktif sekme indeksi (0: Yaklasan, 1: Etkinliklerim, 2: Gecmis)
    @Published var selectedTab: Int = 0

    /// Veri yukleniyor mu
    @Published var isLoading = false

    /// Katilma/ayrilma sureci icin yukleniyor durumu (etkinlik ID'sine gore)
    @Published var joiningEventID: String?

    /// Etkinlik olusturma formu gorunur mu
    @Published var showCreateEvent = false

    /// Etkinlik detay sayfasi gorunur mu
    @Published var selectedEvent: GamingEvent?

    /// Gosterilecek hata mesaji
    @Published var errorMessage: String?

    /// Basarili islem mesaji
    @Published var successMessage: String?

    // MARK: - Bagimliliklar

    private let eventService: EventServiceProtocol

    // MARK: - Baslatma

    init(eventService: EventServiceProtocol = EventService()) {
        self.eventService = eventService
    }

    // MARK: - Filtrelenmis etkinlik listesi

    /// Tur filtresine gore filtrelenmis yaklasan etkinlikler
    var filteredUpcomingEvents: [GamingEvent] {
        guard let type = selectedEventType else { return upcomingEvents }
        return upcomingEvents.filter { $0.eventType == type }
    }

    /// Tur filtresine gore filtrelenmis kendi etkinlikler
    var filteredMyEvents: [GamingEvent] {
        guard let type = selectedEventType else { return myEvents }
        return myEvents.filter { $0.eventType == type }
    }

    /// Tur filtresine gore filtrelenmis gecmis etkinlikler
    var filteredPastEvents: [GamingEvent] {
        guard let type = selectedEventType else { return pastEvents }
        return pastEvents.filter { $0.eventType == type }
    }

    // MARK: - Veri Yukleme

    /// Tum etkinlikleri yukler
    func loadEvents() async {
        isLoading = true
        errorMessage = nil

        async let upcoming: () = loadUpcomingEvents()
        async let my: () = loadMyEvents()
        async let past: () = loadPastEvents()

        _ = await (upcoming, my, past)

        isLoading = false
    }

    /// Yaklasan etkinlikleri yukler
    private func loadUpcomingEvents() async {
        do {
            upcomingEvents = try await eventService.fetchUpcomingEvents()
        } catch {
            // Preview modunda ornek veri kullan
            if upcomingEvents.isEmpty {
                upcomingEvents = GamingEvent.previewList
            }
        }
    }

    /// Kullanicinin etkinliklerini yukler
    private func loadMyEvents() async {
        guard let userID = FirebaseManager.shared.currentUserID else {
            return
        }

        do {
            myEvents = try await eventService.fetchMyEvents(userID: userID)
        } catch {
            // Sessizce devam et
        }
    }

    /// Gecmis etkinlikleri yukler
    private func loadPastEvents() async {
        do {
            pastEvents = try await eventService.fetchPastEvents()
        } catch {
            // Sessizce devam et
        }
    }

    // MARK: - Etkinlik Islemleri

    /// Etkinlige katilir
    func joinEvent(_ event: GamingEvent) async {
        guard let userID = FirebaseManager.shared.currentUserID else {
            errorMessage = String(localized: "events.error.joinSignIn")
            return
        }

        joiningEventID = event.id
        errorMessage = nil

        do {
            try await eventService.joinEvent(eventID: event.id, userID: userID)
            successMessage = String(format: String(localized: "events.success.joined"), event.title)
            await loadEvents()
        } catch {
            errorMessage = error.localizedDescription
        }

        joiningEventID = nil
    }

    /// Etkinlikten ayrilir
    func leaveEvent(_ event: GamingEvent) async {
        guard let userID = FirebaseManager.shared.currentUserID else {
            errorMessage = String(localized: "events.error.leaveSignIn")
            return
        }

        joiningEventID = event.id
        errorMessage = nil

        do {
            try await eventService.leaveEvent(eventID: event.id, userID: userID)
            successMessage = String(format: String(localized: "events.success.left"), event.title)
            await loadEvents()
        } catch {
            errorMessage = error.localizedDescription
        }

        joiningEventID = nil
    }

    /// Etkinligi iptal eder
    func cancelEvent(_ event: GamingEvent) async {
        guard let userID = FirebaseManager.shared.currentUserID else { return }

        do {
            try await eventService.cancelEvent(eventID: event.id, hostID: userID)
            successMessage = String(format: String(localized: "events.success.cancelled"), event.title)
            await loadEvents()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Etkinlik icin hatirlatma kurar
    func setReminder(_ event: GamingEvent) async {
        guard let userID = FirebaseManager.shared.currentUserID else { return }

        do {
            try await eventService.setReminder(eventID: event.id, userID: userID)
            successMessage = String(localized: "events.success.reminderSet")
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Yeni etkinlik olusturur
    func createEvent(
        title: String,
        description: String,
        eventType: EventType,
        game: Game?,
        platform: GamingPlatform?,
        maxParticipants: Int,
        teamSize: Int?,
        startDate: Date,
        endDate: Date?,
        isRecurring: Bool,
        recurringSchedule: String?,
        prizeDescription: String?,
        rankRequirement: String?,
        entryFee: Int?,
        rules: String?
    ) async {
        guard let userID = FirebaseManager.shared.currentUserID else {
            errorMessage = String(localized: "events.error.createSignIn")
            return
        }

        isLoading = true
        errorMessage = nil

        let event = GamingEvent(
            id: UUID().uuidString,
            title: title,
            description: description,
            game: game,
            eventType: eventType,
            platform: platform,
            hostID: userID,
            hostName: "Ben",
            participants: [userID],
            maxParticipants: maxParticipants,
            teamSize: teamSize,
            startDate: startDate,
            endDate: endDate,
            isActive: true,
            isRecurring: isRecurring,
            recurringSchedule: recurringSchedule,
            prizeDescription: prizeDescription,
            rankRequirement: rankRequirement,
            entryFee: entryFee,
            coverImageURL: nil,
            rules: rules,
            createdAt: Date()
        )

        do {
            try await eventService.createEvent(event)
            showCreateEvent = false
            successMessage = String(localized: "events.success.created")
            await loadEvents()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}

// MARK: - Etkinlikler Gorunumu

struct EventsView: View {

    @StateObject private var viewModel = EventViewModel()
    @State private var showCreateSheet = false

    // Mevcut kullanici ID'si (katilim butonlarini belirlemek icin)
    private var currentUserID: String? {
        FirebaseManager.shared.currentUserID
    }

    // MARK: - Govde

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            Color.gmDarkBg.ignoresSafeArea()

            VStack(spacing: 0) {
                // Sekme secici
                tabSelector

                // Tur filtre cipleri
                typeFilterChips

                // Icerik
                ScrollView {
                    LazyVStack(spacing: 16) {
                        switch viewModel.selectedTab {
                        case 0:
                            upcomingContent
                        case 1:
                            myEventsContent
                        case 2:
                            pastContent
                        default:
                            EmptyView()
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .padding(.bottom, 80)
                }
                .refreshable {
                    await viewModel.loadEvents()
                }
            }

            // FAB — Yeni etkinlik olustur
            createEventFAB
        }
        .navigationTitle("events.title")
        .navigationBarTitleDisplayMode(.large)
        .task {
            await viewModel.loadEvents()
        }
        .sheet(isPresented: $showCreateSheet) {
            CreateEventSheet(viewModel: viewModel)
        }
        .sheet(item: $viewModel.selectedEvent) { event in
            EventDetailSheet(event: event, viewModel: viewModel)
        }
        .alert("common.error", isPresented: .init(
            get: { viewModel.errorMessage != nil },
            set: { if !$0 { viewModel.errorMessage = nil } }
        )) {
            Button("common.ok", role: .cancel) {}
        } message: {
            Text(viewModel.errorMessage ?? "")
        }
    }

    // MARK: - Sekme Secici

    private var tabSelector: some View {
        HStack(spacing: 0) {
            ForEach(Array(["events.tab.upcoming", "events.tab.joined", "events.tab.past"].enumerated()), id: \.offset) { index, title in
                Button {
                    withAnimation(.easeInOut(duration: 0.25)) {
                        viewModel.selectedTab = index
                    }
                } label: {
                    VStack(spacing: 8) {
                        Text(LocalizedStringKey(title))
                            .font(.subheadline.weight(viewModel.selectedTab == index ? .bold : .medium))
                            .foregroundColor(viewModel.selectedTab == index ? .white : .gmTextTertiary)

                        Rectangle()
                            .fill(viewModel.selectedTab == index ? Color.gmPurple : Color.clear)
                            .frame(height: 2)
                    }
                }
                .frame(maxWidth: .infinity)
            }
        }
        .padding(.horizontal, 16)
        .padding(.top, 8)
        .background(Color.gmDarkBg)
    }

    // MARK: - Tur Filtre Cipleri

    private var typeFilterChips: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 8) {
                // Tumu cipi
                filterChip(
                    title: String(localized: "common.all"),
                    icon: "square.grid.2x2.fill",
                    color: .gmPurple,
                    isSelected: viewModel.selectedEventType == nil
                ) {
                    withAnimation(.easeInOut(duration: 0.2)) {
                        viewModel.selectedEventType = nil
                    }
                }

                // Her etkinlik turu icin cip
                ForEach(EventType.allCases, id: \.self) { type in
                    filterChip(
                        title: type.displayName,
                        icon: type.iconName,
                        color: type.color,
                        isSelected: viewModel.selectedEventType == type
                    ) {
                        withAnimation(.easeInOut(duration: 0.2)) {
                            viewModel.selectedEventType = viewModel.selectedEventType == type ? nil : type
                        }
                    }
                }
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
        }
        .background(Color.gmDarkBg)
    }

    private func filterChip(
        title: String,
        icon: String,
        color: Color,
        isSelected: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 5) {
                Image(systemName: icon)
                    .font(.system(size: 10, weight: .semibold))
                Text(title)
                    .font(.caption.weight(.semibold))
            }
            .foregroundColor(isSelected ? .white : color)
            .padding(.horizontal, 12)
            .padding(.vertical, 7)
            .background(isSelected ? color.opacity(0.8) : color.opacity(0.12))
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(isSelected ? color : color.opacity(0.3), lineWidth: 1)
            )
        }
    }

    // MARK: - Yaklasan Icerik

    private var upcomingContent: some View {
        Group {
            if viewModel.isLoading && viewModel.filteredUpcomingEvents.isEmpty {
                loadingView
            } else if viewModel.filteredUpcomingEvents.isEmpty {
                emptyStateView(
                    icon: "calendar.badge.clock",
                    title: "events.empty.upcoming.title",
                    subtitle: "events.empty.upcoming.message"
                )
            } else {
                ForEach(viewModel.filteredUpcomingEvents) { event in
                    eventCard(event: event)
                        .onTapGesture {
                            viewModel.selectedEvent = event
                        }
                }
            }
        }
    }

    // MARK: - Etkinliklerim Icerik

    private var myEventsContent: some View {
        Group {
            if viewModel.isLoading && viewModel.filteredMyEvents.isEmpty {
                loadingView
            } else if viewModel.filteredMyEvents.isEmpty {
                emptyStateView(
                    icon: "person.badge.clock",
                    title: "events.empty.joined.title",
                    subtitle: "events.empty.joined.message"
                )
            } else {
                ForEach(viewModel.filteredMyEvents) { event in
                    eventCard(event: event)
                        .onTapGesture {
                            viewModel.selectedEvent = event
                        }
                }
            }
        }
    }

    // MARK: - Gecmis Icerik

    private var pastContent: some View {
        Group {
            if viewModel.isLoading && viewModel.filteredPastEvents.isEmpty {
                loadingView
            } else if viewModel.filteredPastEvents.isEmpty {
                emptyStateView(
                    icon: "clock.arrow.circlepath",
                    title: "events.empty.past.title",
                    subtitle: "events.empty.past.message"
                )
            } else {
                ForEach(viewModel.filteredPastEvents) { event in
                    eventCard(event: event)
                        .opacity(0.7)
                        .onTapGesture {
                            viewModel.selectedEvent = event
                        }
                }
            }
        }
    }

    // MARK: - Etkinlik Karti

    private func eventCard(event: GamingEvent) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            // Gorsel ust kismi: gradient + ikon + tip etiketi
            ZStack(alignment: .topLeading) {
                // Gorsel arka plan
                RoundedRectangle(cornerRadius: 12)
                    .fill(
                        LinearGradient(
                            colors: [
                                event.eventType.color.opacity(0.35),
                                event.eventType.color.opacity(0.08)
                            ],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(height: 110)
                    .overlay(
                        Image(systemName: event.eventType.iconName)
                            .font(.system(size: 38))
                            .foregroundColor(event.eventType.color.opacity(0.5))
                    )

                // Geri sayim (24 saat icindeki etkinlikler icin)
                if let countdown = event.countdownText {
                    HStack(spacing: 4) {
                        Image(systemName: "timer")
                            .font(.system(size: 9, weight: .bold))
                        Text(countdown)
                            .font(.caption2.weight(.bold))
                    }
                    .foregroundColor(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color.gmRed.opacity(0.85))
                    .clipShape(Capsule())
                    .padding(10)
                }

                // Tur etiketi — sag ust
                HStack {
                    Spacer()

                    Text(event.eventType.displayName)
                        .font(.caption2.weight(.bold))
                        .foregroundColor(.white)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .background(event.eventType.color.opacity(0.85))
                        .clipShape(Capsule())
                        .padding(10)
                }
            }

            // Baslik
            Text(event.title)
                .font(.headline.weight(.bold))
                .foregroundColor(.white)
                .lineLimit(1)

            // Aciklama
            Text(event.description)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .lineLimit(2)

            // Oyun rozeti (oyuna ozel etkinlikler icin)
            if let game = event.game {
                HStack(spacing: 6) {
                    Image(systemName: game.genre.iconName)
                        .font(.system(size: 10, weight: .semibold))
                    Text(game.name)
                        .font(.caption.weight(.semibold))
                    if let platform = event.platform {
                        Text("·")
                            .font(.caption)
                        Image(systemName: platform.iconName)
                            .font(.system(size: 10))
                        Text(platform.displayName)
                            .font(.caption.weight(.medium))
                    }
                }
                .foregroundColor(.gmCyan)
                .padding(.horizontal, 10)
                .padding(.vertical, 5)
                .background(Color.gmCyan.opacity(0.1))
                .clipShape(Capsule())
            }

            // Ev sahibi bilgisi
            HStack(spacing: 6) {
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [.gmPurple, .gmPink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .frame(width: 22, height: 22)
                    .overlay(
                        Text(String(event.hostName.prefix(1)).uppercased())
                            .font(.system(size: 10, weight: .bold))
                            .foregroundColor(.white)
                    )

                Text(event.hostName)
                    .font(.caption.weight(.medium))
                    .foregroundColor(.gmTextSecondary)
            }

            Divider()
                .background(Color.gmBorder)

            // Tarih ve katilimci bilgileri
            HStack(spacing: 12) {
                // Tarih
                HStack(spacing: 4) {
                    Image(systemName: "calendar")
                        .font(.system(size: 10))
                    Text(event.shortDateString)
                        .font(.caption.weight(.medium))
                }
                .foregroundColor(.gmTextSecondary)

                Spacer()

                // Odul (varsa)
                if let prize = event.prizeDescription {
                    HStack(spacing: 3) {
                        Image(systemName: "gift.fill")
                            .font(.system(size: 9))
                        Text(prize)
                            .font(.caption2.weight(.semibold))
                            .lineLimit(1)
                    }
                    .foregroundColor(.gmYellow)
                }
            }

            // Katilimci ilerleme cubugu
            VStack(spacing: 6) {
                HStack {
                    HStack(spacing: 4) {
                        Image(systemName: "person.2.fill")
                            .font(.system(size: 10))
                        Text("\(event.currentParticipants)/\(event.maxParticipants)")
                            .font(.caption.weight(.semibold))
                    }
                    .foregroundColor(event.isFull ? .gmRed : .gmPurple)

                    Spacer()

                    if event.isFull {
                        Text("events.full")
                            .font(.caption2.weight(.bold))
                            .foregroundColor(.gmRed)
                    } else {
                        Text(String(format: String(localized: "events.slotsLeft"), event.availableSlots))
                            .font(.caption2.weight(.medium))
                            .foregroundColor(.gmGreen)
                    }
                }

                // Ilerleme cubugu
                GeometryReader { geometry in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.gmSurface)
                            .frame(height: 5)

                        RoundedRectangle(cornerRadius: 3)
                            .fill(
                                event.isFull
                                    ? LinearGradient(colors: [.gmRed, .gmOrange], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [.gmPurple, .gmCyan], startPoint: .leading, endPoint: .trailing)
                            )
                            .frame(
                                width: geometry.size.width * event.participantProgress,
                                height: 5
                            )
                    }
                }
                .frame(height: 5)
            }

            // Aksiyon butonu
            actionButton(for: event)
        }
        .padding(16)
        .background(Color.gmCardBg)
        .clipShape(RoundedRectangle(cornerRadius: 16))
        .overlay(
            RoundedRectangle(cornerRadius: 16)
                .stroke(Color.gmBorder, lineWidth: 1)
        )
    }

    // MARK: - Aksiyon Butonu

    @ViewBuilder
    private func actionButton(for event: GamingEvent) -> some View {
        let isJoining = viewModel.joiningEventID == event.id
        let userID = currentUserID ?? ""
        let isParticipant = event.isParticipant(userID)
        let isHost = event.isHost(userID)

        if isHost {
            // Ev sahibi — yonetim butonu
            HStack(spacing: 8) {
                Label("events.yourEvent", systemImage: "crown.fill")
                    .font(.caption.weight(.bold))
                    .foregroundColor(.gmYellow)
            }
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(Color.gmYellow.opacity(0.1))
            .clipShape(RoundedRectangle(cornerRadius: 10))
            .overlay(
                RoundedRectangle(cornerRadius: 10)
                    .strokeBorder(Color.gmYellow.opacity(0.3), lineWidth: 1)
            )
        } else if isParticipant {
            // Katilimci — ayrilma butonu
            Button {
                Task { await viewModel.leaveEvent(event) }
            } label: {
                HStack(spacing: 6) {
                    if isJoining {
                        ProgressView()
                            .tint(.gmRed)
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    Text("events.leave")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundColor(.gmRed)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color.gmRed.opacity(0.1))
                .clipShape(RoundedRectangle(cornerRadius: 10))
                .overlay(
                    RoundedRectangle(cornerRadius: 10)
                        .strokeBorder(Color.gmRed.opacity(0.3), lineWidth: 1)
                )
            }
            .disabled(isJoining)
        } else if event.isFull {
            // Dolu — tiklanalamaz
            HStack(spacing: 6) {
                Image(systemName: "nosign")
                    .font(.system(size: 12, weight: .semibold))
                Text("events.full")
                    .font(.subheadline.weight(.bold))
            }
            .foregroundColor(.gmTextTertiary)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 10)
            .background(Color.gmSurface)
            .clipShape(RoundedRectangle(cornerRadius: 10))
        } else {
            // Katil butonu
            Button {
                Task { await viewModel.joinEvent(event) }
            } label: {
                HStack(spacing: 6) {
                    if isJoining {
                        ProgressView()
                            .tint(.white)
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "plus.circle.fill")
                            .font(.system(size: 12, weight: .semibold))
                    }
                    Text("events.join")
                        .font(.subheadline.weight(.bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(
                    LinearGradient(
                        colors: [.gmPurple, .gmPink],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .clipShape(RoundedRectangle(cornerRadius: 10))
            }
            .disabled(isJoining)
        }
    }

    // MARK: - FAB (Floating Action Button)

    private var createEventFAB: some View {
        Button {
            showCreateSheet = true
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
                .shadow(color: .gmPurple.opacity(0.5), radius: 10, x: 0, y: 5)
        }
        .padding(.trailing, 20)
        .padding(.bottom, 20)
    }

    // MARK: - Bos Durum Gorunumu

    private func emptyStateView(icon: String, title: LocalizedStringKey, subtitle: LocalizedStringKey) -> some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.gmPurple.opacity(0.08))
                    .frame(width: 100, height: 100)

                Image(systemName: icon)
                    .font(.system(size: 36))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [.gmPurple, .gmPink],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }

            Text(title)
                .font(.title3.weight(.bold))
                .foregroundColor(.white)

            Text(subtitle)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal, 40)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }

    // MARK: - Yukleme Gorunumu

    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .tint(.gmPurple)
                .scaleEffect(1.2)

            Text("loading.events")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 60)
    }
}

// MARK: - Etkinlik Detay Sayfasi

struct EventDetailSheet: View {

    let event: GamingEvent
    @ObservedObject var viewModel: EventViewModel
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                ScrollView {
                    VStack(alignment: .leading, spacing: 20) {
                        // Ust gorsel
                        ZStack {
                            RoundedRectangle(cornerRadius: 16)
                                .fill(
                                    LinearGradient(
                                        colors: [
                                            event.eventType.color.opacity(0.4),
                                            event.eventType.color.opacity(0.1)
                                        ],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(height: 160)

                            VStack(spacing: 10) {
                                Image(systemName: event.eventType.iconName)
                                    .font(.system(size: 44))
                                    .foregroundColor(event.eventType.color)

                                Text(event.eventType.displayName)
                                    .font(.subheadline.weight(.bold))
                                    .foregroundColor(event.eventType.color)
                                    .padding(.horizontal, 14)
                                    .padding(.vertical, 5)
                                    .background(event.eventType.color.opacity(0.15))
                                    .clipShape(Capsule())
                            }
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 16))

                        // Baslik ve aciklama
                        VStack(alignment: .leading, spacing: 8) {
                            Text(event.title)
                                .font(.title2.weight(.bold))
                                .foregroundColor(.white)

                            Text(event.description)
                                .font(.body)
                                .foregroundColor(.gmTextSecondary)
                        }

                        Divider().background(Color.gmBorder)

                        // Bilgi satirlari
                        VStack(spacing: 14) {
                            detailRow(icon: "calendar", title: "events.detail.when", value: event.formattedStartDate)

                            if let game = event.game {
                                detailRow(icon: game.genre.iconName, title: "events.detail.game", value: game.name)
                            }

                            if let platform = event.platform {
                                detailRow(icon: platform.iconName, title: "events.detail.platform", value: platform.displayName)
                            }

                            detailRow(icon: "person.2.fill", title: "events.detail.participants", value: "\(event.currentParticipants)/\(event.maxParticipants)")

                            if let teamSize = event.teamSize {
                                detailRow(icon: "person.3.fill", title: "events.detail.teamSize", value: "\(teamSize)v\(teamSize)")
                            }

                            if let prize = event.prizeDescription {
                                detailRow(icon: "gift.fill", title: "events.detail.prize", value: prize)
                            }

                            if let rank = event.rankRequirement {
                                detailRow(icon: "star.fill", title: "events.detail.rankRequirement", value: rank)
                            }

                            if let fee = event.entryFee {
                                detailRow(icon: "xp.badge", title: "events.detail.entryFee", value: "\(fee) XP")
                            }

                            if event.isRecurring, let schedule = event.recurringSchedule {
                                detailRow(icon: "arrow.clockwise", title: "events.detail.recurring", value: schedule)
                            }

                            detailRow(icon: "person.fill", title: "events.detail.host", value: event.hostName)
                        }

                        // Kurallar (varsa)
                        if let rules = event.rules {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("events.detail.rules")
                                    .font(.headline.weight(.bold))
                                    .foregroundColor(.white)

                                Text(rules)
                                    .font(.subheadline)
                                    .foregroundColor(.gmTextSecondary)
                            }
                            .padding(14)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.gmSurface)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }

                        // Aksiyon butonlari
                        VStack(spacing: 10) {
                            let userID = FirebaseManager.shared.currentUserID ?? ""

                            if event.isHost(userID) {
                                Button {
                                    Task {
                                        await viewModel.cancelEvent(event)
                                        dismiss()
                                    }
                                } label: {
                                    Label("events.cancel", systemImage: "trash.fill")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(.gmRed)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(Color.gmRed.opacity(0.12))
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .strokeBorder(Color.gmRed.opacity(0.3), lineWidth: 1)
                                        )
                                }
                            } else if event.isParticipant(userID) {
                                Button {
                                    Task {
                                        await viewModel.leaveEvent(event)
                                        dismiss()
                                    }
                                } label: {
                                    Label("events.leaveEvent", systemImage: "xmark.circle.fill")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(.gmRed)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(Color.gmRed.opacity(0.12))
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .strokeBorder(Color.gmRed.opacity(0.3), lineWidth: 1)
                                        )
                                }
                            } else if !event.isFull {
                                Button {
                                    Task {
                                        await viewModel.joinEvent(event)
                                        dismiss()
                                    }
                                } label: {
                                    Label("events.join", systemImage: "plus.circle.fill")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(.white)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(
                                            LinearGradient(
                                                colors: [.gmPurple, .gmPink],
                                                startPoint: .leading,
                                                endPoint: .trailing
                                            )
                                        )
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                }
                            }

                            // Hatirlatma butonu
                            if event.isUpcoming {
                                Button {
                                    Task { await viewModel.setReminder(event) }
                                } label: {
                                    Label("events.setReminder", systemImage: "bell.fill")
                                        .font(.subheadline.weight(.bold))
                                        .foregroundColor(.gmCyan)
                                        .frame(maxWidth: .infinity)
                                        .padding(.vertical, 14)
                                        .background(Color.gmCyan.opacity(0.1))
                                        .clipShape(RoundedRectangle(cornerRadius: 12))
                                        .overlay(
                                            RoundedRectangle(cornerRadius: 12)
                                                .strokeBorder(Color.gmCyan.opacity(0.3), lineWidth: 1)
                                        )
                                }
                            }
                        }
                        .padding(.top, 8)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("events.detail.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("common.close") { dismiss() }
                        .foregroundColor(.gmPurple)
                }
            }
        }
        .presentationDragIndicator(.visible)
    }

    private func detailRow(icon: String, title: LocalizedStringKey, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14, weight: .semibold))
                .foregroundColor(.gmPurple)
                .frame(width: 28)

            Text(title)
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)

            Spacer()

            Text(value)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.white)
                .multilineTextAlignment(.trailing)
        }
    }
}

// MARK: - Etkinlik Olusturma Sayfasi

struct CreateEventSheet: View {

    @ObservedObject var viewModel: EventViewModel
    @Environment(\.dismiss) private var dismiss

    // MARK: - Form alanlari

    @State private var title = ""
    @State private var description = ""
    @State private var selectedType: EventType = .socialNight
    @State private var selectedGame: Game?
    @State private var selectedPlatform: GamingPlatform?
    @State private var maxParticipants: Double = 20
    @State private var teamSize: String = ""
    @State private var startDate = Date().addingTimeInterval(3600)
    @State private var endDate = Date().addingTimeInterval(7200)
    @State private var hasEndDate = false
    @State private var isRecurring = false
    @State private var recurringSchedule = ""
    @State private var prizeDescription = ""
    @State private var rankRequirement = ""
    @State private var entryFee: String = ""
    @State private var rules = ""
    @State private var showGamePicker = false

    // MARK: - Dogrulama

    private var isValid: Bool {
        !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        startDate > Date()
    }

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                ScrollView {
                    VStack(spacing: 20) {
                        // Etkinlik turu secimi
                        VStack(alignment: .leading, spacing: 10) {
                            sectionLabel("events.form.type")

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(EventType.allCases, id: \.self) { type in
                                        Button {
                                            selectedType = type
                                        } label: {
                                            HStack(spacing: 5) {
                                                Image(systemName: type.iconName)
                                                    .font(.system(size: 12))
                                                Text(type.displayName)
                                                    .font(.caption.weight(.semibold))
                                            }
                                            .foregroundColor(selectedType == type ? .white : type.color)
                                            .padding(.horizontal, 14)
                                            .padding(.vertical, 8)
                                            .background(selectedType == type ? type.color : type.color.opacity(0.12))
                                            .clipShape(Capsule())
                                        }
                                    }
                                }
                            }
                        }

                        // Baslik
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.name")
                            TextField("events.form.name.placeholder", text: $title)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Aciklama
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.description")
                            TextField("events.form.description.placeholder", text: $description, axis: .vertical)
                                .lineLimit(3...6)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Oyun secimi
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.gameOptional")

                            Button {
                                showGamePicker = true
                            } label: {
                                HStack {
                                    Image(systemName: selectedGame != nil ? selectedGame!.genre.iconName : "gamecontroller")
                                        .font(.system(size: 14))
                                    Text(selectedGame?.name ?? String(localized: "events.form.chooseGame"))
                                        .font(.subheadline)
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.system(size: 12))
                                }
                                .foregroundColor(selectedGame != nil ? .white : .gmTextSecondary)
                                .padding(12)
                                .background(Color.gmSurface)
                                .clipShape(RoundedRectangle(cornerRadius: 10))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 10)
                                        .strokeBorder(Color.gmBorder, lineWidth: 1)
                                )
                            }
                        }

                        // Platform secimi
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.platformOptional")

                            ScrollView(.horizontal, showsIndicators: false) {
                                HStack(spacing: 8) {
                                    ForEach(GamingPlatform.allCases, id: \.self) { platform in
                                        Button {
                                            selectedPlatform = selectedPlatform == platform ? nil : platform
                                        } label: {
                                            HStack(spacing: 4) {
                                                Image(systemName: platform.iconName)
                                                    .font(.system(size: 11))
                                                Text(platform.displayName)
                                                    .font(.caption.weight(.medium))
                                            }
                                            .foregroundColor(selectedPlatform == platform ? .white : .gmTextSecondary)
                                            .padding(.horizontal, 12)
                                            .padding(.vertical, 7)
                                            .background(selectedPlatform == platform ? Color.gmPurple : Color.gmSurface)
                                            .clipShape(Capsule())
                                            .overlay(
                                                Capsule()
                                                    .strokeBorder(
                                                        selectedPlatform == platform ? Color.gmPurple : Color.gmBorder,
                                                        lineWidth: 1
                                                    )
                                            )
                                        }
                                    }
                                }
                            }
                        }

                        // Katilimci sayisi
                        VStack(alignment: .leading, spacing: 8) {
                            Text(String(format: String(localized: "events.form.maxParticipants.count"), Int(maxParticipants)))
                                .font(.subheadline.weight(.semibold))
                                .foregroundColor(.gmTextSecondary)
                            Slider(value: $maxParticipants, in: 2...200, step: 1)
                                .tint(.gmPurple)
                        }

                        // Takim boyutu (opsiyonel)
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.teamSizeOptional")
                            TextField("events.form.teamSize.placeholder", text: $teamSize)
                                .keyboardType(.numberPad)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Tarih secimi
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.startDate")
                            DatePicker(
                                "events.form.start",
                                selection: $startDate,
                                in: Date()...,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .datePickerStyle(.compact)
                            .tint(.gmPurple)
                            .foregroundColor(.white)
                            .environment(\.locale, Locale(identifier: "tr_TR"))
                        }

                        // Bitis tarihi (opsiyonel)
                        Toggle(isOn: $hasEndDate) {
                            Text("events.form.addEndDate")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.gmTextSecondary)
                        }
                        .tint(.gmPurple)

                        if hasEndDate {
                            DatePicker(
                                "events.form.end",
                                selection: $endDate,
                                in: startDate...,
                                displayedComponents: [.date, .hourAndMinute]
                            )
                            .datePickerStyle(.compact)
                            .tint(.gmPurple)
                            .foregroundColor(.white)
                            .environment(\.locale, Locale(identifier: "tr_TR"))
                        }

                        // Tekrarlayan etkinlik
                        Toggle(isOn: $isRecurring) {
                            Text("events.form.recurring")
                                .font(.subheadline.weight(.medium))
                                .foregroundColor(.gmTextSecondary)
                        }
                        .tint(.gmPurple)

                        if isRecurring {
                            TextField("events.form.recurring.placeholder", text: $recurringSchedule)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Odul bilgisi
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.prizeOptional")
                            TextField("events.form.prize.placeholder", text: $prizeDescription)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Rank gereksinimi
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.rankOptional")
                            TextField("events.form.rank.placeholder", text: $rankRequirement)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Giris ucreti
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.entryFeeOptional")
                            TextField("events.form.entryFee.placeholder", text: $entryFee)
                                .keyboardType(.numberPad)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Kurallar
                        VStack(alignment: .leading, spacing: 8) {
                            sectionLabel("events.form.rulesOptional")
                            TextField("events.form.rules.placeholder", text: $rules, axis: .vertical)
                                .lineLimit(3...6)
                                .textFieldStyle(GamingTextFieldStyle())
                        }

                        // Olustur butonu
                        Button {
                            Task {
                                await viewModel.createEvent(
                                    title: title,
                                    description: description,
                                    eventType: selectedType,
                                    game: selectedGame,
                                    platform: selectedPlatform,
                                    maxParticipants: Int(maxParticipants),
                                    teamSize: Int(teamSize),
                                    startDate: startDate,
                                    endDate: hasEndDate ? endDate : nil,
                                    isRecurring: isRecurring,
                                    recurringSchedule: isRecurring ? recurringSchedule : nil,
                                    prizeDescription: prizeDescription.isEmpty ? nil : prizeDescription,
                                    rankRequirement: rankRequirement.isEmpty ? nil : rankRequirement,
                                    entryFee: Int(entryFee),
                                    rules: rules.isEmpty ? nil : rules
                                )
                                dismiss()
                            }
                        } label: {
                            HStack(spacing: 8) {
                                if viewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                        .scaleEffect(0.9)
                                }
                                Text("events.create")
                                    .font(.headline.weight(.bold))
                            }
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 16)
                            .background(
                                isValid
                                    ? LinearGradient(colors: [.gmPurple, .gmPink], startPoint: .leading, endPoint: .trailing)
                                    : LinearGradient(colors: [.gmSurface, .gmSurface], startPoint: .leading, endPoint: .trailing)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 14))
                        }
                        .disabled(!isValid || viewModel.isLoading)
                        .padding(.top, 8)
                    }
                    .padding(16)
                }
            }
            .navigationTitle("events.form.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("common.cancel") { dismiss() }
                        .foregroundColor(.gmTextSecondary)
                }
            }
            .sheet(isPresented: $showGamePicker) {
                GamePickerSheet(selectedGame: $selectedGame)
            }
        }
        .presentationDragIndicator(.visible)
    }

    private func sectionLabel(_ text: LocalizedStringKey) -> some View {
        Text(text)
            .font(.subheadline.weight(.semibold))
            .foregroundColor(.gmTextSecondary)
    }
}

// MARK: - Oyun Secici Sayfasi

struct GamePickerSheet: View {

    @Binding var selectedGame: Game?
    @Environment(\.dismiss) private var dismiss
    @StateObject private var searchService = GameSearchService.shared
    @State private var searchText = ""

    var body: some View {
        NavigationStack {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                VStack(spacing: 0) {
                    // Arama alani
                    HStack(spacing: 10) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 14))
                            .foregroundColor(.gmTextTertiary)

                        TextField("gamePicker.search", text: $searchText)
                            .font(.subheadline)
                            .foregroundColor(.white)
                            .autocorrectionDisabled()
                    }
                    .padding(12)
                    .background(Color.gmSurface)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .strokeBorder(Color.gmBorder, lineWidth: 1)
                    )
                    .padding(.horizontal, 16)
                    .padding(.top, 12)

                    // Oyun listesi
                    ScrollView {
                        LazyVStack(spacing: 4) {
                            // Bos sec secenegi
                            Button {
                                selectedGame = nil
                                dismiss()
                            } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: "xmark.circle")
                                        .font(.system(size: 16))
                                        .foregroundColor(.gmTextTertiary)

                                    Text("gamePicker.none")
                                        .font(.subheadline)
                                        .foregroundColor(.gmTextSecondary)

                                    Spacer()
                                }
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                            }

                            ForEach(displayedGames) { game in
                                Button {
                                    selectedGame = game
                                    dismiss()
                                } label: {
                                    HStack(spacing: 12) {
                                        Image(systemName: game.genre.iconName)
                                            .font(.system(size: 14))
                                            .foregroundColor(.gmPurple)
                                            .frame(width: 28)

                                        VStack(alignment: .leading, spacing: 2) {
                                            Text(game.name)
                                                .font(.subheadline.weight(.semibold))
                                                .foregroundColor(.white)

                                            Text(game.genre.displayName)
                                                .font(.caption)
                                                .foregroundColor(.gmTextTertiary)
                                        }

                                        Spacer()

                                        if selectedGame?.id == game.id {
                                            Image(systemName: "checkmark.circle.fill")
                                                .foregroundColor(.gmGreen)
                                        }
                                    }
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 10)
                                }
                            }
                        }
                        .padding(.vertical, 8)
                    }
                }
            }
            .navigationTitle("gamePicker.title")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Button("common.close") { dismiss() }
                        .foregroundColor(.gmPurple)
                }
            }
            .onChange(of: searchText) { _, newValue in
                searchService.search(query: newValue)
            }
        }
        .presentationDragIndicator(.visible)
    }

    private var displayedGames: [Game] {
        if searchText.count >= 2 {
            return searchService.searchResults
        } else {
            return searchService.popularGames
        }
    }
}

// GamingTextFieldStyle LFGBoardView.swift dosyasinda tanimli — ortak kullanilir

// MARK: - Onizleme

#Preview("Etkinlikler") {
    NavigationStack {
        EventsView()
    }
    .preferredColorScheme(.dark)
}

#Preview("Etkinlik Detay") {
    EventDetailSheet(
        event: GamingEvent.preview,
        viewModel: EventViewModel()
    )
    .preferredColorScheme(.dark)
}

#Preview("Etkinlik Olustur") {
    CreateEventSheet(viewModel: EventViewModel())
        .preferredColorScheme(.dark)
}
