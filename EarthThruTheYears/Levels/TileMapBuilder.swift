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
        let groundTexture = NodeFactory.pixelTexture(named: groundImageName(for: era))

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

            // Physics & base fill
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

            // Tile pixel-art ground texture along the surface of this segment
            let tileDrawWidth: CGFloat = 150
            let tileDrawHeight: CGFloat = 60
            var tileX = segment.lowerBound
            while tileX < segment.upperBound {
                let remaining = segment.upperBound - tileX
                let drawW = Swift.min(tileDrawWidth, remaining)
                let tileNode = SKSpriteNode(texture: groundTexture, size: CGSize(width: drawW, height: tileDrawHeight))
                tileNode.anchorPoint = CGPoint(x: 0, y: 1)
                tileNode.position = CGPoint(x: tileX, y: groundY)
                tileNode.zPosition = Constants.ZPosition.ground + 0.1
                nodes.append(tileNode)
                tileX += drawW
            }

            // Deep dirt extension below ground
            let dirt = SKSpriteNode(color: colors.groundBottom,
                                    size: CGSize(width: segmentWidth, height: 60))
            dirt.position = CGPoint(x: centerX, y: -30)
            dirt.zPosition = Constants.ZPosition.ground - 1
            nodes.append(dirt)
        }

        return nodes
    }

    // MARK: - Platforms

    func buildPlatforms(count: Int, levelWidth: CGFloat, era: Era) -> [SKNode] {
        var platforms: [SKNode] = []
        let platformTexture = NodeFactory.pixelTexture(named: "platform")
        let spacing = levelWidth / CGFloat(count + 1)

        for i in 0..<count {
            let width = CGFloat(random.nextInt(upperBound: 4) + 3) * tileSize
            let x = spacing * CGFloat(i + 1) + CGFloat(random.nextInt(upperBound: 80) - 40)
            let y = Constants.groundHeight + CGFloat(random.nextInt(upperBound: 50) + 95)

            let platform = SKSpriteNode(texture: platformTexture, size: CGSize(width: width, height: 24))
            platform.position = CGPoint(x: x, y: y)
            platform.zPosition = Constants.ZPosition.ground
            platform.name = "platform"

            let body = SKPhysicsBody(rectangleOf: platform.size)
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

    // MARK: - Decorations (Trees)

    func buildDecorations(levelWidth: CGFloat, era: Era) -> [SKNode] {
        var decorations: [SKNode] = []
        let treeSpacing = CGFloat(random.nextInt(upperBound: 150) + 220)
        var x: CGFloat = 180

        while x < levelWidth - 200 {
            // Only place trees on solid ground with margin from pit edges
            let isOnSolidGround = groundSegments.contains { segment in
                x >= segment.lowerBound + 55 && x <= segment.upperBound - 55
            }
            if isOnSolidGround {
                let tree = NodeFactory.makeTree(era: era)
                tree.position = CGPoint(x: x, y: Constants.groundHeight)
                tree.zPosition = Constants.ZPosition.decoration
                decorations.append(tree)
            }
            x += treeSpacing + CGFloat(random.nextInt(upperBound: 100))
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
