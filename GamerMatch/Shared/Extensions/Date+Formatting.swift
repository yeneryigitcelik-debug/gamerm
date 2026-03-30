import Foundation

// MARK: - Tarih formatlama uzantilari
extension Date {

    /// Goreceli zaman metni dondurur ("5 dk once", "2 saat once", "Dun" gibi)
    var relativeTime: String {
        let now = Date()
        let interval = now.timeIntervalSince(self)

        // Gelecek tarih kontrolu
        guard interval >= 0 else { return "Simdi" }

        let seconds = Int(interval)
        let minutes = seconds / 60
        let hours = minutes / 60
        let days = hours / 24
        let weeks = days / 7
        let months = days / 30

        switch seconds {
        case 0..<60:
            return "Simdi"
        case 60..<3600:
            return "\(minutes) dk once"
        case 3600..<86400:
            return "\(hours) saat once"
        case 86400..<172800:
            return "Dun"
        case 172800..<604800:
            return "\(days) gun once"
        case 604800..<2592000:
            return "\(weeks) hafta once"
        default:
            return "\(months) ay once"
        }
    }

    /// Saat formatinda dondurur (ornek: "14:30")
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: self)
    }

    /// Kisa tarih formatinda dondurur (ornek: "27 Mar 2026")
    var dateString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: self)
    }

    /// Tam tarih ve saat formatinda dondurur (ornek: "27 Mar 2026, 14:30")
    var fullString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "d MMM yyyy, HH:mm"
        formatter.locale = Locale(identifier: "tr_TR")
        return formatter.string(from: self)
    }

    /// Kullanicinin cevrimici olup olmadigini kontrol eder (son 5 dakika icinde aktif)
    var isOnline: Bool {
        let fiveMinutesAgo = Date().addingTimeInterval(-5 * 60)
        return self > fiveMinutesAgo
    }

    /// Son gorulme metni dondurur
    /// Online ise "Cevrimici", degilse goreceli zaman gosterir
    var lastSeenText: String {
        if isOnline {
            return "Cevrimici"
        }

        let now = Date()
        let interval = now.timeIntervalSince(self)
        let minutes = Int(interval) / 60

        if minutes < 60 {
            return "Son gorulme: \(minutes) dk once"
        }

        let hours = minutes / 60
        if hours < 24 {
            return "Son gorulme: \(hours) saat once"
        }

        let days = hours / 24
        if days == 1 {
            return "Son gorulme: Dun"
        }

        if days < 7 {
            return "Son gorulme: \(days) gun once"
        }

        return "Son gorulme: \(dateString)"
    }
}
