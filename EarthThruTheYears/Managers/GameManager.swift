import Foundation
import CoreGraphics

enum CharacterType: String, Codable {
    case boy
    case girl
}

enum PermanentUpgrade: String, CaseIterable {
    case maxLives = "upg_max_lives"
    case jumpBoots = "upg_jump_boots"
    case magnetCore = "upg_magnet_core"
    case robotLaser = "upg_robot_laser"
    case treasureLuck = "upg_treasure_luck"

    var maxLevel: Int { 3 }

    var name: String {
        switch self {
        case .maxLives: return "Maksimum Can"
        case .jumpBoots: return "Zıplama Botları"
        case .magnetCore: return "Mıknatıs Çekirdeği"
        case .robotLaser: return "Robot Lazeri"
        case .treasureLuck: return "Hazine Şansı"
        }
    }

    var imageName: String {
        switch self {
        case .maxLives: return "heart"
        case .jumpBoots: return "powerup_speed"
        case .magnetCore: return "coin"
        case .robotLaser: return "robot"
        case .treasureLuck: return "chest_open"
        }
    }

    func description(forNextLevel nextLevel: Int) -> String {
        switch self {
        case .maxLives:
            return "Başlangıç canı: \(Constants.startingLives + nextLevel) ♥"
        case .jumpBoots:
            if nextLevel == 1 { return "+%8 daha yüksek zıplama" }
            if nextLevel == 2 { return "+%15 daha yüksek zıplama" }
            return "+%15 zıplama + KALICI çift zıplama"
        case .magnetCore:
            let ranges = [0, 120, 190, 270]
            return "Pasif çekim menzili: \(ranges[Swift.min(nextLevel, 3)])pt"
        case .robotLaser:
            let cds = ["—", "3.0sn", "2.0sn", "1.3sn"]
            return "Otomatik robot lazeri (\(cds[Swift.min(nextLevel, 3)]))"
        case .treasureLuck:
            return "Sandık & dinozor altını +%\(nextLevel * 25)"
        }
    }

    func cost(forNextLevel nextLevel: Int) -> (gold: Int, amber: Int) {
        switch self {
        case .maxLives:
            return ([80, 160, 280][nextLevel - 1], [2, 4, 6][nextLevel - 1])
        case .jumpBoots:
            return ([90, 180, 320][nextLevel - 1], [2, 5, 8][nextLevel - 1])
        case .magnetCore:
            return ([70, 150, 260][nextLevel - 1], [2, 4, 6][nextLevel - 1])
        case .robotLaser:
            return ([100, 200, 340][nextLevel - 1], [3, 5, 8][nextLevel - 1])
        case .treasureLuck:
            return ([75, 160, 280][nextLevel - 1], [2, 4, 6][nextLevel - 1])
        }
    }
}

enum ExplorerPerk: String, CaseIterable, Codable {
    case classic = "classic"
    case goldHunter = "gold_hunter"
    case astronaut = "astronaut"
    case knight = "knight"

    var name: String {
        switch self {
        case .classic: return "Klasik Kaşif"
        case .goldHunter: return "Altın Avcısı"
        case .astronaut: return "Uzay Kaşifi"
        case .knight: return "Zırhlı Kaşif"
        }
    }

    var description: String {
        switch self {
        case .classic: return "Dengeli macera modu"
        case .goldHunter: return "Tüm altınlarda +%25 ekstra bonus"
        case .astronaut: return "%18 hafif yerçekimi, uzun süzülme"
        case .knight: return "Her bölüme 15 sn kalkanla başla"
        }
    }

    var imageName: String {
        switch self {
        case .classic: return "boy_idle"
        case .goldHunter: return "amber_gem"
        case .astronaut: return "powerup_speed"
        case .knight: return "powerup_shield"
        }
    }

    var cost: (gold: Int, amber: Int) {
        switch self {
        case .classic: return (0, 0)
        case .goldHunter: return (120, 6)
        case .astronaut: return (180, 10)
        case .knight: return (220, 12)
        }
    }
}

enum Era: Int, CaseIterable, Codable {
    case triassic = 0
    case jurassic = 1
    case cretaceous = 2

    var name: String {
        switch self {
        case .triassic: return "Trias"
        case .jurassic: return "Jura"
        case .cretaceous: return "Kretase"
        }
    }

    var subtitle: String {
        switch self {
        case .triassic: return "252 - 201 Milyon Yıl Önce"
        case .jurassic: return "201 - 145 Milyon Yıl Önce"
        case .cretaceous: return "145 - 66 Milyon Yıl Önce"
        }
    }

    var totalLevels: Int { 4 }
}

class GameManager {
    static let shared = GameManager()

    var selectedCharacter: CharacterType = .boy
    var currentEra: Era = .triassic
    var currentLevel: Int = 1 // 1-4 within current era

    var totalGold: Int = 0
    var levelGold: Int = 0
    var totalAmber: Int = 0
    var levelAmber: Int = 0
    var lives: Int = Constants.startingLives
    var extraLifeCounter: Int = 0 // tracks gold toward next extra life

    // Progress: highest unlocked sub-level per era
    var unlockedLevels: [Era: Int] = [
        .triassic: 1,
        .jurassic: 0,
        .cretaceous: 0
    ]

    // Star persistence per levelId ("0_1" -> 1..3)
    var levelStars: [String: Int] = [:]

    // Completed side missions ("0_1_m0", etc.)
    var completedMissions: Set<String> = []

    // Permanent RPG upgrades (Upgrade.rawValue -> 0..3)
    var upgradeLevels: [String: Int] = [:]

    // Unlocked explorer perks & currently equipped perk
    var unlockedPerks: Set<String> = [ExplorerPerk.classic.rawValue]
    var activePerk: ExplorerPerk = .classic

    // Market purchases and usage counts (limited uses per purchase)
    var marketPurchases: Set<String> = []
    var marketUsesRemaining: [String: Int] = [:]

    // Active power-ups available in inventory
    var hasDoubleCoins: Bool { (marketUsesRemaining["double_coins"] ?? 0) > 0 }
    var hasGoldMagnet: Bool { (marketUsesRemaining["gold_magnet"] ?? 0) > 0 }
    var hasShieldStart: Bool { (marketUsesRemaining["shield_start"] ?? 0) > 0 }
    var hasExtraJump: Bool { (marketUsesRemaining["extra_jump"] ?? 0) > 0 }
    var hasRobotAttack: Bool { (marketUsesRemaining["robot_attack"] ?? 0) > 0 }

    // Power-ups activated for the currently running level (survives consuming the last use)
    var activeDoubleCoins: Bool = false
    var activeGoldMagnet: Bool = false
    var activeExtraJump: Bool = false
    var activeRobotAttack: Bool = false

    // MARK: - Permanent Upgrade Helpers

    func upgradeLevel(_ type: PermanentUpgrade) -> Int {
        return Swift.min(type.maxLevel, Swift.max(0, upgradeLevels[type.rawValue] ?? 0))
    }

    var startingLivesCount: Int {
        return Constants.startingLives + upgradeLevel(.maxLives)
    }

    var jumpBoostMultiplier: CGFloat {
        switch upgradeLevel(.jumpBoots) {
        case 1: return 1.08
        case 2, 3: return 1.15
        default: return 1.0
        }
    }

    var hasPermanentDoubleJump: Bool {
        return upgradeLevel(.jumpBoots) >= 3
    }

    var passiveMagnetRadius: CGFloat {
        switch upgradeLevel(.magnetCore) {
        case 1: return 120
        case 2: return 190
        case 3: return 270
        default: return 0
        }
    }

    var passiveRobotAttackCooldown: TimeInterval? {
        switch upgradeLevel(.robotLaser) {
        case 1: return 3.0
        case 2: return 2.0
        case 3: return 1.3
        default: return nil
        }
    }

    var treasureBonusMultiplier: Double {
        return 1.0 + Double(upgradeLevel(.treasureLuck)) * 0.25
    }

    func purchaseUpgrade(_ type: PermanentUpgrade) -> Bool {
        let current = upgradeLevel(type)
        guard current < type.maxLevel else { return false }
        let next = current + 1
        let price = type.cost(forNextLevel: next)
        guard totalGold >= price.gold && totalAmber >= price.amber else { return false }

        totalGold -= price.gold
        totalAmber -= price.amber
        upgradeLevels[type.rawValue] = next
        if type == .maxLives {
            lives = Swift.max(lives + 1, startingLivesCount)
        }
        saveProgress()
        return true
    }

    func isPerkUnlocked(_ perk: ExplorerPerk) -> Bool {
        return perk == .classic || unlockedPerks.contains(perk.rawValue)
    }

    func purchaseOrSelectPerk(_ perk: ExplorerPerk) -> Bool {
        if isPerkUnlocked(perk) {
            activePerk = perk
            saveProgress()
            return true
        }
        let price = perk.cost
        guard totalGold >= price.gold && totalAmber >= price.amber else { return false }
        totalGold -= price.gold
        totalAmber -= price.amber
        unlockedPerks.insert(perk.rawValue)
        activePerk = perk
        saveProgress()
        return true
    }

    // MARK: - Stars & Missions

    func stars(for era: Era, level: Int) -> Int {
        return levelStars["\(era.rawValue)_\(level)"] ?? 0
    }

    func totalStars(for era: Era) -> Int {
        var total = 0
        for sub in 1...era.totalLevels {
            total += stars(for: era, level: sub)
        }
        return total
    }

    var totalStarsEarned: Int {
        return Era.allCases.reduce(0) { $0 + totalStars(for: $1) }
    }

    var maxPossibleStars: Int {
        return Era.allCases.reduce(0) { $0 + $1.totalLevels * 3 }
    }

    func recordLevelStars(_ stars: Int, era: Era, level: Int) {
        let key = "\(era.rawValue)_\(level)"
        let clamped = Swift.min(3, Swift.max(1, stars))
        if clamped > (levelStars[key] ?? 0) {
            levelStars[key] = clamped
            saveProgress()
        }
    }

    func isMissionCompleted(_ mission: LevelMission, levelId: String) -> Bool {
        return completedMissions.contains(mission.storageKey(levelId: levelId))
    }

    func markMissionCompleted(_ mission: LevelMission, levelId: String) -> Bool {
        let key = mission.storageKey(levelId: levelId)
        if completedMissions.contains(key) {
            return false
        }
        completedMissions.insert(key)
        totalGold += mission.rewardGold
        totalAmber += mission.rewardAmber
        saveProgress()
        return true
    }

    func consumeMarketItem(_ id: String) {
        if let remaining = marketUsesRemaining[id], remaining > 0 {
            let updated = remaining - 1
            if updated <= 0 {
                marketUsesRemaining.removeValue(forKey: id)
                marketPurchases.remove(id)
            } else {
                marketUsesRemaining[id] = updated
            }
            saveProgress()
        }
    }

    private init() {
        loadProgress()
    }

    // MARK: - Gold, Amber & Lives

    @discardableResult
    func collectGold(_ amount: Int = 1) -> Bool {
        var finalAmount = activeDoubleCoins ? amount * 2 : amount
        if activePerk == .goldHunter {
            finalAmount = Swift.max(finalAmount + 1, Int((Double(finalAmount) * 1.25).rounded()))
        }
        levelGold += finalAmount
        totalGold += finalAmount
        extraLifeCounter += finalAmount

        var gainedExtraLife = false
        while extraLifeCounter >= Constants.goldForExtraLife {
            extraLifeCounter -= Constants.goldForExtraLife
            lives += 1
            gainedExtraLife = true
        }
        return gainedExtraLife
    }

    func collectAmber(_ amount: Int = 1) {
        levelAmber += amount
        totalAmber += amount
    }

    func loseLife() -> Bool {
        lives = Swift.max(0, lives - 1)
        return lives > 0
    }

    func resetForLevel() {
        levelGold = 0
        levelAmber = 0
        activeDoubleCoins = false
        activeGoldMagnet = false
        activeExtraJump = false
        activeRobotAttack = false
        if lives < startingLivesCount {
            lives = startingLivesCount
        }
    }

    func resetForNewGame() {
        lives = startingLivesCount
        levelGold = 0
        levelAmber = 0
        extraLifeCounter = 0
        activeDoubleCoins = false
        activeGoldMagnet = false
        activeExtraJump = false
        activeRobotAttack = false
    }

    func resetAllProgress() {
        totalGold = 0
        levelGold = 0
        totalAmber = 0
        levelAmber = 0
        lives = Constants.startingLives
        extraLifeCounter = 0
        unlockedLevels = [.triassic: 1, .jurassic: 0, .cretaceous: 0]
        levelStars = [:]
        completedMissions = []
        upgradeLevels = [:]
        unlockedPerks = [ExplorerPerk.classic.rawValue]
        activePerk = .classic
        marketPurchases = []
        marketUsesRemaining = [:]
        activeDoubleCoins = false
        activeGoldMagnet = false
        activeExtraJump = false
        activeRobotAttack = false
        saveProgress()
    }

    // MARK: - Level Progression

    func isLevelUnlocked(era: Era, level: Int) -> Bool {
        guard let unlocked = unlockedLevels[era] else { return false }
        return level <= unlocked
    }

    func isEraUnlocked(_ era: Era) -> Bool {
        guard let unlocked = unlockedLevels[era] else { return false }
        return unlocked >= 1
    }

    func completeCurrentLevel() {
        let currentUnlocked = unlockedLevels[currentEra] ?? 0

        if currentLevel >= currentUnlocked {
            if currentLevel < currentEra.totalLevels {
                // Unlock next level in same era
                unlockedLevels[currentEra] = currentLevel + 1
            } else {
                // Completed all levels in this era, unlock next era
                unlockedLevels[currentEra] = currentEra.totalLevels
                if let nextEra = Era(rawValue: currentEra.rawValue + 1) {
                    if (unlockedLevels[nextEra] ?? 0) < 1 {
                        unlockedLevels[nextEra] = 1
                    }
                }
            }
        }

        saveProgress()
    }

    func hasNextLevel() -> Bool {
        if currentLevel < currentEra.totalLevels { return true }
        if let nextEra = Era(rawValue: currentEra.rawValue + 1) {
            return isEraUnlocked(nextEra)
        }
        return false
    }

    func advanceToNextLevel() {
        if currentLevel < currentEra.totalLevels {
            currentLevel += 1
        } else if let nextEra = Era(rawValue: currentEra.rawValue + 1) {
            currentEra = nextEra
            currentLevel = 1
        }
    }

    // MARK: - Persistence

    func saveProgress() {
        SaveManager.shared.saveGameState(self)
    }

    func loadProgress() {
        SaveManager.shared.loadGameState(self)
    }
}
