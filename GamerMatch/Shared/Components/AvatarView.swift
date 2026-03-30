import SwiftUI

// MARK: - Kullanici avatar gorunumu
// Profil fotografi, cevrimici durumu gostergesi, seviye rozeti ve neon cerceve icerir.

struct AvatarView: View {

    // MARK: - Ozellikler

    /// Profil fotografi URL'si (nil ise placeholder gosterilir)
    let imageURL: String?

    /// Avatar boyutu (genislik ve yukseklik)
    var size: CGFloat = 64

    /// Kullanicinin cevrimici olup olmadigi
    var isOnline: Bool = false

    /// Kullanicinin seviyesi (nil ise rozet gosterilmez)
    var level: Int? = nil

    // MARK: - Cevrimici noktasi animasyon durumu

    @State private var isPulsing = false

    // MARK: - Govde

    var body: some View {
        ZStack(alignment: .bottomTrailing) {
            // Ana avatar gorunumu
            avatarImage
                .frame(width: size, height: size)
                .clipShape(Circle())
                .overlay(neonBorderRing)

            // Cevrimici durumu gostergesi (sag alt)
            if isOnline {
                onlineIndicator
                    .offset(x: -size * 0.02, y: -size * 0.02)
            }

            // Seviye rozeti (sag ust)
            if let level {
                levelBadge(level: level)
                    .offset(x: size * 0.05, y: -size + size * 0.18)
            }
        }
        .frame(width: size, height: size)
    }

    // MARK: - Alt gorunumler

    /// Profil fotografi veya placeholder
    @ViewBuilder
    private var avatarImage: some View {
        if let imageURL, let url = URL(string: imageURL) {
            AsyncImage(url: url) { phase in
                switch phase {
                case .success(let image):
                    image
                        .resizable()
                        .scaledToFill()
                case .failure:
                    placeholderView
                case .empty:
                    placeholderView
                        .overlay(
                            ProgressView()
                                .progressViewStyle(CircularProgressViewStyle(tint: Color.gmPurple))
                                .scaleEffect(size > 60 ? 1.0 : 0.6)
                        )
                @unknown default:
                    placeholderView
                }
            }
        } else {
            placeholderView
        }
    }

    /// Fotograf yokken gosterilecek varsayilan gorunum
    private var placeholderView: some View {
        Circle()
            .fill(Color.gmSurface)
            .overlay(
                Image(systemName: "person.fill")
                    .font(.system(size: size * 0.4))
                    .foregroundColor(Color.gmTextSecondary)
            )
    }

    /// Neon mor cerceve halkasi
    private var neonBorderRing: some View {
        Circle()
            .strokeBorder(
                LinearGradient(
                    colors: [Color.gmPurple, Color.gmPink, Color.gmPurple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                ),
                lineWidth: size > 60 ? 3 : 2
            )
            .shadow(color: Color.gmPurple.opacity(0.5), radius: 4, x: 0, y: 0)
    }

    /// Yesil nabiz atan cevrimici gostergesi
    private var onlineIndicator: some View {
        Circle()
            .fill(Color.green)
            .frame(width: onlineDotSize, height: onlineDotSize)
            .overlay(
                Circle()
                    .strokeBorder(Color.gmDarkBg, lineWidth: size > 60 ? 2.5 : 1.5)
            )
            .shadow(color: Color.green.opacity(0.8), radius: isPulsing ? 6 : 2)
            .scaleEffect(isPulsing ? 1.15 : 1.0)
            .onAppear {
                withAnimation(
                    .easeInOut(duration: 1.2)
                    .repeatForever(autoreverses: true)
                ) {
                    isPulsing = true
                }
            }
    }

    /// Seviye rozeti (sag ust kosede kucuk daire)
    private func levelBadge(level: Int) -> some View {
        Text("\(level)")
            .font(.system(size: levelBadgeSize * 0.55, weight: .heavy, design: .rounded))
            .foregroundColor(.white)
            .frame(width: levelBadgeSize, height: levelBadgeSize)
            .background(
                Circle()
                    .fill(
                        LinearGradient(
                            colors: [Color.gmPurple, Color.gmPink],
                            startPoint: .top,
                            endPoint: .bottom
                        )
                    )
            )
            .clipShape(Circle())
            .overlay(
                Circle()
                    .strokeBorder(Color.gmDarkBg, lineWidth: size > 60 ? 2 : 1.5)
            )
    }

    // MARK: - Boyut hesaplamalari

    /// Cevrimici noktasi boyutu
    private var onlineDotSize: CGFloat {
        max(size * 0.22, 10)
    }

    /// Seviye rozeti boyutu
    private var levelBadgeSize: CGFloat {
        max(size * 0.3, 16)
    }
}

// MARK: - Onizleme

#Preview("AvatarView - Cesitli Boyutlar") {
    ZStack {
        Color.gmDarkBg.ignoresSafeArea()

        VStack(spacing: 30) {
            Text("Avatar Boyutlari")
                .font(.headline)
                .foregroundColor(.white)

            HStack(spacing: 24) {
                // Kucuk avatar, seviyesiz, cevrimdisi
                AvatarView(imageURL: nil, size: 40, isOnline: false)

                // Orta avatar, cevrimici
                AvatarView(imageURL: nil, size: 64, isOnline: true)

                // Buyuk avatar, cevrimici, seviyeli
                AvatarView(imageURL: nil, size: 100, isOnline: true, level: 42)
            }

            Text("URL ile Avatar")
                .font(.headline)
                .foregroundColor(.white)

            AvatarView(
                imageURL: "https://example.com/avatar.jpg",
                size: 120,
                isOnline: true,
                level: 5
            )
        }
        .padding()
    }
}
