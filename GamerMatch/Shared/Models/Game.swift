import Foundation

// MARK: - Oyun Modeli
// Uygulamada listelenen ve kullanici profillerinde gosterilen oyun bilgilerini icerir.

struct Game: Codable, Identifiable, Hashable {

    let id: String
    var name: String
    var coverImageURL: String?
    var genre: GameGenre
    var platforms: [GamingPlatform]
    var hoursPlayed: Int?
    var rank: String?
    var isFavorite: Bool

    // MARK: - Hashable uyumu

    static func == (lhs: Game, rhs: Game) -> Bool {
        return lhs.id == rhs.id
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
}

// MARK: - Yardimci hesaplamalar

extension Game {

    /// Oynanan saat bilgisinin okunabilir formati
    var formattedHoursPlayed: String? {
        guard let hours = hoursPlayed else { return nil }
        if hours >= 1000 {
            let thousands = Double(hours) / 1000.0
            return String(format: "%.1fK hours", thousands)
        }
        return "\(hours) hours"
    }

    /// Oyunun mevcut oldugu platformlarin okunabilir listesi
    var platformsDisplayString: String {
        return platforms.map { $0.displayName }.joined(separator: ", ")
    }
}

// MARK: - Onizleme icin ornek veriler

extension Game {

    static let preview = Game(
        id: "game-valorant",
        name: "Valorant",
        coverImageURL: "https://example.com/valorant-cover.jpg",
        genre: .fps,
        platforms: [.pc],
        hoursPlayed: 1250,
        rank: "Diamond 2",
        isFavorite: true
    )

    static let previewList: [Game] = [
        Game(
            id: "game-valorant",
            name: "Valorant",
            coverImageURL: nil,
            genre: .fps,
            platforms: [.pc],
            hoursPlayed: 1250,
            rank: "Diamond 2",
            isFavorite: true
        ),
        Game(
            id: "game-elden-ring",
            name: "Elden Ring",
            coverImageURL: nil,
            genre: .soulslike,
            platforms: [.pc, .playstation, .xbox],
            hoursPlayed: 320,
            rank: nil,
            isFavorite: true
        ),
        Game(
            id: "game-league-of-legends",
            name: "League of Legends",
            coverImageURL: nil,
            genre: .moba,
            platforms: [.pc],
            hoursPlayed: 3500,
            rank: "Platinum 1",
            isFavorite: false
        )
    ]
}
