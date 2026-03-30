import UIKit

// MARK: - Haptic geri bildirim yoneticisi
// Uygulamadaki cesitli etkilesimler icin dokunsal geri bildirim saglar.

enum HapticManager {

    // MARK: - Darbe geri bildirimleri

    /// Hafif dokunma -- buton tiklama gibi kucuk etkilesimler icin
    static func light() {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Orta dokunma -- swipe ve sururkleme gibi orta seviye etkilesimler icin
    static func medium() {
        let generator = UIImpactFeedbackGenerator(style: .medium)
        generator.prepare()
        generator.impactOccurred()
    }

    /// Agir dokunma -- match animasyonu gibi guclu etkilesimler icin
    static func heavy() {
        let generator = UIImpactFeedbackGenerator(style: .heavy)
        generator.prepare()
        generator.impactOccurred()
    }

    // MARK: - Bildirim geri bildirimleri

    /// Basari -- match bulundu, seviye atlanmasi gibi olumlu sonuclar icin
    static func success() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.success)
    }

    /// Hata -- form hatasi, baglanti sorunu gibi olumsuz sonuclar icin
    static func error() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.error)
    }

    /// Uyari -- limit yaklasimi, rapor gibi dikkat gerektiren durumlar icin
    static func warning() {
        let generator = UINotificationFeedbackGenerator()
        generator.prepare()
        generator.notificationOccurred(.warning)
    }

    // MARK: - Secim geri bildirimi

    /// Secim degisimi -- filtre, toggle, picker degisiklikleri icin
    static func selection() {
        let generator = UISelectionFeedbackGenerator()
        generator.prepare()
        generator.selectionChanged()
    }
}
