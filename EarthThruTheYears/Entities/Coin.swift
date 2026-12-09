import SpriteKit

class Coin: SKNode {

    var isCollected = false

    override init() {
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        name = "coin"
        zPosition = Constants.ZPosition.coin

        let visual = NodeFactory.makeCoin()
        addChild(visual)

        // Physics
        let body = SKPhysicsBody(circleOfRadius: Constants.coinSize * 1.2) // Bigger hitbox for easy pickup
        body.categoryBitMask = PhysicsCategory.coin
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none
        body.affectedByGravity = false
        body.isDynamic = false
        physicsBody = body
    }

    func collect() {
        guard !isCollected else { return }
        isCollected = true

        physicsBody?.categoryBitMask = PhysicsCategory.none

        let anim = SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: 0, y: 40, duration: 0.3),
                SKAction.fadeOut(withDuration: 0.3),
                SKAction.scale(to: 1.5, duration: 0.3)
            ]),
            SKAction.removeFromParent()
        ])
        run(anim)
    }
}

class AmberGem: SKNode {

    var isCollected = false

    override init() {
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        name = "amberGem"
        zPosition = Constants.ZPosition.coin + 1

        let visual = NodeFactory.makeAmberGem()
        addChild(visual)

        let body = SKPhysicsBody(circleOfRadius: 28)
        body.categoryBitMask = PhysicsCategory.amber
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none
        body.affectedByGravity = false
        body.isDynamic = false
        physicsBody = body
    }

    func collect() {
        guard !isCollected else { return }
        isCollected = true
        physicsBody?.categoryBitMask = PhysicsCategory.none

        let anim = SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: 0, y: 54, duration: 0.35),
                SKAction.fadeOut(withDuration: 0.35),
                SKAction.scale(to: 1.7, duration: 0.35)
            ]),
            SKAction.removeFromParent()
        ])
        run(anim)
    }
}

class TreasureChest: SKNode {

    private(set) var isOpened = false
    let goldReward: Int
    let amberReward: Int
    private var chestSprite: SKSpriteNode?
    private var glowNode: SKNode?

    init(goldReward: Int = 20, amberReward: Int = 1) {
        self.goldReward = goldReward
        self.amberReward = amberReward
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        name = "treasureChest"
        zPosition = Constants.ZPosition.coin

        let visual = NodeFactory.makeTreasureChest(isOpen: false)
        addChild(visual)
        chestSprite = visual.childNode(withName: "chestSprite") as? SKSpriteNode
        glowNode = visual.childNode(withName: "chestGlow")

        let body = SKPhysicsBody(rectangleOf: CGSize(width: 66, height: 58), center: CGPoint(x: 0, y: 29))
        body.categoryBitMask = PhysicsCategory.chest
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = PhysicsCategory.none
        body.affectedByGravity = false
        body.isDynamic = false
        physicsBody = body
    }

    func open() -> Bool {
        guard !isOpened else { return false }
        isOpened = true
        physicsBody?.categoryBitMask = PhysicsCategory.none

        chestSprite?.texture = NodeFactory.hdTexture(named: "chest_open")
        chestSprite?.size = CGSize(width: 76, height: 74)
        glowNode?.run(SKAction.fadeOut(withDuration: 0.4))

        let pop = SKAction.sequence([
            SKAction.scale(to: 1.24, duration: 0.12),
            SKAction.scale(to: 0.94, duration: 0.08),
            SKAction.scale(to: 1.0, duration: 0.10)
        ])
        run(pop)
        return true
    }
}
