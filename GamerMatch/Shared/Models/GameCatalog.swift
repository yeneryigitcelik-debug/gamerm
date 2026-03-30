import Foundation

// MARK: - Oyun Katalogu
// Uygulamada kullanilan tum oyunlarin merkezi veritabani.
// Her oyun dogru platform bilgisi, tur ve benzersiz kimlik ile tanimlanmistir.
// Kapak gorselleri Firebase Storage uzerinden dinamik olarak yuklenecektir.

enum GameCatalog {

    // MARK: - Kisayol tanimlar

    /// Platform kisaltmalari — tekrar eden platform listelerini kisaltmak icin
    private static let pc: [GamingPlatform] = [.pc]
    private static let ps: [GamingPlatform] = [.playstation]
    private static let allPlatforms: [GamingPlatform] = [.pc, .playstation, .xbox, .nintendo, .mobile, .steamDeck]
    private static let pcPS: [GamingPlatform] = [.pc, .playstation]
    private static let pcXbox: [GamingPlatform] = [.pc, .xbox]
    private static let pcPSXbox: [GamingPlatform] = [.pc, .playstation, .xbox]
    private static let pcPSXboxSwitch: [GamingPlatform] = [.pc, .playstation, .xbox, .nintendo]
    private static let consolesOnly: [GamingPlatform] = [.playstation, .xbox, .nintendo]
    private static let pcMobile: [GamingPlatform] = [.pc, .mobile]
    private static let pcPSXboxMobile: [GamingPlatform] = [.pc, .playstation, .xbox, .mobile]

    // MARK: - Yardimci fonksiyon

    /// Tekrar eden Game olusturma sablonu
    private static func game(
        _ id: String,
        name: String,
        genre: GameGenre,
        platforms: [GamingPlatform]
    ) -> Game {
        Game(
            id: id,
            name: name,
            coverImageURL: nil,
            genre: genre,
            platforms: platforms,
            hoursPlayed: nil,
            rank: nil,
            isFavorite: false
        )
    }

    // =========================================================================
    // MARK: - FPS Oyunlari (19 oyun)
    // Birinci sahis nisan oyunlari — rekabetci ve takim tabanli
    // =========================================================================

    static let fpsGames: [Game] = [
        game("valorant", name: "Valorant", genre: .fps, platforms: pc),
        game("counter-strike-2", name: "Counter-Strike 2", genre: .fps, platforms: pc),
        game("overwatch-2", name: "Overwatch 2", genre: .fps, platforms: pcPSXbox),
        game("call-of-duty-warzone", name: "Call of Duty: Warzone", genre: .fps, platforms: pcPSXbox),
        game("apex-legends", name: "Apex Legends", genre: .fps, platforms: pcPSXbox),
        game("rainbow-six-siege", name: "Rainbow Six Siege", genre: .fps, platforms: pcPSXbox),
        game("destiny-2", name: "Destiny 2", genre: .fps, platforms: pcPSXbox),
        game("doom-eternal", name: "DOOM Eternal", genre: .fps, platforms: pcPSXboxSwitch),
        game("halo-infinite", name: "Halo Infinite", genre: .fps, platforms: pcXbox),
        game("battlefield-2042", name: "Battlefield 2042", genre: .fps, platforms: pcPSXbox),
        game("team-fortress-2", name: "Team Fortress 2", genre: .fps, platforms: pc),
        game("titanfall-2", name: "Titanfall 2", genre: .fps, platforms: pcPSXbox),
        game("escape-from-tarkov", name: "Escape from Tarkov", genre: .fps, platforms: pc),
        game("hunt-showdown", name: "Hunt: Showdown", genre: .fps, platforms: pcPSXbox),
        game("ready-or-not", name: "Ready or Not", genre: .fps, platforms: pc),
        game("the-finals", name: "The Finals", genre: .fps, platforms: pcPSXbox),
        game("xdefiant", name: "XDefiant", genre: .fps, platforms: pcPSXbox),
        game("delta-force", name: "Delta Force", genre: .fps, platforms: pcPSXbox),
        game("insurgency-sandstorm", name: "Insurgency: Sandstorm", genre: .fps, platforms: pcPSXbox),
    ]

    // =========================================================================
    // MARK: - MOBA Oyunlari (7 oyun)
    // Cok oyunculu cevrimici savas arenasi
    // =========================================================================

    static let mobaGames: [Game] = [
        game("league-of-legends", name: "League of Legends", genre: .moba, platforms: pc),
        game("dota-2", name: "Dota 2", genre: .moba, platforms: pc),
        game("smite-2", name: "Smite 2", genre: .moba, platforms: pcPSXbox),
        game("heroes-of-the-storm", name: "Heroes of the Storm", genre: .moba, platforms: pc),
        game("mobile-legends-bang-bang", name: "Mobile Legends: Bang Bang", genre: .moba, platforms: [.mobile]),
        game("wild-rift", name: "League of Legends: Wild Rift", genre: .moba, platforms: [.mobile]),
        game("arena-of-valor", name: "Arena of Valor", genre: .moba, platforms: [.mobile, .nintendo]),
    ]

    // =========================================================================
    // MARK: - RPG Oyunlari (15 oyun)
    // Rol yapma oyunlari — hikaye odakli, karakter gelistirme
    // =========================================================================

    static let rpgGames: [Game] = [
        game("the-witcher-3", name: "The Witcher 3: Wild Hunt", genre: .rpg, platforms: pcPSXboxSwitch),
        game("cyberpunk-2077", name: "Cyberpunk 2077", genre: .rpg, platforms: pcPSXbox),
        game("baldurs-gate-3", name: "Baldur's Gate 3", genre: .rpg, platforms: [.pc, .playstation, .xbox]),
        game("starfield", name: "Starfield", genre: .rpg, platforms: pcXbox),
        game("final-fantasy-xvi", name: "Final Fantasy XVI", genre: .rpg, platforms: pcPS),
        game("final-fantasy-vii-rebirth", name: "Final Fantasy VII Rebirth", genre: .rpg, platforms: pcPS),
        game("diablo-iv", name: "Diablo IV", genre: .rpg, platforms: pcPSXbox),
        game("path-of-exile-2", name: "Path of Exile 2", genre: .rpg, platforms: pcPSXbox),
        game("dragon-age-the-veilguard", name: "Dragon Age: The Veilguard", genre: .rpg, platforms: pcPSXbox),
        game("persona-5-royal", name: "Persona 5 Royal", genre: .rpg, platforms: pcPSXboxSwitch),
        game("dragons-dogma-2", name: "Dragon's Dogma 2", genre: .rpg, platforms: pcPSXbox),
        game("divinity-original-sin-2", name: "Divinity: Original Sin 2", genre: .rpg, platforms: pcPSXboxSwitch),
        game("skyrim", name: "The Elder Scrolls V: Skyrim", genre: .rpg, platforms: pcPSXboxSwitch),
        game("mass-effect-legendary", name: "Mass Effect Legendary Edition", genre: .rpg, platforms: pcPSXbox),
        game("kingdom-come-deliverance-2", name: "Kingdom Come: Deliverance 2", genre: .rpg, platforms: pcPSXbox),
    ]

    // =========================================================================
    // MARK: - MMORPG Oyunlari (8 oyun)
    // Devasa cok oyunculu cevrimici rol yapma oyunlari
    // =========================================================================

    static let mmorpgGames: [Game] = [
        game("world-of-warcraft", name: "World of Warcraft", genre: .mmorpg, platforms: pc),
        game("final-fantasy-xiv", name: "Final Fantasy XIV", genre: .mmorpg, platforms: [.pc, .playstation, .xbox]),
        game("guild-wars-2", name: "Guild Wars 2", genre: .mmorpg, platforms: pc),
        game("lost-ark", name: "Lost Ark", genre: .mmorpg, platforms: pc),
        game("elder-scrolls-online", name: "The Elder Scrolls Online", genre: .mmorpg, platforms: pcPSXbox),
        game("black-desert-online", name: "Black Desert Online", genre: .mmorpg, platforms: pcPSXboxMobile),
        game("new-world", name: "New World: Aeternum", genre: .mmorpg, platforms: pcPSXbox),
        game("swtor", name: "Star Wars: The Old Republic", genre: .mmorpg, platforms: pc),
    ]

    // =========================================================================
    // MARK: - Battle Royale Oyunlari (7 oyun)
    // Son kalan kazanir turundeki cok oyunculu hayatta kalma oyunlari
    // =========================================================================

    static let battleRoyaleGames: [Game] = [
        game("fortnite", name: "Fortnite", genre: .battleRoyale, platforms: pcPSXboxSwitch + [.mobile]),
        game("pubg-battlegrounds", name: "PUBG: Battlegrounds", genre: .battleRoyale, platforms: pcPSXboxMobile),
        game("apex-legends-br", name: "Apex Legends", genre: .battleRoyale, platforms: pcPSXbox),
        game("call-of-duty-warzone-br", name: "Call of Duty: Warzone", genre: .battleRoyale, platforms: pcPSXbox),
        game("fall-guys", name: "Fall Guys", genre: .battleRoyale, platforms: pcPSXboxSwitch),
        game("naraka-bladepoint", name: "Naraka: Bladepoint", genre: .battleRoyale, platforms: pcPSXbox),
        game("warzone-mobile", name: "Warzone Mobile", genre: .battleRoyale, platforms: [.mobile]),
    ]

    // =========================================================================
    // MARK: - Strateji Oyunlari (11 oyun)
    // Taktiksel dusunme ve planlama gerektiren oyunlar
    // =========================================================================

    static let strategyGames: [Game] = [
        game("civilization-vi", name: "Civilization VI", genre: .strategy, platforms: pcPSXboxSwitch),
        game("age-of-empires-iv", name: "Age of Empires IV", genre: .strategy, platforms: pcXbox),
        game("stellaris", name: "Stellaris", genre: .strategy, platforms: pcPSXbox),
        game("total-war-warhammer-iii", name: "Total War: Warhammer III", genre: .strategy, platforms: pc),
        game("xcom-2", name: "XCOM 2", genre: .strategy, platforms: pcPSXboxSwitch),
        game("crusader-kings-iii", name: "Crusader Kings III", genre: .strategy, platforms: pcPSXbox),
        game("starcraft-ii", name: "StarCraft II", genre: .strategy, platforms: pc),
        game("company-of-heroes-3", name: "Company of Heroes 3", genre: .strategy, platforms: pcPSXbox),
        game("age-of-mythology-retold", name: "Age of Mythology: Retold", genre: .strategy, platforms: pcXbox),
        game("frostpunk-2", name: "Frostpunk 2", genre: .strategy, platforms: pcPSXbox),
        game("humankind", name: "Humankind", genre: .strategy, platforms: pcPSXbox),
    ]

    // =========================================================================
    // MARK: - Yaris Oyunlari (8 oyun)
    // Arac ve hiz odakli rekabetci oyunlar
    // =========================================================================

    static let racingGames: [Game] = [
        game("forza-horizon-5", name: "Forza Horizon 5", genre: .racing, platforms: pcXbox),
        game("gran-turismo-7", name: "Gran Turismo 7", genre: .racing, platforms: ps),
        game("need-for-speed-unbound", name: "Need for Speed: Unbound", genre: .racing, platforms: pcPSXbox),
        game("f1-24", name: "F1 24", genre: .racing, platforms: pcPSXbox),
        game("mario-kart-8-deluxe", name: "Mario Kart 8 Deluxe", genre: .racing, platforms: [.nintendo]),
        game("assetto-corsa-competizione", name: "Assetto Corsa Competizione", genre: .racing, platforms: pcPSXbox),
        game("dirt-rally-2", name: "Dirt Rally 2.0", genre: .racing, platforms: pcPSXbox),
        game("forza-motorsport", name: "Forza Motorsport", genre: .racing, platforms: pcXbox),
    ]

    // =========================================================================
    // MARK: - Spor Oyunlari (8 oyun)
    // Gercek spor dallarini simule eden oyunlar
    // =========================================================================

    static let sportsGames: [Game] = [
        game("ea-fc-25", name: "EA FC 25", genre: .sports, platforms: pcPSXboxSwitch + [.mobile]),
        game("nba-2k25", name: "NBA 2K25", genre: .sports, platforms: pcPSXboxSwitch),
        game("madden-nfl-25", name: "Madden NFL 25", genre: .sports, platforms: pcPSXbox),
        game("wwe-2k24", name: "WWE 2K24", genre: .sports, platforms: pcPSXbox),
        game("mlb-the-show-24", name: "MLB The Show 24", genre: .sports, platforms: [.playstation, .xbox, .nintendo]),
        game("rocket-league", name: "Rocket League", genre: .sports, platforms: pcPSXboxSwitch),
        game("pga-tour-2k23", name: "PGA Tour 2K23", genre: .sports, platforms: pcPSXbox),
        game("efootball-2025", name: "eFootball 2025", genre: .sports, platforms: pcPSXboxMobile),
    ]

    // =========================================================================
    // MARK: - Dovus Oyunlari (8 oyun)
    // Birebir veya takim tabanli dovus oyunlari
    // =========================================================================

    static let fightingGames: [Game] = [
        game("street-fighter-6", name: "Street Fighter 6", genre: .fighting, platforms: pcPSXbox),
        game("tekken-8", name: "Tekken 8", genre: .fighting, platforms: pcPSXbox),
        game("mortal-kombat-1", name: "Mortal Kombat 1", genre: .fighting, platforms: pcPSXboxSwitch),
        game("super-smash-bros-ultimate", name: "Super Smash Bros. Ultimate", genre: .fighting, platforms: [.nintendo]),
        game("guilty-gear-strive", name: "Guilty Gear Strive", genre: .fighting, platforms: pcPSXbox),
        game("dragon-ball-fighterz", name: "Dragon Ball FighterZ", genre: .fighting, platforms: pcPSXboxSwitch),
        game("granblue-fantasy-versus-rising", name: "Granblue Fantasy Versus: Rising", genre: .fighting, platforms: pcPS),
        game("under-night-in-birth-ii", name: "Under Night In-Birth II Sys:Celes", genre: .fighting, platforms: pcPS),
    ]

    // =========================================================================
    // MARK: - Korku Oyunlari (9 oyun)
    // Gerilim, korku ve hayatta kalma temalari
    // =========================================================================

    static let horrorGames: [Game] = [
        game("resident-evil-4-remake", name: "Resident Evil 4 Remake", genre: .horror, platforms: pcPSXbox),
        game("silent-hill-2-remake", name: "Silent Hill 2 Remake", genre: .horror, platforms: pcPS),
        game("dead-by-daylight", name: "Dead by Daylight", genre: .horror, platforms: pcPSXboxSwitch + [.mobile]),
        game("phasmophobia", name: "Phasmophobia", genre: .horror, platforms: pcPSXbox),
        game("outlast-trials", name: "The Outlast Trials", genre: .horror, platforms: pcPSXbox),
        game("alan-wake-2", name: "Alan Wake 2", genre: .horror, platforms: pcPSXbox),
        game("the-callisto-protocol", name: "The Callisto Protocol", genre: .horror, platforms: pcPSXbox),
        game("amnesia-the-bunker", name: "Amnesia: The Bunker", genre: .horror, platforms: pcPSXbox),
        game("lethal-company", name: "Lethal Company", genre: .horror, platforms: pc),
    ]

    // =========================================================================
    // MARK: - Simulasyon Oyunlari (10 oyun)
    // Gercek hayat veya hayali senaryolari simule eden oyunlar
    // =========================================================================

    static let simulationGames: [Game] = [
        game("the-sims-4", name: "The Sims 4", genre: .simulation, platforms: pcPSXbox),
        game("stardew-valley", name: "Stardew Valley", genre: .simulation, platforms: pcPSXboxSwitch + [.mobile]),
        game("animal-crossing-new-horizons", name: "Animal Crossing: New Horizons", genre: .simulation, platforms: [.nintendo]),
        game("cities-skylines-ii", name: "Cities: Skylines II", genre: .simulation, platforms: pcPSXbox),
        game("planet-coaster-2", name: "Planet Coaster 2", genre: .simulation, platforms: pcPSXbox),
        game("microsoft-flight-simulator-2024", name: "Microsoft Flight Simulator 2024", genre: .simulation, platforms: pcXbox),
        game("farming-simulator-25", name: "Farming Simulator 25", genre: .simulation, platforms: pcPSXbox),
        game("euro-truck-simulator-2", name: "Euro Truck Simulator 2", genre: .simulation, platforms: pc),
        game("satisfactory", name: "Satisfactory", genre: .simulation, platforms: pc),
        game("factorio", name: "Factorio", genre: .simulation, platforms: [.pc, .nintendo]),
    ]

    // =========================================================================
    // MARK: - Sandbox Oyunlari (9 oyun)
    // Acik dunya, insaat ve hayatta kalma odakli oyunlar
    // =========================================================================

    static let sandboxGames: [Game] = [
        game("minecraft", name: "Minecraft", genre: .sandbox, platforms: allPlatforms),
        game("terraria", name: "Terraria", genre: .sandbox, platforms: pcPSXboxSwitch + [.mobile]),
        game("no-mans-sky", name: "No Man's Sky", genre: .sandbox, platforms: pcPSXboxSwitch),
        game("rust", name: "Rust", genre: .sandbox, platforms: pcPSXbox),
        game("ark-survival-ascended", name: "ARK: Survival Ascended", genre: .sandbox, platforms: pcPSXbox),
        game("valheim", name: "Valheim", genre: .sandbox, platforms: [.pc, .xbox]),
        game("7-days-to-die", name: "7 Days to Die", genre: .sandbox, platforms: pcPSXbox),
        game("palworld", name: "Palworld", genre: .sandbox, platforms: pcXbox),
        game("space-engineers", name: "Space Engineers", genre: .sandbox, platforms: pcXbox),
    ]

    // =========================================================================
    // MARK: - Bulmaca Oyunlari (7 oyun)
    // Zeka ve problem cozme odakli oyunlar
    // =========================================================================

    static let puzzleGames: [Game] = [
        game("portal-2", name: "Portal 2", genre: .puzzle, platforms: pcPSXbox),
        game("tetris-effect", name: "Tetris Effect: Connected", genre: .puzzle, platforms: pcPSXboxSwitch),
        game("baba-is-you", name: "Baba Is You", genre: .puzzle, platforms: [.pc, .nintendo, .mobile]),
        game("the-witness", name: "The Witness", genre: .puzzle, platforms: pcPS),
        game("it-takes-two", name: "It Takes Two", genre: .puzzle, platforms: pcPSXboxSwitch),
        game("cocoon", name: "Cocoon", genre: .puzzle, platforms: pcPSXboxSwitch),
        game("the-talos-principle-2", name: "The Talos Principle 2", genre: .puzzle, platforms: pcPSXbox),
    ]

    // =========================================================================
    // MARK: - Roguelike Oyunlari (9 oyun)
    // Prosedürel olusturulan seviyeler ve kalici olum mekanikleri
    // =========================================================================

    static let roguelikeGames: [Game] = [
        game("hades-ii", name: "Hades II", genre: .roguelike, platforms: pc),
        game("dead-cells", name: "Dead Cells", genre: .roguelike, platforms: pcPSXboxSwitch + [.mobile]),
        game("slay-the-spire", name: "Slay the Spire", genre: .roguelike, platforms: pcPSXboxSwitch),
        game("enter-the-gungeon", name: "Enter the Gungeon", genre: .roguelike, platforms: pcPSXboxSwitch),
        game("risk-of-rain-2", name: "Risk of Rain 2", genre: .roguelike, platforms: pcPSXboxSwitch),
        game("returnal", name: "Returnal", genre: .roguelike, platforms: pcPS),
        game("the-binding-of-isaac", name: "The Binding of Isaac: Repentance", genre: .roguelike, platforms: pcPSXboxSwitch),
        game("balatro", name: "Balatro", genre: .roguelike, platforms: pcPSXboxSwitch + [.mobile]),
        game("vampire-survivors", name: "Vampire Survivors", genre: .roguelike, platforms: pcXbox + [.nintendo, .mobile]),
    ]

    // =========================================================================
    // MARK: - Soulslike Oyunlari (8 oyun)
    // Yuksek zorluk, patron saveslari ve kararli oynanis
    // =========================================================================

    static let soulslikeGames: [Game] = [
        game("elden-ring", name: "Elden Ring", genre: .soulslike, platforms: pcPSXbox),
        game("dark-souls-iii", name: "Dark Souls III", genre: .soulslike, platforms: pcPSXbox),
        game("sekiro", name: "Sekiro: Shadows Die Twice", genre: .soulslike, platforms: pcPSXbox),
        game("lies-of-p", name: "Lies of P", genre: .soulslike, platforms: pcPSXbox),
        game("bloodborne", name: "Bloodborne", genre: .soulslike, platforms: ps),
        game("nioh-2", name: "Nioh 2", genre: .soulslike, platforms: pcPS),
        game("lords-of-the-fallen", name: "Lords of the Fallen", genre: .soulslike, platforms: pcPSXbox),
        game("black-myth-wukong", name: "Black Myth: Wukong", genre: .soulslike, platforms: pcPSXbox),
    ]

    // =========================================================================
    // MARK: - Metroidvania Oyunlari (6 oyun)
    // Kesfetme, yetenek kazanma ve geri donme mekanikleri
    // =========================================================================

    static let metroidvaniaGames: [Game] = [
        game("hollow-knight", name: "Hollow Knight", genre: .metroidvania, platforms: pcPSXboxSwitch),
        game("metroid-dread", name: "Metroid Dread", genre: .metroidvania, platforms: [.nintendo]),
        game("ori-and-the-will-of-the-wisps", name: "Ori and the Will of the Wisps", genre: .metroidvania, platforms: pcXbox + [.nintendo]),
        game("dead-cells-mv", name: "Dead Cells", genre: .metroidvania, platforms: pcPSXboxSwitch + [.mobile]),
        game("blasphemous-2", name: "Blasphemous 2", genre: .metroidvania, platforms: pcPSXboxSwitch),
        game("prince-of-persia-the-lost-crown", name: "Prince of Persia: The Lost Crown", genre: .metroidvania, platforms: pcPSXboxSwitch),
    ]

    // =========================================================================
    // MARK: - Ritim Oyunlari (4 oyun)
    // Muzik ve ritim odakli oyunlar
    // =========================================================================

    static let rhythmGames: [Game] = [
        game("beat-saber", name: "Beat Saber", genre: .rhythm, platforms: pcPS),
        game("osu", name: "osu!", genre: .rhythm, platforms: pc),
        game("hi-fi-rush", name: "Hi-Fi Rush", genre: .rhythm, platforms: pcPSXbox),
        game("thumper", name: "Thumper", genre: .rhythm, platforms: pcPSXboxSwitch),
    ]

    // =========================================================================
    // MARK: - Gorsel Roman Oyunlari (4 oyun)
    // Hikaye ve karar odakli interaktif anlatim oyunlari
    // =========================================================================

    static let visualNovelGames: [Game] = [
        game("doki-doki-literature-club", name: "Doki Doki Literature Club Plus!", genre: .visualNovel, platforms: pcPSXboxSwitch),
        game("phoenix-wright-ace-attorney", name: "Phoenix Wright: Ace Attorney Trilogy", genre: .visualNovel, platforms: pcPSXboxSwitch),
        game("danganronpa", name: "Danganronpa: Trigger Happy Havoc", genre: .visualNovel, platforms: pcPSXboxSwitch + [.mobile]),
        game("steins-gate", name: "Steins;Gate", genre: .visualNovel, platforms: pcPSXboxSwitch),
    ]

    // =========================================================================
    // MARK: - Tum Oyunlar
    // Tum turlerdeki oyunlarin birlestirilmis listesi
    // =========================================================================

    /// Katalogdaki tum oyunlarin duz listesi
    static let allGames: [Game] = {
        var combined: [Game] = []
        combined.append(contentsOf: fpsGames)
        combined.append(contentsOf: mobaGames)
        combined.append(contentsOf: rpgGames)
        combined.append(contentsOf: mmorpgGames)
        combined.append(contentsOf: battleRoyaleGames)
        combined.append(contentsOf: strategyGames)
        combined.append(contentsOf: racingGames)
        combined.append(contentsOf: sportsGames)
        combined.append(contentsOf: fightingGames)
        combined.append(contentsOf: horrorGames)
        combined.append(contentsOf: simulationGames)
        combined.append(contentsOf: sandboxGames)
        combined.append(contentsOf: puzzleGames)
        combined.append(contentsOf: roguelikeGames)
        combined.append(contentsOf: soulslikeGames)
        combined.append(contentsOf: metroidvaniaGames)
        combined.append(contentsOf: rhythmGames)
        combined.append(contentsOf: visualNovelGames)
        return combined
    }()

    // =========================================================================
    // MARK: - Populer Oyunlar
    // En cok oynanan ve bilinen 30 oyun — kesfet ekraninda one cikarilir
    // =========================================================================

    /// Populerlik sirasina gore en bilinen 30 oyun
    static let popularGames: [Game] = {
        let popularIDs: [String] = [
            "valorant",
            "league-of-legends",
            "fortnite",
            "minecraft",
            "counter-strike-2",
            "elden-ring",
            "apex-legends",
            "overwatch-2",
            "call-of-duty-warzone",
            "baldurs-gate-3",
            "diablo-iv",
            "forza-horizon-5",
            "cyberpunk-2077",
            "destiny-2",
            "world-of-warcraft",
            "final-fantasy-xiv",
            "rocket-league",
            "dead-by-daylight",
            "the-witcher-3",
            "stardew-valley",
            "ea-fc-25",
            "rainbow-six-siege",
            "street-fighter-6",
            "tekken-8",
            "rust",
            "dota-2",
            "halo-infinite",
            "pubg-battlegrounds",
            "mario-kart-8-deluxe",
            "super-smash-bros-ultimate",
        ]
        return popularIDs.compactMap { id in
            allGames.first { $0.id == id }
        }
    }()

    // =========================================================================
    // MARK: - Trend Oyunlar
    // Su an gundemde olan ve yukselen trendlerdeki 15 oyun
    // =========================================================================

    /// Guncel trendlerdeki oyunlar — periyodik olarak guncellenebilir
    static let trendingGames: [Game] = {
        let trendingIDs: [String] = [
            "black-myth-wukong",
            "elden-ring",
            "baldurs-gate-3",
            "the-finals",
            "palworld",
            "lethal-company",
            "hades-ii",
            "path-of-exile-2",
            "delta-force",
            "silent-hill-2-remake",
            "balatro",
            "kingdom-come-deliverance-2",
            "frostpunk-2",
            "dragon-age-the-veilguard",
            "final-fantasy-vii-rebirth",
        ]
        return trendingIDs.compactMap { id in
            allGames.first { $0.id == id }
        }
    }()

    // =========================================================================
    // MARK: - Filtreleme ve Arama Fonksiyonlari
    // Katalog uzerinde tur, platform ve metin bazli sorgular
    // =========================================================================

    /// Belirtilen ture ait oyunlari dondurur
    /// - Parameter genre: Filtrelenmek istenen oyun turu
    /// - Returns: Ilgili turdeki tum oyunlarin listesi
    static func games(for genre: GameGenre) -> [Game] {
        switch genre {
        case .fps:
            return fpsGames
        case .moba:
            return mobaGames
        case .rpg:
            return rpgGames
        case .mmorpg:
            return mmorpgGames
        case .battleRoyale:
            return battleRoyaleGames
        case .strategy:
            return strategyGames
        case .racing:
            return racingGames
        case .sports:
            return sportsGames
        case .fighting:
            return fightingGames
        case .horror:
            return horrorGames
        case .simulation:
            return simulationGames
        case .sandbox:
            return sandboxGames
        case .puzzle:
            return puzzleGames
        case .roguelike:
            return roguelikeGames
        case .soulslike:
            return soulslikeGames
        case .metroidvania:
            return metroidvaniaGames
        case .rhythm:
            return rhythmGames
        case .visualNovel:
            return visualNovelGames
        }
    }

    /// Belirtilen platformda mevcut olan oyunlari dondurur
    /// - Parameter platform: Filtrelenmek istenen oyun platformu
    /// - Returns: Ilgili platformda oynanabilir tum oyunlar
    static func games(for platform: GamingPlatform) -> [Game] {
        return allGames.filter { $0.platforms.contains(platform) }
    }

    /// Oyun adina gore buyuk/kucuk harf duyarsiz arama yapar
    /// - Parameter query: Aranacak metin
    /// - Returns: Adi sorgu metnini iceren oyunlarin listesi
    static func search(query: String) -> [Game] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return [] }

        let lowercased = trimmed.lowercased()
        return allGames.filter { $0.name.lowercased().contains(lowercased) }
    }
}
