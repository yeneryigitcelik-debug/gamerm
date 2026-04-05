import SwiftUI

// MARK: - Bos durum (empty state) gorunumu
// Liste veya sekme veri icermediginde gosterilen tutarli ikon + baslik + aciklama + aksiyon bileseni.

struct EmptyStateView: View {
    let icon: String
    let title: LocalizedStringKey
    let message: LocalizedStringKey
    var accentColor: Color = .gmPurple
    var actionTitle: String? = nil
    var action: (() -> Void)? = nil

    var body: some View {
        VStack(spacing: Theme.Spacing.lg) {
            ZStack {
                Circle()
                    .fill(
                        RadialGradient(
                            colors: [accentColor.opacity(0.22), .clear],
                            center: .center,
                            startRadius: 4,
                            endRadius: 80
                        )
                    )
                    .frame(width: 160, height: 160)

                Circle()
                    .stroke(
                        LinearGradient(
                            colors: [accentColor.opacity(0.6), accentColor.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: Theme.Stroke.medium
                    )
                    .frame(width: 110, height: 110)

                Image(systemName: icon)
                    .font(.system(size: 44, weight: .medium))
                    .foregroundStyle(
                        LinearGradient(
                            colors: [accentColor, accentColor.opacity(0.7)],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            }
            .neonGlow(color: accentColor, radius: 16)

            VStack(spacing: Theme.Spacing.xs) {
                Text(title)
                    .font(GMFont.titleSmall)
                    .foregroundColor(.gmTextPrimary)
                    .multilineTextAlignment(.center)

                Text(message)
                    .font(GMFont.bodyMedium)
                    .foregroundColor(.gmTextSecondary)
                    .multilineTextAlignment(.center)
                    .lineSpacing(4)
                    .padding(.horizontal, Theme.Spacing.xl)
            }

            if let actionTitle, let action {
                GlowButton(
                    title: actionTitle,
                    style: .secondary,
                    size: .medium,
                    action: action
                )
                .padding(.horizontal, Theme.Spacing.xxl)
                .padding(.top, Theme.Spacing.xs)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Spacing.xxxl)
    }
}
