import SpriteKit

class LevelBuilder {

    private let levelData: LevelData
    private let scene: SKScene
    private let tileMapBuilder: TileMapBuilder

    init(levelData: LevelData, scene: SKScene) {
        self.levelData = levelData
        self.scene = scene

        // Create deterministic seed from era + sublevel
        let seed = UInt64(levelData.era.rawValue * 100 + levelData.subLevel)
        self.tileMapBuilder = TileMapBuilder(seed: seed, sceneSize: scene.size)
    }

    func build() -> LevelComponents {
        let levelWidth = levelData.totalWidth

        // Ground
        let groundNodes = tileMapBuilder.buildGround(levelWidth: levelWidth, era: levelData.era)
        groundNodes.forEach { scene.addChild($0) }
        let groundSegments = tileMapBuilder.groundSegments

        // Platforms
        let platformNodes = tileMapBuilder.buildPlatforms(count: levelData.platformCount,
                                                           levelWidth: levelWidth,
                                                           era: levelData.era)
        platformNodes.forEach { scene.addChild($0) }

        // Decorations
        let decorations = tileMapBuilder.buildDecorations(levelWidth: levelWidth, era: levelData.era)
        decorations.forEach { scene.addChild($0) }

        // Coins
        let coins = placeCoins(levelWidth: levelWidth, platforms: platformNodes)
        coins.forEach { scene.addChild($0) }

        // Dinosaurs (including Level 4 Boss)
        let dinosaurs = DinosaurFactory.createDinosaurs(
            count: levelData.enemyCount,
            era: levelData.era,
            subLevel: levelData.subLevel,
            levelWidth: levelWidth,
            groundSegments: groundSegments,
            hasBoss: levelData.hasBoss
        )
        dinosaurs.forEach { scene.addChild($0) }

        // Power-ups
        let powerUps = placePowerUps(levelWidth: levelWidth, platforms: platformNodes)
        powerUps.forEach { scene.addChild($0) }

        // Rare Amber Gems (high platforms & scenic jump arcs)
        let amberGems = placeAmberGems(levelWidth: levelWidth, platforms: platformNodes)
        amberGems.forEach { scene.addChild($0) }

        // Interactive Treasure Chests
        let chests = placeChests(levelWidth: levelWidth, platforms: platformNodes, groundSegments: groundSegments)
        chests.forEach { scene.addChild($0) }

        // End flag
        let endFlag = NodeFactory.makeEndFlag()
        endFlag.position = CGPoint(x: levelWidth - 100, y: Constants.groundHeight)
        endFlag.zPosition = Constants.ZPosition.decoration

        let flagBody = SKPhysicsBody(rectangleOf: CGSize(width: 56, height: 220),
                                      center: CGPoint(x: 0, y: 110))
        flagBody.categoryBitMask = PhysicsCategory.endFlag
        flagBody.contactTestBitMask = PhysicsCategory.player
        flagBody.collisionBitMask = PhysicsCategory.none
        flagBody.isDynamic = false
        endFlag.physicsBody = flagBody
        scene.addChild(endFlag)

        // Bottom boundary (death)
        let bottomBoundary = SKNode()
        bottomBoundary.position = CGPoint(x: levelWidth / 2, y: -100)
        let bottomBody = SKPhysicsBody(rectangleOf: CGSize(width: levelWidth + 200, height: 50))
        bottomBody.categoryBitMask = PhysicsCategory.boundary
        bottomBody.contactTestBitMask = PhysicsCategory.player
        bottomBody.collisionBitMask = PhysicsCategory.none
        bottomBody.isDynamic = false
        bottomBoundary.physicsBody = bottomBody
        bottomBoundary.name = "bottomBoundary"
        scene.addChild(bottomBoundary)

        return LevelComponents(
            coins: coins,
            amberGems: amberGems,
            chests: chests,
            dinosaurs: dinosaurs,
            powerUps: powerUps,
            platforms: platformNodes,
            levelWidth: levelWidth,
            groundSegments: groundSegments
        )
    }

    // MARK: - Coin Placement

    private func placeCoins(levelWidth: CGFloat, platforms: [SKNode]) -> [Coin] {
        var coins: [Coin] = []
        let coinSpacing = levelWidth / CGFloat(levelData.totalCoins + 1)

        for i in 0..<levelData.totalCoins {
            let coin = Coin()
            let baseX = coinSpacing * CGFloat(i + 1) + CGFloat.random(in: -30...30)
            let x = baseX.clamped(to: 100...(levelWidth - 200))

            // Place coins - 80% walkable, 20% need jump
            let coinY: CGFloat
            if let nearPlatform = platforms.first(where: { abs($0.position.x - x) < 80 }) {
                coinY = nearPlatform.position.y + 42
            } else {
                let isGroundCoin = i % 5 < 4  // 80% on ground
                if isGroundCoin {
                    coinY = Constants.groundHeight + CGFloat.random(in: 30...55)
                } else {
                    coinY = Constants.groundHeight + CGFloat.random(in: 85...135)
                }
            }

            coin.position = CGPoint(x: x, y: coinY)
            coins.append(coin)
        }

        return coins
    }

    // MARK: - Power-Up Placement

    private func placePowerUps(levelWidth: CGFloat, platforms: [SKNode]) -> [PowerUp] {
        var powerUps: [PowerUp] = []
        let spacing = levelWidth / CGFloat(levelData.powerUpCount + 1)

        for i in 0..<levelData.powerUpCount {
            let type: PowerUpType
            if i == 0 && levelData.subLevel >= 3 {
                type = .extraLife
            } else {
                type = [PowerUpType.shield, .speedBoost].randomElement() ?? .shield
            }

            let powerUp = PowerUp(type: type)
            let x = spacing * CGFloat(i + 1) + CGFloat.random(in: -50...50)

            // Place on platforms if possible
            let y: CGFloat
            if let platform = platforms.filter({ abs($0.position.x - x) < 80 }).first {
                y = platform.position.y + 48
            } else {
                y = Constants.groundHeight + CGFloat.random(in: 90...150)
            }

            powerUp.position = CGPoint(x: x.clamped(to: 200...(levelWidth - 200)), y: y)
            powerUps.append(powerUp)
        }

        return powerUps
    }

    // MARK: - Rare Amber Gems Placement

    private func placeAmberGems(levelWidth: CGFloat, platforms: [SKNode]) -> [AmberGem] {
        var gems: [AmberGem] = []
        let count = levelData.amberCount
        guard count > 0 else { return gems }

        for i in 0..<count {
            let gem = AmberGem()
            if !platforms.isEmpty {
                let platformIndex = Swift.min(platforms.count - 1, ((i + 1) * platforms.count) / (count + 1))
                let plat = platforms[platformIndex]
                // Hovering invitingly above a platform top (easy to reach by jumping on the platform)
                gem.position = CGPoint(x: plat.position.x, y: plat.position.y + 72)
            } else {
                let x = levelWidth * CGFloat(i + 1) / CGFloat(count + 1)
                gem.position = CGPoint(x: x, y: Constants.groundHeight + 135)
            }
            gems.append(gem)
        }
        return gems
    }

    // MARK: - Treasure Chest Placement

    private func placeChests(levelWidth: CGFloat, platforms: [SKNode], groundSegments: [ClosedRange<CGFloat>]) -> [TreasureChest] {
        var chests: [TreasureChest] = []
        let count = levelData.chestCount
        let baseGold = 18 + levelData.era.rawValue * 6 + levelData.subLevel * 2
        let baseAmber = levelData.subLevel >= 3 ? 2 : 1

        for i in 0..<count {
            let chest = TreasureChest(goldReward: baseGold, amberReward: baseAmber)
            let targetX = levelWidth * CGFloat(i + 1) / CGFloat(count + 1)

            // Prefer placing on a nearby platform, else snap onto solid ground
            if let plat = platforms.min(by: { abs($0.position.x - targetX) < abs($1.position.x - targetX) }),
               abs(plat.position.x - targetX) < 420 {
                // Platform physics top is at y + 17
                chest.position = CGPoint(x: plat.position.x, y: plat.position.y + 17)
            } else {
                let valid = groundSegments.first(where: { $0.contains(targetX) })
                    ?? groundSegments.first(where: { $0.upperBound - $0.lowerBound >= 120 })
                let safeX: CGFloat
                if let seg = valid {
                    safeX = targetX.clamped(to: (seg.lowerBound + 60)...(seg.upperBound - 60))
                } else {
                    safeX = targetX.clamped(to: 400...(levelWidth - 400))
                }
                chest.position = CGPoint(x: safeX, y: Constants.groundHeight)
            }
            chests.append(chest)
        }
        return chests
    }
}

struct LevelComponents {
    let coins: [Coin]
    let amberGems: [AmberGem]
    let chests: [TreasureChest]
    let dinosaurs: [Dinosaur]
    let powerUps: [PowerUp]
    let platforms: [SKNode]
    let levelWidth: CGFloat
    let groundSegments: [ClosedRange<CGFloat>]
}
