import SpriteKit
import GameplayKit

class TileMapBuilder {

    private let tileSize: CGFloat
    private let sceneSize: CGSize
    private let random: GKMersenneTwisterRandomSource
    private(set) var groundSegments: [ClosedRange<CGFloat>] = []

    init(seed: UInt64, sceneSize: CGSize) {
        self.tileSize = Constants.tileSize
        self.sceneSize = sceneSize
        self.random = GKMersenneTwisterRandomSource(seed: seed)
    }

    // MARK: - Ground

    func buildGround(levelWidth: CGFloat, era: Era) -> [SKNode] {
        var nodes: [SKNode] = []
        groundSegments = []

        let colors = ColorPalette.colors(for: era)
        let groundY = Constants.groundHeight
        let groundTexture = NodeFactory.hdTexture(named: groundImageName(for: era))

        // Build contiguous solid ground ranges with safe start and end zones (no pits at spawn, boss, or end flag)
        let safeStartEnd = sceneSize.width
        let safeEndStart = Swift.max(safeStartEnd + 200, levelWidth - 750)

        var rawSegments: [ClosedRange<CGFloat>] = []
        var currentStart: CGFloat = 0
        var x: CGFloat = safeStartEnd

        while x < safeEndStart {
            let hasGap = random.nextInt(upperBound: 10) < 2
            if hasGap {
                if x > currentStart {
                    rawSegments.append(currentStart...x)
                }
                let gapWidth = CGFloat(random.nextInt(upperBound: 2) + 1) * tileSize // 50-100 points
                let pitCenter = x + gapWidth / 2
                x += gapWidth

                let boundary = SKNode()
                boundary.position = CGPoint(x: pitCenter, y: -50)
                let boundaryBody = SKPhysicsBody(rectangleOf: CGSize(width: gapWidth, height: 50))
                boundaryBody.categoryBitMask = PhysicsCategory.boundary
                boundaryBody.contactTestBitMask = PhysicsCategory.player
                boundaryBody.collisionBitMask = PhysicsCategory.none
                boundaryBody.isDynamic = false
                boundary.physicsBody = boundaryBody
                boundary.name = "deathPit"
                nodes.append(boundary)

                currentStart = x
            } else {
                let step = CGFloat(random.nextInt(upperBound: 6) + 4) * tileSize
                x = Swift.min(x + step, safeEndStart)
            }
        }

        // Extend final segment through the end of the level so boss & end flag sit on solid ground
        rawSegments.append(currentStart...levelWidth)
        groundSegments = rawSegments

        for segment in groundSegments {
            let segmentWidth = segment.upperBound - segment.lowerBound
            guard segmentWidth > 0 else { continue }
            let centerX = segment.lowerBound + segmentWidth / 2

            // Physics & deep earth fill
            let ground = SKSpriteNode(color: colors.groundBottom, size: CGSize(width: segmentWidth, height: groundY))
            ground.position = CGPoint(x: centerX, y: groundY / 2)
            ground.zPosition = Constants.ZPosition.ground
            ground.name = "ground"

            let body = SKPhysicsBody(rectangleOf: ground.size)
            body.categoryBitMask = PhysicsCategory.ground
            body.collisionBitMask = PhysicsCategory.player | PhysicsCategory.enemy
            body.contactTestBitMask = PhysicsCategory.player
            body.isDynamic = false
            body.friction = 0.3
            ground.physicsBody = body
            nodes.append(ground)

            // Tile HD illustrated ground cross-section along segment (grass tufts poke 26pt above walkable surface)
            let tileDrawWidth: CGFloat = 320
            let tileDrawHeight: CGFloat = 148
            var tileX = segment.lowerBound
            while tileX < segment.upperBound {
                let remaining = segment.upperBound - tileX
                let drawW = Swift.min(tileDrawWidth, remaining)
                let cropRatio = drawW / tileDrawWidth
                let tileTex = cropRatio < 0.999
                    ? SKTexture(rect: CGRect(x: 0, y: 0, width: cropRatio, height: 1.0), in: groundTexture)
                    : groundTexture
                let tileNode = SKSpriteNode(texture: tileTex, size: CGSize(width: drawW + 1, height: tileDrawHeight))
                tileNode.anchorPoint = CGPoint(x: 0, y: 1)
                tileNode.position = CGPoint(x: tileX, y: groundY + 26)
                tileNode.zPosition = Constants.ZPosition.ground + 0.2
                nodes.append(tileNode)
                tileX += drawW
            }

            // Deep dirt extension below screen bottom
            let dirt = SKSpriteNode(color: colors.groundBottom,
                                    size: CGSize(width: segmentWidth, height: 80))
            dirt.position = CGPoint(x: centerX, y: -40)
            dirt.zPosition = Constants.ZPosition.ground - 1
            nodes.append(dirt)
        }

        return nodes
    }

    // MARK: - Platforms

    func buildPlatforms(count: Int, levelWidth: CGFloat, era: Era) -> [SKNode] {
        var platforms: [SKNode] = []
        let platformTexture = NodeFactory.hdTexture(named: "platform")
        let spacing = levelWidth / CGFloat(count + 1)

        for i in 0..<count {
            let width = CGFloat(random.nextInt(upperBound: 4) + 3) * tileSize
            let x = spacing * CGFloat(i + 1) + CGFloat(random.nextInt(upperBound: 80) - 40)
            let y = Constants.groundHeight + CGFloat(random.nextInt(upperBound: 40) + 85)

            let platform = SKSpriteNode(texture: platformTexture, size: CGSize(width: width, height: 48))
            platform.position = CGPoint(x: x, y: y)
            platform.zPosition = Constants.ZPosition.ground + 0.3
            platform.name = "platform"

            // Walkable one-way physics slab aligned to the grassy top surface of the stone platform
            let body = SKPhysicsBody(rectangleOf: CGSize(width: width * 0.94, height: 18),
                                     center: CGPoint(x: 0, y: 8))
            body.categoryBitMask = PhysicsCategory.platform
            body.collisionBitMask = PhysicsCategory.player | PhysicsCategory.enemy
            body.contactTestBitMask = PhysicsCategory.player
            body.isDynamic = false
            body.friction = 0.3
            platform.physicsBody = body

            platforms.append(platform)
        }

        return platforms
    }

    // MARK: - Decorations (Trees & Mossy Rocks)

    func buildDecorations(levelWidth: CGFloat, era: Era) -> [SKNode] {
        var decorations: [SKNode] = []
        let spacing = CGFloat(random.nextInt(upperBound: 140) + 210)
        var x: CGFloat = 180
        var index = 0

        while x < levelWidth - 220 {
            let isOnSolidGround = groundSegments.contains { segment in
                x >= segment.lowerBound + 65 && x <= segment.upperBound - 65
            }
            if isOnSolidGround {
                if index % 3 == 2 {
                    let rock = NodeFactory.makeRockBush()
                    rock.position = CGPoint(x: x, y: Constants.groundHeight)
                    rock.zPosition = Constants.ZPosition.decoration - 1
                    decorations.append(rock)
                } else {
                    let tree = NodeFactory.makeTree(era: era)
                    let scaleVar = CGFloat(random.nextInt(upperBound: 25) + 88) / 100.0
                    tree.setScale(scaleVar)
                    tree.position = CGPoint(x: x, y: Constants.groundHeight)
                    tree.zPosition = Constants.ZPosition.decoration - 2
                    decorations.append(tree)
                }
                index += 1
            }
            x += spacing + CGFloat(random.nextInt(upperBound: 90))
        }

        return decorations
    }

    private func groundImageName(for era: Era) -> String {
        switch era {
        case .triassic: return "ground_triassic"
        case .jurassic: return "ground_jurassic"
        case .cretaceous: return "ground_cretaceous"
        }
    }
}
