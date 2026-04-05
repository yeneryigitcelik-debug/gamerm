import SwiftUI

// MARK: - Genel amacli kaydirma karti yigini
// Uygulamanin ana eslesme mekanigi icin kullanilir.
// Saga kaydirma = begeni, sola = pas, yukari = super begeni.
// 3D donme efekti, esik bazli tetikleme ve geri cakma animasyonu icerir.

struct SwipeCardStack<Item: Identifiable, CardContent: View>: View {

    // MARK: - Ozellikler

    /// Gosterilecek ogeler listesi
    @Binding var items: [Item]

    /// Sola kaydirma aksiyonu (pas)
    var onSwipeLeft: ((Item) -> Void)? = nil

    /// Saga kaydirma aksiyonu (begeni)
    var onSwipeRight: ((Item) -> Void)? = nil

    /// Yukari kaydirma aksiyonu (super begeni)
    var onSuperLike: ((Item) -> Void)? = nil

    /// Kart icerigini olusturan closure
    let cardContent: (Item) -> CardContent

    // MARK: - Surukleme durumu

    @State private var dragOffset: CGSize = .zero
    @State private var dragRotation: Double = 0

    // MARK: - Sabitler

    /// Aksiyonu tetiklemek icin gereken minimum yatay kaydirma mesafesi
    private let swipeThreshold: CGFloat = 120

    /// Super begeni icin gereken minimum dikey kaydirma mesafesi
    private let superLikeThreshold: CGFloat = -100

    /// Yiginda gorunen maksimum kart sayisi
    private let maxVisibleCards = 3

    /// Arka kartlarin dikey kayma miktari
    private let cardOffset: CGFloat = 8

    /// Arka kartlarin olcek azalma orani
    private let cardScaleDecrement: CGFloat = 0.05

    // MARK: - Govde

    var body: some View {
        ZStack {
            // Arka kartlar (alttan uste dogru)
            ForEach(visibleCards.indices.reversed(), id: \.self) { index in
                if index > 0 {
                    cardView(for: visibleCards[index], at: index)
                }
            }

            // Ust kart (surukleme hareketli)
            if let topItem = visibleCards.first {
                topCardView(for: topItem)
            }
        }
    }

    // MARK: - Goruntulenen kartlar

    /// Yiginda gorunen kartlarin alt kumesi
    private var visibleCards: [Item] {
        Array(items.prefix(maxVisibleCards))
    }

    // MARK: - Kart gorunumleri

    /// Arka kart gorunumu (hafif kayik ve kucultulmus)
    private func cardView(for item: Item, at index: Int) -> some View {
        cardContent(item)
            .scaleEffect(1.0 - CGFloat(index) * cardScaleDecrement)
            .offset(y: CGFloat(index) * cardOffset)
            .allowsHitTesting(false)
    }

    /// Ust kart gorunumu (surukleme hareketi ve katman efektleri ile)
    private func topCardView(for item: Item) -> some View {
        ZStack {
            cardContent(item)

            // Begeni katmani (saga kaydirirken)
            likeOverlay
                .opacity(Double(dragOffset.width / swipeThreshold).clamped(to: 0...1))
                .allowsHitTesting(false)

            // Pas katmani (sola kaydirirken)
            nopeOverlay
                .opacity(Double(-dragOffset.width / swipeThreshold).clamped(to: 0...1))
                .allowsHitTesting(false)

            // Super begeni katmani (yukari kaydirirken)
            superLikeOverlay
                .opacity(Double(-dragOffset.height / abs(superLikeThreshold)).clamped(to: 0...1))
                .allowsHitTesting(false)
        }
        .offset(dragOffset)
        .rotationEffect(.degrees(dragRotation))
        .rotation3DEffect(
            .degrees(dragOffset.width / 15),
            axis: (x: 0, y: 1, z: 0),
            perspective: 0.5
        )
        .gesture(dragGesture)
    }

    // MARK: - Katman gorunumleri

    /// Begeni katmani (yesil tonlu kalp)
    private var likeOverlay: some View {
        ZStack {
            Color.green.opacity(0.2)

            VStack {
                Image(systemName: "heart.fill")
                    .font(.system(size: 60))
                    .foregroundColor(.green)
                    .shadow(color: .green.opacity(0.8), radius: 12)

                Text("swipe.like")
                    .font(.title.weight(.black))
                    .foregroundColor(.green)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    /// Pas katmani (kirmizi tonlu carpi)
    private var nopeOverlay: some View {
        ZStack {
            Color.red.opacity(0.2)

            VStack {
                Image(systemName: "xmark")
                    .font(.system(size: 60, weight: .bold))
                    .foregroundColor(.red)
                    .shadow(color: .red.opacity(0.8), radius: 12)

                Text("swipe.nope")
                    .font(.title.weight(.black))
                    .foregroundColor(.red)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    /// Super begeni katmani (mavi yildiz)
    private var superLikeOverlay: some View {
        ZStack {
            Color.gmCyan.opacity(0.2)

            VStack {
                Image(systemName: "star.fill")
                    .font(.system(size: 60))
                    .foregroundColor(Color.gmCyan)
                    .shadow(color: Color.gmCyan.opacity(0.8), radius: 12)

                Text("swipe.superLike")
                    .font(.title.weight(.black))
                    .foregroundColor(Color.gmCyan)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: 20))
    }

    // MARK: - Surukleme hareketi

    /// Kart surukleme hareketi tanimlayicisi
    private var dragGesture: some Gesture {
        DragGesture()
            .onChanged { value in
                dragOffset = value.translation
                // Yatay suruklemeden donus hesapla
                dragRotation = Double(value.translation.width / 20)
            }
            .onEnded { value in
                handleDragEnd(translation: value.translation)
            }
    }

    /// Surukleme bittiginde esik kontrolu ve aksiyon tetikleme
    private func handleDragEnd(translation: CGSize) {
        guard let topItem = items.first else { return }

        // Super begeni kontrolu (yukari kaydirma)
        if translation.height < superLikeThreshold && abs(translation.width) < swipeThreshold {
            performSuperLike(item: topItem)
            return
        }

        // Saga kaydirma (begeni)
        if translation.width > swipeThreshold {
            performSwipeRight(item: topItem)
            return
        }

        // Sola kaydirma (pas)
        if translation.width < -swipeThreshold {
            performSwipeLeft(item: topItem)
            return
        }

        // Esik asilmadiysa geri cak
        snapBack()
    }

    // MARK: - Kaydirma aksiyonlari

    /// Saga kaydirma animasyonu ve aksiyonu
    private func performSwipeRight(item: Item) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        withAnimation(.easeOut(duration: AppConstants.Animation.standard)) {
            dragOffset = CGSize(width: 500, height: 0)
            dragRotation = 15
        }

        completeSwipe(item: item) {
            onSwipeRight?(item)
        }
    }

    /// Sola kaydirma animasyonu ve aksiyonu
    private func performSwipeLeft(item: Item) {
        let generator = UIImpactFeedbackGenerator(style: .light)
        generator.impactOccurred()

        withAnimation(.easeOut(duration: AppConstants.Animation.standard)) {
            dragOffset = CGSize(width: -500, height: 0)
            dragRotation = -15
        }

        completeSwipe(item: item) {
            onSwipeLeft?(item)
        }
    }

    /// Super begeni animasyonu ve aksiyonu
    private func performSuperLike(item: Item) {
        let generator = UINotificationFeedbackGenerator()
        generator.notificationOccurred(.success)

        withAnimation(.easeOut(duration: AppConstants.Animation.standard)) {
            dragOffset = CGSize(width: 0, height: -800)
            dragRotation = 0
        }

        completeSwipe(item: item) {
            onSuperLike?(item)
        }
    }

    /// Kaydirma tamamlandiktan sonra temizlik
    private func completeSwipe(item: Item, action: @escaping () -> Void) {
        DispatchQueue.main.asyncAfter(deadline: .now() + AppConstants.Animation.standard) {
            // Ogeyi listeden cikar
            items.removeAll { $0.id as AnyHashable == item.id as AnyHashable }
            // Durumu sifirla
            dragOffset = .zero
            dragRotation = 0
            // Aksiyonu cagir
            action()
        }
    }

    /// Esik asilmadiysa karti baslangic konumuna geri cak
    private func snapBack() {
        withAnimation(.interpolatingSpring(stiffness: 200, damping: 20)) {
            dragOffset = .zero
            dragRotation = 0
        }
    }
}

// MARK: - Double deger sinirlandirma yardimcisi

private extension Double {

    /// Degeri belirtilen aralikla sinirlandirir
    func clamped(to range: ClosedRange<Double>) -> Double {
        return Swift.min(Swift.max(self, range.lowerBound), range.upperBound)
    }
}

// MARK: - Onizleme

/// Onizleme icin ornek kart verisi
private struct PreviewCard: Identifiable {
    let id = UUID()
    let name: String
    let color: Color
}

#Preview("SwipeCardStack") {
    struct SwipeCardPreview: View {
        @State private var cards: [PreviewCard] = [
            PreviewCard(name: "AceGamer", color: Color.gmPurple),
            PreviewCard(name: "NightOwl", color: Color.gmPink),
            PreviewCard(name: "ProSlayer", color: Color.gmCyan),
            PreviewCard(name: "CasualKing", color: .orange),
            PreviewCard(name: "SpeedRun99", color: .green),
        ]

        var body: some View {
            ZStack {
                Color.gmDarkBg.ignoresSafeArea()

                VStack {
                    Text("Kalan: \(cards.count)")
                        .foregroundColor(.white)
                        .padding(.top)

                    SwipeCardStack(items: $cards) { card in
                        RoundedRectangle(cornerRadius: 20)
                            .fill(
                                LinearGradient(
                                    colors: [card.color, card.color.opacity(0.5)],
                                    startPoint: .topLeading,
                                    endPoint: .bottomTrailing
                                )
                            )
                            .frame(height: 450)
                            .overlay(
                                Text(card.name)
                                    .font(.largeTitle.weight(.black))
                                    .foregroundColor(.white)
                            )
                            .padding(.horizontal)
                    }

                    Spacer()
                }
            }
        }
    }

    return SwipeCardPreview()
}
