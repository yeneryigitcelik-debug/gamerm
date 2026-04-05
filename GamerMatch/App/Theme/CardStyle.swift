import SwiftUI

// MARK: - Kart ve konteyner stilleri
// Tutarli arka plan, cerceve ve kose yuvarlama icin yeniden kullanilabilir modifier'lar.

struct GMCardStyle: ViewModifier {
    var cornerRadius: CGFloat = Theme.Radius.lg
    var hasBorder: Bool = true
    var background: Color = .gmCardBg

    func body(content: Content) -> some View {
        content
            .background(background)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.gmBorder, lineWidth: hasBorder ? Theme.Stroke.thin : 0)
            )
    }
}

struct GMSurfaceStyle: ViewModifier {
    var cornerRadius: CGFloat = Theme.Radius.md

    func body(content: Content) -> some View {
        content
            .background(Color.gmSurface)
            .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
                    .stroke(Color.gmBorder, lineWidth: Theme.Stroke.thin)
            )
    }
}

extension View {
    /// Standart kart arka plani ve cercevesi uygular.
    func gmCard(cornerRadius: CGFloat = Theme.Radius.lg, hasBorder: Bool = true) -> some View {
        modifier(GMCardStyle(cornerRadius: cornerRadius, hasBorder: hasBorder))
    }

    /// Yuzey arka plani uygular (kart icindeki alt bolmeler icin).
    func gmSurface(cornerRadius: CGFloat = Theme.Radius.md) -> some View {
        modifier(GMSurfaceStyle(cornerRadius: cornerRadius))
    }
}
