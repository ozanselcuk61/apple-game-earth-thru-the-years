import SpriteKit

enum DinosaurType: String {
    // Triassic
    case coelophysis
    case plateosaurus
    // Jurassic
    case smallRaptor
    case largeSauropod
    case stegosaurus
    // Cretaceous
    case tRex
    case triceratops
    case pterodactyl

    var speed: CGFloat {
        switch self {
        case .coelophysis: return 80
        case .plateosaurus: return 50
        case .smallRaptor: return 120
        case .largeSauropod: return 30
        case .stegosaurus: return 40
        case .tRex: return 70
        case .triceratops: return 60
        case .pterodactyl: return 100
        }
    }

    /// Forgiving physics hitbox matched to the 2x-scaled pixel art sprites
    var bodySize: CGSize {
        switch self {
        case .coelophysis: return CGSize(width: 72, height: 52)
        case .plateosaurus: return CGSize(width: 96, height: 108)
        case .smallRaptor: return CGSize(width: 84, height: 64)
        case .largeSauropod: return CGSize(width: 130, height: 150)
        case .stegosaurus: return CGSize(width: 100, height: 74)
        case .tRex: return CGSize(width: 116, height: 112)
        case .triceratops: return CGSize(width: 110, height: 96)
        case .pterodactyl: return CGSize(width: 72, height: 46)
        }
    }

    var isFlying: Bool {
        return self == .pterodactyl
    }

    var points: Int {
        switch self {
        case .coelophysis: return 5
        case .plateosaurus: return 10
        case .smallRaptor: return 8
        case .largeSauropod: return 15
        case .stegosaurus: return 12
        case .tRex: return 25
        case .triceratops: return 15
        case .pterodactyl: return 10
        }
    }
}

class Dinosaur: SKNode {

    let type: DinosaurType
    let isBoss: Bool
    private let maxHP: Int
    private(set) var currentHP: Int
    private var patrolMinX: CGFloat = 0
    private var patrolMaxX: CGFloat = 0
    private var baseFlyY: CGFloat = 0
    private var flyPhase: TimeInterval = 0
    private var movingRight = true
    private(set) var isAlive = true
    private var bossHealthBarFill: SKSpriteNode?

    var effectiveBodySize: CGSize {
        let mult: CGFloat = isBoss ? 1.3 : 1.0
        return CGSize(width: type.bodySize.width * mult, height: type.bodySize.height * mult)
    }

    var rewardPoints: Int {
        return isBoss ? 50 : type.points
    }

    init(type: DinosaurType, patrolRange: CGFloat = 200, isBoss: Bool = false) {
        self.type = type
        self.isBoss = isBoss
        self.maxHP = isBoss ? 3 : 1
        self.currentHP = maxHP
        super.init()
        setup(patrolRange: patrolRange)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup(patrolRange: CGFloat) {
        name = isBoss ? "bossDinosaur" : "dinosaur"
        zPosition = Constants.ZPosition.enemy

        let visual = NodeFactory.makeDinosaur(type: type)
        visual.name = "visual"
        if isBoss {
            visual.setScale(1.3)
        }
        addChild(visual)

        if isBoss {
            setupBossHealthBar()
        }

        // Physics
        let hitSize = effectiveBodySize
        let bodyCenter = CGPoint(x: 0, y: hitSize.height / 2)
        let body = SKPhysicsBody(rectangleOf: hitSize, center: bodyCenter)
        body.categoryBitMask = PhysicsCategory.enemy
        body.contactTestBitMask = PhysicsCategory.player
        body.collisionBitMask = type.isFlying ? PhysicsCategory.none : (PhysicsCategory.ground | PhysicsCategory.platform)
        body.allowsRotation = false
        body.affectedByGravity = !type.isFlying
        body.friction = 0.2
        body.mass = isBoss ? 4.0 : 2.0
        physicsBody = body

        self.patrolMinX = -patrolRange / 2
        self.patrolMaxX = patrolRange / 2
    }

    private func setupBossHealthBar() {
        let barWidth: CGFloat = 90
        let barHeight: CGFloat = 10
        let barY = effectiveBodySize.height + 28

        let container = SKNode()
        container.position = CGPoint(x: 0, y: barY)
        container.name = "bossHealthBar"

        let title = SKLabelNode(text: "BOSS")
        title.fontName = Constants.fontName
        title.fontSize = 14
        title.fontColor = ColorPalette.goldColor
        title.position = CGPoint(x: 0, y: 12)
        container.addChild(title)

        let bg = SKSpriteNode(color: SKColor(white: 0.15, alpha: 0.85), size: CGSize(width: barWidth + 4, height: barHeight + 4))
        container.addChild(bg)

        let fill = SKSpriteNode(color: ColorPalette.heartColor, size: CGSize(width: barWidth, height: barHeight))
        fill.anchorPoint = CGPoint(x: 0, y: 0.5)
        fill.position = CGPoint(x: -barWidth / 2, y: 0)
        container.addChild(fill)
        bossHealthBarFill = fill

        addChild(container)
    }

    func setPatrolBounds(minX: CGFloat, maxX: CGFloat) {
        self.patrolMinX = minX
        self.patrolMaxX = Swift.max(minX + 20, maxX)
    }

    func setFlyBaseY(_ y: CGFloat) {
        self.baseFlyY = y
    }

    func update(deltaTime: TimeInterval) {
        guard isAlive else { return }
        patrol(deltaTime: deltaTime)
    }

    private func patrol(deltaTime: TimeInterval) {
        guard let body = physicsBody else { return }

        if position.x <= patrolMinX {
            movingRight = true
        } else if position.x >= patrolMaxX {
            movingRight = false
        }

        let direction: CGFloat = movingRight ? 1 : -1
        let speedMultiplier: CGFloat = isBoss ? 1.15 : 1.0
        body.velocity.dx = direction * type.speed * speedMultiplier

        if type.isFlying && baseFlyY > 0 {
            flyPhase += deltaTime * 3.0
            let targetY = baseFlyY + CGFloat(sin(flyPhase)) * 28.0
            body.velocity.dy = (targetY - position.y) * 5.0
        }

        // Flip visual while preserving boss scale
        let baseScale: CGFloat = isBoss ? 1.3 : 1.0
        childNode(withName: "visual")?.xScale = movingRight ? baseScale : -baseScale
    }

    /// Deals 1 hit of damage (stomp or robot laser). Returns true if the dinosaur is defeated.
    @discardableResult
    func takeHit() -> Bool {
        guard isAlive else { return false }
        currentHP -= 1

        if let fill = bossHealthBarFill {
            let ratio = CGFloat(Swift.max(0, currentHP)) / CGFloat(maxHP)
            fill.xScale = ratio
        }

        if currentHP <= 0 {
            defeat()
            return true
        }

        // Boss hit flash feedback
        if let visual = childNode(withName: "visual") {
            let flash = SKAction.sequence([
                SKAction.fadeAlpha(to: 0.35, duration: 0.08),
                SKAction.fadeAlpha(to: 1.0, duration: 0.08)
            ])
            visual.run(SKAction.repeat(flash, count: 3))
        }
        return false
    }

    func defeat() {
        guard isAlive else { return }
        isAlive = false
        physicsBody?.categoryBitMask = PhysicsCategory.none
        physicsBody?.contactTestBitMask = PhysicsCategory.none
        physicsBody?.collisionBitMask = PhysicsCategory.none
        physicsBody?.velocity = .zero
        physicsBody?.affectedByGravity = false

        let anim = SKAction.sequence([
            SKAction.group([
                SKAction.fadeOut(withDuration: 0.3),
                SKAction.scale(to: 0.5, duration: 0.3),
                SKAction.moveBy(x: 0, y: 20, duration: 0.3)
            ]),
            SKAction.removeFromParent()
        ])
        run(anim)
    }

    func isStompedBy(player: SKNode) -> Bool {
        // Player feet must be in upper half of dinosaur and descending (or near apex)
        let playerBottom = player.position.y
        let dinoMidY = position.y + effectiveBodySize.height * 0.5
        let playerVelocity = player.physicsBody?.velocity.dy ?? 0

        return playerBottom >= dinoMidY && playerVelocity <= 20
    }
}
