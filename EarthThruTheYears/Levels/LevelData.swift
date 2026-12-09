import CoreGraphics

enum MissionType {
    case defeatEnemies(target: Int)
    case noDamage
    case reachCombo(target: Int)
    case openChests(target: Int)
    case collectAllAmber(target: Int)
}

struct LevelMission {
    let index: Int          // 0, 1, 2
    let title: String
    let type: MissionType
    let rewardGold: Int
    let rewardAmber: Int

    func storageKey(levelId: String) -> String {
        return "\(levelId)_m\(index)"
    }
}

struct MissionOutcome {
    let mission: LevelMission
    let completed: Bool
    let isFirstTime: Bool
}

struct LevelData {
    let era: Era
    let subLevel: Int           // 1-4
    let totalWidth: CGFloat     // in points (screen widths * sceneWidth)
    let minimumGold: Int        // required to pass
    let totalCoins: Int         // placed in level
    let platformCount: Int      // number of floating platforms
    let enemyCount: Int
    let hasBoss: Bool
    let powerUpCount: Int

    var displayName: String {
        return "\(era.name) \(subLevel)"
    }

    var levelId: String {
        return "\(era.rawValue)_\(subLevel)"
    }

    /// Rare amber gems hidden on high platforms & jump arcs
    var amberCount: Int {
        return Swift.min(4, 2 + (subLevel / 2))
    }

    /// Interactive treasure chests placed across the level
    var chestCount: Int {
        return subLevel >= 3 ? 2 : 1
    }

    /// 3 side missions tailored to this level's difficulty
    var missions: [LevelMission] {
        let killTarget = Swift.max(2, enemyCount / 3)
        let m1 = LevelMission(
            index: 0,
            title: "\(killTarget) Dinozor Yen",
            type: .defeatEnemies(target: killTarget),
            rewardGold: 25 + era.rawValue * 10,
            rewardAmber: 1
        )

        let m2: LevelMission
        if subLevel % 2 == 1 {
            let comboTarget = era == .triassic ? 3 : 4
            m2 = LevelMission(
                index: 1,
                title: "x\(comboTarget) Kombo Yap",
                type: .reachCombo(target: comboTarget),
                rewardGold: 30 + era.rawValue * 10,
                rewardAmber: 1
            )
        } else {
            m2 = LevelMission(
                index: 1,
                title: "Hasar Almadan Bitir",
                type: .noDamage,
                rewardGold: 40 + era.rawValue * 15,
                rewardAmber: 2
            )
        }

        let m3: LevelMission
        if subLevel % 2 == 1 {
            m3 = LevelMission(
                index: 2,
                title: chestCount == 1 ? "Hazine Sandığını Aç" : "\(chestCount) Hazine Sandığı Aç",
                type: .openChests(target: chestCount),
                rewardGold: 30 + era.rawValue * 10,
                rewardAmber: 2
            )
        } else {
            m3 = LevelMission(
                index: 2,
                title: "\(amberCount) Kehribar Topla",
                type: .collectAllAmber(target: amberCount),
                rewardGold: 35 + era.rawValue * 15,
                rewardAmber: 2
            )
        }

        return [m1, m2, m3]
    }
}
