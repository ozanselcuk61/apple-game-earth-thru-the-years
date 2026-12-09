import Foundation

class SaveManager {
    static let shared = SaveManager()
    private let defaults = UserDefaults.standard

    private enum Keys {
        static let totalGold = "totalGold"
        static let totalAmber = "totalAmber"
        static let selectedCharacter = "selectedCharacter"
        static let unlockedTriassic = "unlockedTriassic"
        static let unlockedJurassic = "unlockedJurassic"
        static let unlockedCretaceous = "unlockedCretaceous"
        static let levelStars = "levelStars"
        static let completedMissions = "completedMissions"
        static let upgradeLevels = "upgradeLevels"
        static let unlockedPerks = "unlockedPerks"
        static let activePerk = "activePerk"
        static let marketPurchases = "marketPurchases"
        static let marketUsesRemaining = "marketUsesRemaining"
        static let lives = "lives"
        static let soundEnabled = "soundEnabled"
        static let musicEnabled = "musicEnabled"
        static let extraLifeCounter = "extraLifeCounter"
    }

    private init() {}

    // MARK: - Game State

    func saveGameState(_ manager: GameManager) {
        defaults.set(manager.totalGold, forKey: Keys.totalGold)
        defaults.set(manager.totalAmber, forKey: Keys.totalAmber)
        defaults.set(manager.selectedCharacter.rawValue, forKey: Keys.selectedCharacter)
        defaults.set(manager.unlockedLevels[.triassic] ?? 1, forKey: Keys.unlockedTriassic)
        defaults.set(manager.unlockedLevels[.jurassic] ?? 0, forKey: Keys.unlockedJurassic)
        defaults.set(manager.unlockedLevels[.cretaceous] ?? 0, forKey: Keys.unlockedCretaceous)
        defaults.set(manager.levelStars, forKey: Keys.levelStars)
        defaults.set(Array(manager.completedMissions), forKey: Keys.completedMissions)
        defaults.set(manager.upgradeLevels, forKey: Keys.upgradeLevels)
        defaults.set(Array(manager.unlockedPerks), forKey: Keys.unlockedPerks)
        defaults.set(manager.activePerk.rawValue, forKey: Keys.activePerk)
        defaults.set(Array(manager.marketPurchases), forKey: Keys.marketPurchases)
        defaults.set(manager.marketUsesRemaining, forKey: Keys.marketUsesRemaining)
        defaults.set(manager.lives, forKey: Keys.lives)
        defaults.set(manager.extraLifeCounter, forKey: Keys.extraLifeCounter)
    }

    func loadGameState(_ manager: GameManager) {
        manager.totalGold = defaults.integer(forKey: Keys.totalGold)
        manager.totalAmber = defaults.integer(forKey: Keys.totalAmber)
        manager.extraLifeCounter = defaults.integer(forKey: Keys.extraLifeCounter)

        if let upgrades = defaults.dictionary(forKey: Keys.upgradeLevels) as? [String: Int] {
            manager.upgradeLevels = upgrades
        }

        if let savedLives = defaults.object(forKey: Keys.lives) as? Int, savedLives > 0 {
            manager.lives = Swift.max(savedLives, manager.startingLivesCount)
        } else {
            manager.lives = manager.startingLivesCount
        }

        if let charRaw = defaults.string(forKey: Keys.selectedCharacter),
           let char = CharacterType(rawValue: charRaw) {
            manager.selectedCharacter = char
        }

        let tri = defaults.object(forKey: Keys.unlockedTriassic) as? Int ?? 1
        let jur = defaults.object(forKey: Keys.unlockedJurassic) as? Int ?? 0
        let cre = defaults.object(forKey: Keys.unlockedCretaceous) as? Int ?? 0
        manager.unlockedLevels = [
            .triassic: tri,
            .jurassic: jur,
            .cretaceous: cre
        ]

        if let stars = defaults.dictionary(forKey: Keys.levelStars) as? [String: Int] {
            manager.levelStars = stars
        }

        if let missions = defaults.array(forKey: Keys.completedMissions) as? [String] {
            manager.completedMissions = Set(missions)
        }

        if let perks = defaults.array(forKey: Keys.unlockedPerks) as? [String] {
            manager.unlockedPerks = Set(perks).union([ExplorerPerk.classic.rawValue])
        } else {
            manager.unlockedPerks = [ExplorerPerk.classic.rawValue]
        }

        if let perkRaw = defaults.string(forKey: Keys.activePerk),
           let perk = ExplorerPerk(rawValue: perkRaw),
           manager.unlockedPerks.contains(perk.rawValue) {
            manager.activePerk = perk
        } else {
            manager.activePerk = .classic
        }

        if let uses = defaults.dictionary(forKey: Keys.marketUsesRemaining) as? [String: Int] {
            manager.marketUsesRemaining = uses.filter { $0.value > 0 }
        }

        if let purchases = defaults.array(forKey: Keys.marketPurchases) as? [String] {
            manager.marketPurchases = Set(purchases.filter { (manager.marketUsesRemaining[$0] ?? 0) > 0 })
        }
    }

    // MARK: - Options

    var soundEnabled: Bool {
        get { defaults.object(forKey: Keys.soundEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.soundEnabled) }
    }

    var musicEnabled: Bool {
        get { defaults.object(forKey: Keys.musicEnabled) as? Bool ?? true }
        set { defaults.set(newValue, forKey: Keys.musicEnabled) }
    }

    func save() {
        defaults.synchronize()
    }
}
