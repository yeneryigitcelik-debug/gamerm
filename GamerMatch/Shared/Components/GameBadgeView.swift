import SwiftUI

// MARK: - Oyun rozeti gorunumu
// Bir oyunu kapsul seklinde kompakt bir rozet olarak gosterir.
// Oyun ikonu/gorseli ve ismi iceren yatay kapsul tasarimi.

struct GameBadgeView: View {

    // MARK: - Ozellikler

    /// Gosterilecek oyun
    let game: Game

    /// Dokunma aksiyonu (detay sayfasina yonlendirme icin)
    var onTap: (() -> Void)? = nil

    // MARK: - Govde

    var body: some View {
        Button(action: {
            // Hafif dokunma hissiyati
            let generator = UIImpactFeedbackGenerator(style: .light)
            generator.impactOccurred()
            onTap?()
        }) {
            HStack(spacing: 6) {
                gameIcon
                gameNameText
            }
            .padding(.horizontal, 10)
            .padding(.vertical, 6)
            .background(Color.gmSurface)
            .clipShape(Capsule())
            .overlay(
                Capsule()
                    .strokeBorder(Color.gmBorder, lineWidth: 1)
            )
        }
        .buttonStyle(GameBadgeButtonStyle())
    }

    // MARK: - Alt gorunumler

    /// Oyun ikonu veya kapak gorseli
    @ViewBuilder
    private var gameIcon: some View {
        if let coverURL = game.coverImageURL, let url = URL(string: coverURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(width: 20, height: 20)
                        .clipShape(RoundedRectangle(cornerRadius: 4))
                case .failure, .empty:
                    genreIcon
                @unknown default:
                    genreIcon
                }
            }
        } else {
            genreIcon
        }
    }

    /// Tur bazli varsayilan ikon
    private var genreIcon: some View {
        Image(systemName: game.genre.iconName)
            .font(.system(size: 12, weight: .semibold))
            .foregroundColor(Color.gmPurple)
            .frame(width: 20, height: 20)
    }

    /// Oyun adi
    private var gameNameText: some View {
        Text(game.name)
            .font(.caption.weight(.semibold))
            .foregroundColor(Color.gmTextPrimary)
            .lineLimit(1)
    }
}

// MARK: - Rozet buton stili (basildiginda hafif olcekleme)

private struct GameBadgeButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.93 : 1.0)
            .opacity(configuration.isPressed ? 0.8 : 1.0)
            .animation(.easeInOut(duration: 0.12), value: configuration.isPressed)
    }
}

// MARK: - Onizleme

#Preview("GameBadgeView") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 16) {
            Text("Oyun Rozetleri")
                .font(.headline)
                .foregroundColor(.white)

            // Tekli rozet
            GameBadgeView(game: .preview) {
                print("Valorant tapped")
            }

            // Yatay sarmalanan rozet listesi
            FlowLayout(spacing: 8) {
                ForEach(Game.previewList) { game in
                    GameBadgeView(game: game)
                }
            }
        }
        .padding()
    }
}

// MARK: - Yatay akis duzen yardimcisi
// Rozetlerin satir sonuna gelince alta kaymasini saglar.

struct FlowLayout: Layout {

    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let result = computeLayout(proposal: proposal, subviews: subviews)
        return result.size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = computeLayout(proposal: proposal, subviews: subviews)

        for (index, position) in result.positions.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + position.x, y: bounds.minY + position.y),
                proposal: ProposedViewSize(result.sizes[index])
            )
        }
    }

    /// Satirlara gore alt gorunum konumlarini hesaplar
    private func computeLayout(proposal: ProposedViewSize, subviews: Subviews) -> LayoutResult {
        let maxWidth = proposal.width ?? .infinity
        var positions: [CGPoint] = []
        var sizes: [CGSize] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var lineHeight: CGFloat = 0

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            sizes.append(size)

            // Satir sonuna geldiyse bir alt satira gec
            if currentX + size.width > maxWidth, currentX > 0 {
                currentX = 0
                currentY += lineHeight + spacing
                lineHeight = 0
            }

            positions.append(CGPoint(x: currentX, y: currentY))
            lineHeight = max(lineHeight, size.height)
            currentX += size.width + spacing
        }

        let totalHeight = currentY + lineHeight
        return LayoutResult(
            size: CGSize(width: maxWidth, height: totalHeight),
            positions: positions,
            sizes: sizes
        )
    }

    /// Duzen hesaplama sonucu
    private struct LayoutResult {
        let size: CGSize
        let positions: [CGPoint]
        let sizes: [CGSize]
    }
}
