import SwiftUI

// MARK: - Yukleme iskeletleri
// Listeler ve kartlar yuklenirken gosterilen animasyonlu placeholder bloklar.

struct SkeletonBlock: View {
    var height: CGFloat = 16
    var cornerRadius: CGFloat = Theme.Radius.sm

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(
                LinearGradient(
                    colors: [
                        Color.gmSurface,
                        Color.gmSurface.opacity(0.5),
                        Color.gmSurface
                    ],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .shimmer()
    }
}

struct SkeletonCircle: View {
    var diameter: CGFloat = 48

    var body: some View {
        Circle()
            .fill(Color.gmSurface)
            .frame(width: diameter, height: diameter)
            .shimmer()
    }
}

// MARK: - Standart kart iskeleti

struct SkeletonCardRow: View {
    var body: some View {
        HStack(spacing: Theme.Spacing.md) {
            SkeletonCircle(diameter: 56)
            VStack(alignment: .leading, spacing: Theme.Spacing.xs) {
                SkeletonBlock(height: 14)
                    .frame(maxWidth: 180)
                SkeletonBlock(height: 12)
                    .frame(maxWidth: 120)
            }
            Spacer()
        }
        .padding(Theme.Spacing.md)
        .gmCard()
    }
}

struct SkeletonList: View {
    var count: Int = 5

    var body: some View {
        VStack(spacing: Theme.Spacing.sm) {
            ForEach(0..<count, id: \.self) { _ in
                SkeletonCardRow()
            }
        }
        .padding(.horizontal, Theme.Spacing.lg)
    }
}
