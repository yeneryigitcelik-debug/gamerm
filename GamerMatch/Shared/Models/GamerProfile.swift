import Foundation

// MARK: - Oyuncu Profili
// Kullanicinin oyun tercihleri, platformlari, oyun tarzlari ve kisilik ozelliklerini icerir.

struct GamerProfile: Codable {

    // MARK: - Oyun tercihleri

    /// Favori oyunlar (maksimum 10 adet)
    var favoriteGames: [Game]
    var platforms: [GamingPlatform]
    var gamingStyle: GamingStyle
    var skillLevel: SkillLevel
    var playSchedule: PlaySchedule

    // MARK: - Platform baglantilari

    var steamID: String?
    var riotID: String?
    var xboxGamertag: String?
    var psnID: String?
    var nintendoFC: String?
    var discordTag: String?
    var twitchUsername: String?

    // MARK: - Detayli tercihler

    var favoriteGenres: [GameGenre]
    var weeklyPlayHours: HoursRange
    var lookingFor: [LookingFor]
    var personalityTraits: [GamerTrait]

    // MARK: - Limitler

    /// Bir kullanicinin ekleyebilecegi maksimum favori oyun sayisi
    static let maxFavoriteGames = 10
}

// MARK: - Oyun Platformu

enum GamingPlatform: String, Codable, CaseIterable {
    case pc
    case playstation
    case xbox
    case nintendo
    case mobile
    case steamDeck

    /// Kullanici arayuzunde gosterilecek platform adi
    var displayName: String {
        switch self {
        case .pc:
            return "PC"
        case .playstation:
            return "PlayStation"
        case .xbox:
            return "Xbox"
        case .nintendo:
            return "Nintendo"
        case .mobile:
            return "Mobile"
        case .steamDeck:
            return "Steam Deck"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .pc:
            return "desktopcomputer"
        case .playstation:
            return "logo.playstation"
        case .xbox:
            return "logo.xbox"
        case .nintendo:
            return "gamecontroller"
        case .mobile:
            return "iphone"
        case .steamDeck:
            return "rectangle.and.hand.point.up.left"
        }
    }
}

// MARK: - Oyun Tarzi

enum GamingStyle: String, Codable, CaseIterable {
    case competitive
    case casual
    case mixed
    case contentCreator = "content_creator"
    case speedrunner
    case collector

    /// Kullanici arayuzunde gosterilecek oyun tarzi
    var displayName: String {
        switch self {
        case .competitive:
            return "Competitive"
        case .casual:
            return "Casual"
        case .mixed:
            return "Mixed"
        case .contentCreator:
            return "Content Creator"
        case .speedrunner:
            return "Speedrunner"
        case .collector:
            return "Collector"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .competitive:
            return "flame.fill"
        case .casual:
            return "leaf.fill"
        case .mixed:
            return "arrow.triangle.merge"
        case .contentCreator:
            return "video.fill"
        case .speedrunner:
            return "hare.fill"
        case .collector:
            return "star.fill"
        }
    }
}

// MARK: - Yetenek Seviyesi

enum SkillLevel: String, Codable, CaseIterable {
    case noob
    case casual
    case average
    case aboveAverage
    case pro
    case esports

    /// Kullanici arayuzunde gosterilecek seviye adi
    var displayName: String {
        switch self {
        case .noob:
            return "Noob"
        case .casual:
            return "Casual"
        case .average:
            return "Average"
        case .aboveAverage:
            return "Above Average"
        case .pro:
            return "Pro"
        case .esports:
            return "Esports"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .noob:
            return "star"
        case .casual:
            return "star.leadinghalf.filled"
        case .average:
            return "star.fill"
        case .aboveAverage:
            return "star.circle"
        case .pro:
            return "star.circle.fill"
        case .esports:
            return "trophy.fill"
        }
    }

    /// Seviyenin sayisal karsiligi (0-5 arasi)
    var numericValue: Int {
        switch self {
        case .noob: return 0
        case .casual: return 1
        case .average: return 2
        case .aboveAverage: return 3
        case .pro: return 4
        case .esports: return 5
        }
    }
}

// MARK: - Oyun Turu

enum GameGenre: String, Codable, CaseIterable {
    case fps
    case moba
    case rpg
    case mmorpg
    case battleRoyale
    case strategy
    case racing
    case sports
    case fighting
    case horror
    case simulation
    case sandbox
    case puzzle
    case visualNovel
    case rhythm
    case roguelike
    case soulslike
    case metroidvania

    /// Kullanici arayuzunde gosterilecek tur adi
    var displayName: String {
        switch self {
        case .fps:
            return "FPS"
        case .moba:
            return "MOBA"
        case .rpg:
            return "RPG"
        case .mmorpg:
            return "MMORPG"
        case .battleRoyale:
            return "Battle Royale"
        case .strategy:
            return "Strategy"
        case .racing:
            return "Racing"
        case .sports:
            return "Sports"
        case .fighting:
            return "Fighting"
        case .horror:
            return "Horror"
        case .simulation:
            return "Simulation"
        case .sandbox:
            return "Sandbox"
        case .puzzle:
            return "Puzzle"
        case .visualNovel:
            return "Visual Novel"
        case .rhythm:
            return "Rhythm"
        case .roguelike:
            return "Roguelike"
        case .soulslike:
            return "Soulslike"
        case .metroidvania:
            return "Metroidvania"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .fps:
            return "target"
        case .moba:
            return "person.3.fill"
        case .rpg:
            return "shield.fill"
        case .mmorpg:
            return "globe"
        case .battleRoyale:
            return "crown.fill"
        case .strategy:
            return "brain.head.profile"
        case .racing:
            return "car.fill"
        case .sports:
            return "sportscourt.fill"
        case .fighting:
            return "figure.martial.arts"
        case .horror:
            return "eye.trianglebadge.exclamationmark"
        case .simulation:
            return "gearshape.2.fill"
        case .sandbox:
            return "cube.fill"
        case .puzzle:
            return "puzzlepiece.fill"
        case .visualNovel:
            return "book.fill"
        case .rhythm:
            return "music.note"
        case .roguelike:
            return "dice.fill"
        case .soulslike:
            return "flame"
        case .metroidvania:
            return "map.fill"
        }
    }
}

// MARK: - Oyuncu Kisilik Ozelligi

enum GamerTrait: String, Codable, CaseIterable {
    case tryhard
    case casual
    case strategist
    case shotcaller
    case supportMain = "support_main"
    case loreLover = "lore_lover"
    case achievementHunter = "achievement_hunter"
    case modder
    case speedrunner
    case toxicFree = "toxic_free"
    case nightOwl = "night_owl"
    case weekendWarrior = "weekend_warrior"
    case streamer

    /// Kullanici arayuzunde gosterilecek ozellik adi
    var displayName: String {
        switch self {
        case .tryhard:
            return "Tryhard"
        case .casual:
            return "Casual"
        case .strategist:
            return "Strategist"
        case .shotcaller:
            return "Shot Caller"
        case .supportMain:
            return "Support Main"
        case .loreLover:
            return "Lore Lover"
        case .achievementHunter:
            return "Achievement Hunter"
        case .modder:
            return "Modder"
        case .speedrunner:
            return "Speedrunner"
        case .toxicFree:
            return "Toxic-Free"
        case .nightOwl:
            return "Night Owl"
        case .weekendWarrior:
            return "Weekend Warrior"
        case .streamer:
            return "Streamer"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .tryhard:
            return "flame.fill"
        case .casual:
            return "leaf.fill"
        case .strategist:
            return "brain.head.profile"
        case .shotcaller:
            return "megaphone.fill"
        case .supportMain:
            return "cross.circle.fill"
        case .loreLover:
            return "book.closed.fill"
        case .achievementHunter:
            return "trophy.fill"
        case .modder:
            return "wrench.and.screwdriver.fill"
        case .speedrunner:
            return "timer"
        case .toxicFree:
            return "heart.circle.fill"
        case .nightOwl:
            return "moon.fill"
        case .weekendWarrior:
            return "calendar.badge.clock"
        case .streamer:
            return "video.fill"
        }
    }
}

// MARK: - Aranan Eslesme Turu

enum LookingFor: String, Codable, CaseIterable {
    case duoPartner
    case raidTeam
    case casualFriend
    case relationship
    case gamingBuddy
    case mentor
    case student
    case contentCollab

    /// Kullanici arayuzunde gosterilecek eslesme turu
    var displayName: String {
        switch self {
        case .duoPartner:
            return "Duo Partner"
        case .raidTeam:
            return "Raid Team"
        case .casualFriend:
            return "Casual Friend"
        case .relationship:
            return "Relationship"
        case .gamingBuddy:
            return "Gaming Buddy"
        case .mentor:
            return "Mentor"
        case .student:
            return "Student"
        case .contentCollab:
            return "Content Collab"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .duoPartner:
            return "person.2.fill"
        case .raidTeam:
            return "person.3.sequence.fill"
        case .casualFriend:
            return "hand.wave.fill"
        case .relationship:
            return "heart.fill"
        case .gamingBuddy:
            return "gamecontroller.fill"
        case .mentor:
            return "graduationcap.fill"
        case .student:
            return "book.fill"
        case .contentCollab:
            return "video.badge.plus"
        }
    }
}

// MARK: - Zaman Dilimi

enum TimeSlot: String, Codable, CaseIterable {
    case morning
    case afternoon
    case evening
    case night
    case lateNight

    /// Kullanici arayuzunde gosterilecek zaman dilimi
    var displayName: String {
        switch self {
        case .morning:
            return "Morning (6AM - 12PM)"
        case .afternoon:
            return "Afternoon (12PM - 5PM)"
        case .evening:
            return "Evening (5PM - 9PM)"
        case .night:
            return "Night (9PM - 12AM)"
        case .lateNight:
            return "Late Night (12AM - 6AM)"
        }
    }

    /// SF Symbol ikon adi
    var iconName: String {
        switch self {
        case .morning:
            return "sunrise.fill"
        case .afternoon:
            return "sun.max.fill"
        case .evening:
            return "sunset.fill"
        case .night:
            return "moon.fill"
        case .lateNight:
            return "moon.stars.fill"
        }
    }
}

// MARK: - Haftanin Gunu

enum DayOfWeek: String, Codable, CaseIterable {
    case monday
    case tuesday
    case wednesday
    case thursday
    case friday
    case saturday
    case sunday

    /// Kullanici arayuzunde gosterilecek gun adi
    var displayName: String {
        switch self {
        case .monday:
            return "Monday"
        case .tuesday:
            return "Tuesday"
        case .wednesday:
            return "Wednesday"
        case .thursday:
            return "Thursday"
        case .friday:
            return "Friday"
        case .saturday:
            return "Saturday"
        case .sunday:
            return "Sunday"
        }
    }

    /// Kisaltilmis gun adi
    var shortName: String {
        switch self {
        case .monday:
            return "Mon"
        case .tuesday:
            return "Tue"
        case .wednesday:
            return "Wed"
        case .thursday:
            return "Thu"
        case .friday:
            return "Fri"
        case .saturday:
            return "Sat"
        case .sunday:
            return "Sun"
        }
    }
}

// MARK: - Saat Araligi

/// Haftalik oyun saatlerini belirlemek icin kullanilan aralik yapisi
struct HoursRange: Codable {
    var min: Int
    var max: Int

    /// Okunabilir format (ornegin: "10-20 saat")
    var displayString: String {
        return "\(min)-\(max) hours"
    }
}

// MARK: - Oyun Programi

/// Kullanicinin tercih ettigi oyun zamanlari ve gun bilgilerini icerir
struct PlaySchedule: Codable {
    var preferredDays: [DayOfWeek]
    var preferredTimeSlot: TimeSlot
    var timezone: String
}

// MARK: - Onizleme icin ornek veri

extension GamerProfile {

    static let preview = GamerProfile(
        favoriteGames: [Game.preview],
        platforms: [.pc, .playstation],
        gamingStyle: .competitive,
        skillLevel: .aboveAverage,
        playSchedule: PlaySchedule(
            preferredDays: [.friday, .saturday, .sunday],
            preferredTimeSlot: .night,
            timezone: "Europe/Istanbul"
        ),
        steamID: "76561198000000000",
        riotID: "AceGamer#TR1",
        xboxGamertag: nil,
        psnID: "AceGamer_PSN",
        nintendoFC: nil,
        discordTag: "AceGamer#1337",
        twitchUsername: "acegamer_live",
        favoriteGenres: [.fps, .rpg, .mmorpg],
        weeklyPlayHours: HoursRange(min: 10, max: 25),
        lookingFor: [.duoPartner, .raidTeam],
        personalityTraits: [.tryhard, .shotcaller, .nightOwl]
    )
}
