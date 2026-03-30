import UserNotifications

// MARK: - Bildirim yoneticisi
// Push bildirim izinlerini yonetir ve yerel bildirimler gonderir.

@MainActor
class NotificationManager: ObservableObject {

    // MARK: - Yayinlanan ozellikler

    /// Bildirim izni verilmis mi
    @Published var isAuthorized = false

    // MARK: - Bildirim turleri

    /// Uygulamadaki bildirim cesitleri
    enum NotificationType {
        /// Yeni eslestirme bildirimi
        case newMatch(userName: String)
        /// Yeni mesaj bildirimi
        case newMessage(userName: String, preview: String)
        /// Oyun daveti bildirimi
        case gameInvite(userName: String, gameName: String)
        /// LFG guncelleme bildirimi
        case lfgUpdate(title: String)
        /// Gunluk hatirlatma bildirimi
        case dailyReminder

        /// Bildirim basligi
        var title: String {
            switch self {
            case .newMatch:
                return "Yeni Eslesme!"
            case .newMessage:
                return "Yeni Mesaj"
            case .gameInvite:
                return "Oyun Daveti"
            case .lfgUpdate:
                return "LFG Guncelleme"
            case .dailyReminder:
                return "GamerMatch"
            }
        }

        /// Bildirim icerik metni
        var body: String {
            switch self {
            case .newMatch(let userName):
                return "\(userName) ile eslestin! Hemen mesaj gonder."
            case .newMessage(let userName, let preview):
                return "\(userName): \(preview)"
            case .gameInvite(let userName, let gameName):
                return "\(userName) seni \(gameName) oynamaya davet ediyor!"
            case .lfgUpdate(let title):
                return "\"\(title)\" grubunda yeni aktivite var."
            case .dailyReminder:
                return "Bugun yeni oyun arkadaslari seni bekliyor!"
            }
        }

        /// Bildirim kategori tanimlayicisi
        var categoryIdentifier: String {
            switch self {
            case .newMatch:
                return "MATCH"
            case .newMessage:
                return "MESSAGE"
            case .gameInvite:
                return "GAME_INVITE"
            case .lfgUpdate:
                return "LFG"
            case .dailyReminder:
                return "DAILY_REMINDER"
            }
        }
    }

    // MARK: - Izin yonetimi

    /// Bildirim izni ister
    func requestPermission() async {
        do {
            let granted = try await UNUserNotificationCenter.current()
                .requestAuthorization(options: [.alert, .badge, .sound])
            isAuthorized = granted
        } catch {
            print("[NotificationManager] Izin hatasi: \(error.localizedDescription)")
            isAuthorized = false
        }
    }

    /// Mevcut bildirim izin durumunu kontrol eder
    func checkStatus() async {
        let settings = await UNUserNotificationCenter.current().notificationSettings()
        isAuthorized = settings.authorizationStatus == .authorized
    }

    // MARK: - Yerel bildirim gonderme

    /// Test ve onizleme amacli yerel bildirim gonderir
    /// - Parameter type: Gonderilecek bildirim turu
    func sendLocalNotification(_ type: NotificationType) {
        let content = UNMutableNotificationContent()
        content.title = type.title
        content.body = type.body
        content.sound = .default
        content.categoryIdentifier = type.categoryIdentifier

        // 1 saniye sonra tetiklenecek sekilde zamanla
        let trigger = UNTimeIntervalNotificationTrigger(
            timeInterval: 1,
            repeats: false
        )

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: trigger
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error {
                print("[NotificationManager] Bildirim gonderme hatasi: \(error.localizedDescription)")
            }
        }
    }
}
