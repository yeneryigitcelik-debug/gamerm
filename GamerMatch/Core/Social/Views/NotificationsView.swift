import SwiftUI

// MARK: - Bildirimler Ekrani
// Bildirim turlerine gore gruplanmis bildirim listesi gosterir.
// Eslesme, mesaj, oyun daveti, LFG, seviye atlama ve sistem bildirimleri desteklenir.

struct NotificationsView: View {

    // MARK: - Durum

    @State private var notifications: [AppNotification] = AppNotification.sampleData
    @Environment(\.dismiss) private var dismiss

    // MARK: - Govde

    var body: some View {
        ZStack {
            Color.gmDarkBg.ignoresSafeArea()

            if notifications.isEmpty {
                emptyStateView
            } else {
                notificationList
            }
        }
        .navigationTitle("notifications.title")
        .navigationBarTitleDisplayMode(.large)
        .toolbarColorScheme(.dark, for: .navigationBar)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                Button {
                    markAllAsRead()
                } label: {
                    Text("notifications.markAllRead")
                        .font(.caption.weight(.semibold))
                        .foregroundColor(.gmPurple)
                }
                .disabled(notifications.allSatisfy { $0.isRead })
            }
        }
    }

    // MARK: - Bildirim listesi

    private var notificationList: some View {
        ScrollView {
            LazyVStack(spacing: 0) {
                // Bugun
                let todayItems = notifications.filter { $0.isToday }
                if !todayItems.isEmpty {
                    sectionHeader(title: "notifications.section.today")
                    ForEach(todayItems) { notification in
                        notificationRow(notification)
                            .swipeActions(edge: .trailing) {
                                Button {
                                    markAsRead(notification)
                                } label: {
                                    Label("notifications.markRead", systemImage: "checkmark.circle.fill")
                                }
                                .tint(.gmPurple)
                            }
                    }
                }

                // Dun
                let yesterdayItems = notifications.filter { $0.isYesterday }
                if !yesterdayItems.isEmpty {
                    sectionHeader(title: "notifications.section.yesterday")
                    ForEach(yesterdayItems) { notification in
                        notificationRow(notification)
                            .swipeActions(edge: .trailing) {
                                Button {
                                    markAsRead(notification)
                                } label: {
                                    Label("notifications.markRead", systemImage: "checkmark.circle.fill")
                                }
                                .tint(.gmPurple)
                            }
                    }
                }

                // Bu Hafta
                let thisWeekItems = notifications.filter { $0.isThisWeek }
                if !thisWeekItems.isEmpty {
                    sectionHeader(title: "notifications.section.thisWeek")
                    ForEach(thisWeekItems) { notification in
                        notificationRow(notification)
                            .swipeActions(edge: .trailing) {
                                Button {
                                    markAsRead(notification)
                                } label: {
                                    Label("notifications.markRead", systemImage: "checkmark.circle.fill")
                                }
                                .tint(.gmPurple)
                            }
                    }
                }
            }
            .padding(.bottom, 80)
        }
        .scrollIndicators(.hidden)
    }

    // MARK: - Bolum basligi

    private func sectionHeader(title: LocalizedStringKey) -> some View {
        HStack {
            Text(title)
                .font(.headline.weight(.bold))
                .foregroundColor(.gmTextPrimary)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 20)
        .padding(.bottom, 8)
    }

    // MARK: - Tekil bildirim satiri

    private func notificationRow(_ notification: AppNotification) -> some View {
        HStack(spacing: 12) {
            // Bildirim turu ikonu
            notificationIcon(for: notification.type)

            // Baslik ve altbaslik
            VStack(alignment: .leading, spacing: 4) {
                Text(notification.title)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.gmTextPrimary)
                    .lineLimit(1)

                Text(notification.subtitle)
                    .font(.caption)
                    .foregroundColor(.gmTextSecondary)
                    .lineLimit(2)
            }

            Spacer()

            VStack(alignment: .trailing, spacing: 6) {
                // Zaman etiketi
                Text(notification.timeAgo)
                    .font(.caption2)
                    .foregroundColor(.gmTextTertiary)

                // Okunmamis gostergesi
                if !notification.isRead {
                    Circle()
                        .fill(Color.gmPurple)
                        .frame(width: 8, height: 8)
                }
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 12)
        .background(notification.isRead ? Color.clear : Color.gmPurple.opacity(0.05))
    }

    // MARK: - Bildirim turu ikonu

    private func notificationIcon(for type: NotificationType) -> some View {
        Image(systemName: type.iconName)
            .font(.system(size: 16, weight: .semibold))
            .foregroundColor(.white)
            .frame(width: 36, height: 36)
            .background(type.iconColor)
            .clipShape(Circle())
    }

    // MARK: - Bos durum gorunumu

    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "bell.slash.fill")
                .font(.system(size: 56))
                .foregroundStyle(
                    LinearGradient(
                        colors: [.gmPurple.opacity(0.6), .gmPink.opacity(0.4)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )

            Text("notifications.empty.title")
                .font(.title3.weight(.bold))
                .foregroundColor(.gmTextPrimary)

            Text("notifications.empty.message")
                .font(.subheadline)
                .foregroundColor(.gmTextSecondary)
                .multilineTextAlignment(.center)
                .lineSpacing(4)
        }
        .padding(40)
    }

    // MARK: - Islemler

    private func markAsRead(_ notification: AppNotification) {
        if let index = notifications.firstIndex(where: { $0.id == notification.id }) {
            withAnimation(.easeInOut(duration: 0.2)) {
                notifications[index].isRead = true
            }
        }
    }

    private func markAllAsRead() {
        withAnimation(.easeInOut(duration: 0.3)) {
            for index in notifications.indices {
                notifications[index].isRead = true
            }
        }
    }
}

// MARK: - Bildirim tipleri

enum NotificationType: String, CaseIterable {
    case newMatch
    case newMessage
    case gameInvite
    case lfgUpdate
    case levelUp
    case system

    /// Bildirim turune gore ikon adi
    var iconName: String {
        switch self {
        case .newMatch: return "heart.fill"
        case .newMessage: return "bubble.left.fill"
        case .gameInvite: return "gamecontroller.fill"
        case .lfgUpdate: return "person.3.fill"
        case .levelUp: return "star.fill"
        case .system: return "bell.fill"
        }
    }

    /// Bildirim turune gore ikon rengi
    var iconColor: Color {
        switch self {
        case .newMatch: return .gmPink
        case .newMessage: return .gmPurple
        case .gameInvite: return .gmCyan
        case .lfgUpdate: return .gmGreen
        case .levelUp: return .gmOrange
        case .system: return .gmTextSecondary
        }
    }
}

// MARK: - Bildirim modeli

struct AppNotification: Identifiable {
    let id: String
    let type: NotificationType
    let title: String
    let subtitle: String
    let timestamp: Date
    var isRead: Bool

    /// Goreli zaman etiketi
    var timeAgo: String {
        let interval = Date().timeIntervalSince(timestamp)
        if interval < 60 { return "Az once" }
        if interval < 3600 { return "\(Int(interval / 60))dk" }
        if interval < 86400 { return "\(Int(interval / 3600))sa" }
        return "\(Int(interval / 86400))g"
    }

    /// Bugunun bildirimi mi
    var isToday: Bool {
        Calendar.current.isDateInToday(timestamp)
    }

    /// Dunun bildirimi mi
    var isYesterday: Bool {
        Calendar.current.isDateInYesterday(timestamp)
    }

    /// Bu haftanin bildirimi mi (bugun ve dun haric)
    var isThisWeek: Bool {
        guard !isToday, !isYesterday else { return false }
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date()
        return timestamp > weekAgo
    }
}

// MARK: - Ornek veriler

extension AppNotification {

    static let sampleData: [AppNotification] = [
        AppNotification(
            id: "notif-001",
            type: .newMatch,
            title: "Yeni Eslesme!",
            subtitle: "NightHunter ile eslestiniz. Hemen mesaj gonderin!",
            timestamp: Date().addingTimeInterval(-300),
            isRead: false
        ),
        AppNotification(
            id: "notif-002",
            type: .newMessage,
            title: "Yeni Mesaj",
            subtitle: "CasualVibes: Hadi bu aksam oynayalim mi?",
            timestamp: Date().addingTimeInterval(-1800),
            isRead: false
        ),
        AppNotification(
            id: "notif-003",
            type: .gameInvite,
            title: "Oyun Daveti",
            subtitle: "eSportQueen sizi Valorant'a davet etti.",
            timestamp: Date().addingTimeInterval(-7200),
            isRead: true
        ),
        AppNotification(
            id: "notif-004",
            type: .levelUp,
            title: "Seviye Atladin!",
            subtitle: "Tebrikler! Seviye 5'e ulastiniz. +100 XP kazandiniz.",
            timestamp: Date().addingTimeInterval(-90000),
            isRead: true
        ),
        AppNotification(
            id: "notif-005",
            type: .lfgUpdate,
            title: "Takim Guncellendi",
            subtitle: "Katildiginiz 'Gece Raid Takimi' grubuna yeni uye katildi.",
            timestamp: Date().addingTimeInterval(-100000),
            isRead: false
        ),
        AppNotification(
            id: "notif-006",
            type: .newMatch,
            title: "Super Eslesme!",
            subtitle: "ProSniper sizi Super Like ile begendi ve eslestiniz!",
            timestamp: Date().addingTimeInterval(-180000),
            isRead: true
        ),
        AppNotification(
            id: "notif-007",
            type: .system,
            title: "Hosgeldiniz!",
            subtitle: "GamerMatch'e hosgeldiniz. Profilinizi tamamlayin ve eslesmeler bulmaya baslayin.",
            timestamp: Date().addingTimeInterval(-400000),
            isRead: true
        )
    ]
}

// MARK: - Onizleme

#Preview("NotificationsView") {
    NavigationStack {
        NotificationsView()
    }
    .preferredColorScheme(.dark)
}

#Preview("NotificationsView - Bos") {
    NavigationStack {
        NotificationsView()
    }
    .preferredColorScheme(.dark)
}
