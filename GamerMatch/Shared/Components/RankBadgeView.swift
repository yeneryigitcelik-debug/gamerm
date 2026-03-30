import SwiftUI

// MARK: - Yetenek/rank rozeti gorunumu
// Seviyeye gore renk kodlu kapsul icerisinde ikon ve metin gosterir.
// Pro ve Esports seviyeleri neon parlama efekti icerir.

struct RankBadgeView: View {

    // MARK: - Ozellikler

    /// Gosterilecek yetenek seviyesi
    let skillLevel: SkillLevel

    // MARK: - Govde

    var body: some View {
        HStack(spacing: 5) {
            Image(systemName: skillLevel.iconName)
                .font(.system(size: 12, weight: .bold))

            Text(skillLevel.displayName)
                .font(.caption.weight(.bold))
        }
        .foregroundColor(textColor)
        .padding(.horizontal, 10)
        .padding(.vertical, 5)
        .background(backgroundColor)
        .clipShape(Capsule())
        .overlay(borderOverlay)
        .shadow(color: glowColor, radius: glowRadius, x: 0, y: 0)
    }

    // MARK: - Seviyeye gore renk hesaplamalari

    /// Arka plan rengi
    private var backgroundColor: some ShapeStyle {
        switch skillLevel {
        case .noob:
            return AnyShapeStyle(Color.gray.opacity(0.2))
        case .casual:
            return AnyShapeStyle(Color.green.opacity(0.15))
        case .average:
            return AnyShapeStyle(Color.blue.opacity(0.15))
        case .aboveAverage:
            return AnyShapeStyle(Color.gmPurple.opacity(0.2))
        case .pro:
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color.orange.opacity(0.25), Color.orange.opacity(0.1)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        case .esports:
            return AnyShapeStyle(
                LinearGradient(
                    colors: [Color.gmPink.opacity(0.3), Color.gmPurple.opacity(0.2)],
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
        }
    }

    /// Yazi ve ikon rengi
    private var textColor: Color {
        switch skillLevel {
        case .noob: return .gray
        case .casual: return .green
        case .average: return .blue
        case .aboveAverage: return Color.gmPurple
        case .pro: return .orange
        case .esports: return Color.gmPink
        }
    }

    /// Cerceve gorunumu (pro ve esports icin ozel)
    @ViewBuilder
    private var borderOverlay: some View {
        switch skillLevel {
        case .pro:
            Capsule()
                .strokeBorder(Color.orange.opacity(0.5), lineWidth: 1)
        case .esports:
            Capsule()
                .strokeBorder(
                    LinearGradient(
                        colors: [Color.gmPink, Color.gmPurple, Color.gmCyan],
                        startPoint: .leading,
                        endPoint: .trailing
                    ),
                    lineWidth: 1.5
                )
        default:
            Capsule()
                .strokeBorder(textColor.opacity(0.3), lineWidth: 0.5)
        }
    }

    /// Parlama golge rengi (pro ve esports icin belirgin)
    private var glowColor: Color {
        switch skillLevel {
        case .pro: return .orange.opacity(0.4)
        case .esports: return Color.gmPink.opacity(0.5)
        default: return .clear
        }
    }

    /// Parlama yaricapi
    private var glowRadius: CGFloat {
        switch skillLevel {
        case .pro: return 8
        case .esports: return 12
        default: return 0
        }
    }
}

// MARK: - Onizleme

#Preview("RankBadgeView - Tum Seviyeler") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 12) {
            Text("Yetenek Seviyeleri")
                .font(.headline)
                .foregroundColor(.white)

            ForEach(SkillLevel.allCases, id: \.self) { level in
                RankBadgeView(skillLevel: level)
            }
        }
        .padding()
    }
}
