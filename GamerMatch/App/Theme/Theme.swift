import SwiftUI

// MARK: - Merkezi tema sabitleri
// Tum uygulama genelinde tutarli gorsel dilin saglanmasi icin bosluklar, yuvarlama degerleri,
// olcu sabitleri ve animasyon egrileri burada tanimlanir.

enum Theme {

    // MARK: - Bosluk

    enum Spacing {
        static let xxs: CGFloat = 4
        static let xs: CGFloat = 8
        static let sm: CGFloat = 12
        static let md: CGFloat = 16
        static let lg: CGFloat = 20
        static let xl: CGFloat = 24
        static let xxl: CGFloat = 32
        static let xxxl: CGFloat = 40
    }

    // MARK: - Kose yuvarlama

    enum Radius {
        static let sm: CGFloat = 8
        static let md: CGFloat = 12
        static let lg: CGFloat = 16
        static let xl: CGFloat = 20
        static let xxl: CGFloat = 24
        static let pill: CGFloat = 999
    }

    // MARK: - Cerceve kalinliklari

    enum Stroke {
        static let hairline: CGFloat = 0.5
        static let thin: CGFloat = 1
        static let medium: CGFloat = 1.5
        static let thick: CGFloat = 2
    }

    // MARK: - Animasyon

    enum Motion {
        static let fast: Animation = .easeInOut(duration: 0.2)
        static let standard: Animation = .easeInOut(duration: 0.3)
        static let slow: Animation = .easeInOut(duration: 0.5)
        static let bouncy: Animation = .spring(response: 0.45, dampingFraction: 0.75)
        static let snappy: Animation = .spring(response: 0.32, dampingFraction: 0.82)
    }

    // MARK: - Gölgeler

    enum Shadow {
        static let card: (color: Color, radius: CGFloat, y: CGFloat) =
            (Color.black.opacity(0.25), 12, 6)
        static let floating: (color: Color, radius: CGFloat, y: CGFloat) =
            (Color.black.opacity(0.35), 18, 10)
    }
}
