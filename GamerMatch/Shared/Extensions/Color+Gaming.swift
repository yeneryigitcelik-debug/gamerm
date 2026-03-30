import SwiftUI

// MARK: - Gaming renk paleti
extension Color {

    /// Hex string'den Color olusturur (ornek: "#8B5CF6" veya "8B5CF6")
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)

        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255,
                            (int >> 8) * 17,
                            (int >> 4 & 0xF) * 17,
                            (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255,
                            int >> 16,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24,
                            int >> 16 & 0xFF,
                            int >> 8 & 0xFF,
                            int & 0xFF)
        default:
            (a, r, g, b) = (255, 0, 0, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }

    // MARK: - Ana palet — Neon Gaming
    static let gmPurple = Color(hex: "#8B5CF6")
    static let gmPink = Color(hex: "#EC4899")
    static let gmCyan = Color(hex: "#06B6D4")
    static let gmGreen = Color(hex: "#10B981")
    static let gmOrange = Color(hex: "#F97316")
    static let gmRed = Color(hex: "#EF4444")
    static let gmYellow = Color(hex: "#EAB308")

    // MARK: - Arka plan tonlari
    static let gmDarkBg = Color(hex: "#0F0B1E")
    static let gmCardBg = Color(hex: "#1A1333")
    static let gmSurface = Color(hex: "#241D3D")
    static let gmBorder = Color(hex: "#2D2650")

    // MARK: - Metin renkleri
    static let gmTextPrimary = Color.white
    static let gmTextSecondary = Color.white.opacity(0.7)
    static let gmTextTertiary = Color.white.opacity(0.4)

    // MARK: - Eslestirme seviye renkleri
    static let gmGoodMatch = Color(hex: "#10B981")
    static let gmGreatMatch = Color(hex: "#8B5CF6")
    static let gmPerfectMatch = Color(hex: "#EC4899")
}

// MARK: - Gaming gradient tanimlari
extension LinearGradient {

    /// Ana mor-pembe gradient
    static let gmPrimary = LinearGradient(
        colors: [.gmPurple, .gmPink],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    /// Neon cam gobegi-mor-pembe gradient
    static let gmNeon = LinearGradient(
        colors: [.gmCyan, .gmPurple, .gmPink],
        startPoint: .leading,
        endPoint: .trailing
    )

    /// Koyu arka plan gradient
    static let gmDark = LinearGradient(
        colors: [.gmDarkBg, .gmCardBg],
        startPoint: .top,
        endPoint: .bottom
    )

    /// Kart arka plan gradient
    static let gmCard = LinearGradient(
        colors: [.gmCardBg, .gmSurface],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
