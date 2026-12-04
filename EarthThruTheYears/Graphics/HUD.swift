import SpriteKit

class HUD: SKNode {

    private let livesLabel = SKLabelNode()
    private let goldLabel = SKLabelNode()
    private let levelLabel = SKLabelNode()
    private let buffsLabel = SKLabelNode()
    private var heartNodes: [SKNode] = []
    private let progressBar: SKShapeNode
    private let progressFill: SKCropNode
    private let progressFillBar: SKSpriteNode

    private let barWidth: CGFloat = 210
    private let barHeight: CGFloat = 10

    override init() {
        progressBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 5)
        progressFill = SKCropNode()
        progressFillBar = SKSpriteNode(color: SKColor(red: 0.25, green: 0.85, blue: 0.45, alpha: 1.0),
                                        size: CGSize(width: barWidth - 2, height: barHeight - 2))
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        zPosition = Constants.ZPosition.hud

        let glassFill = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.72)
        let glassStroke = SKColor(white: 1.0, alpha: 0.22)

        // Gold pill (top left, next to pause button)
        let goldPill = SKShapeNode(rectOf: CGSize(width: 122, height: 42), cornerRadius: 21)
        goldPill.fillColor = glassFill
        goldPill.strokeColor = ColorPalette.goldColor.withAlphaComponent(0.6)
        goldPill.lineWidth = 1.5
        goldPill.position = CGPoint(x: -492, y: 292)
        addChild(goldPill)

        let coinIcon = SKSpriteNode(texture: NodeFactory.hdTexture(named: "coin"))
        coinIcon.size = CGSize(width: 28, height: 28)
        coinIcon.position = CGPoint(x: -530, y: 292)
        addChild(coinIcon)

        goldLabel.fontName = Constants.fontName
        goldLabel.fontSize = 20
        goldLabel.fontColor = ColorPalette.goldColor
        goldLabel.horizontalAlignmentMode = .left
        goldLabel.verticalAlignmentMode = .center
        goldLabel.position = CGPoint(x: -508, y: 292)
        addChild(goldLabel)

        // Active buffs indicator (below gold pill)
        buffsLabel.fontName = Constants.fontNameRegular
        buffsLabel.fontSize = 15
        buffsLabel.fontColor = ColorPalette.goldColor
        buffsLabel.horizontalAlignmentMode = .left
        buffsLabel.verticalAlignmentMode = .center
        buffsLabel.position = CGPoint(x: -550, y: 256)
        addChild(buffsLabel)

        // Center level & progress glass pill
        let centerPill = SKShapeNode(rectOf: CGSize(width: 260, height: 64), cornerRadius: 18)
        centerPill.fillColor = glassFill
        centerPill.strokeColor = glassStroke
        centerPill.lineWidth = 1.5
        centerPill.position = CGPoint(x: 0, y: 278)
        addChild(centerPill)

        levelLabel.fontName = Constants.fontName
        levelLabel.fontSize = 17
        levelLabel.fontColor = .white
        levelLabel.horizontalAlignmentMode = .center
        levelLabel.verticalAlignmentMode = .center
        levelLabel.position = CGPoint(x: 0, y: 296)
        addChild(levelLabel)

        // Progress bar inside center pill
        progressBar.fillColor = SKColor(white: 1.0, alpha: 0.14)
        progressBar.strokeColor = SKColor(white: 1.0, alpha: 0.25)
        progressBar.lineWidth = 1
        progressBar.position = CGPoint(x: 0, y: 276)
        addChild(progressBar)

        progressFillBar.anchorPoint = CGPoint(x: 0, y: 0.5)
        progressFillBar.position = CGPoint(x: -(barWidth - 2) / 2, y: 0)
        progressFill.addChild(progressFillBar)

        let maskNode = SKSpriteNode(color: .white, size: CGSize(width: barWidth - 2, height: barHeight - 2))
        progressFill.maskNode = maskNode
        progressFill.position = CGPoint(x: 0, y: 276)
        addChild(progressFill)

        // Lives glass pill (top right)
        let livesPill = SKShapeNode(rectOf: CGSize(width: 174, height: 42), cornerRadius: 21)
        livesPill.fillColor = glassFill
        livesPill.strokeColor = ColorPalette.heartColor.withAlphaComponent(0.55)
        livesPill.lineWidth = 1.5
        livesPill.position = CGPoint(x: 520, y: 292)
        addChild(livesPill)

        // Compact counter label (shown when lives > 5)
        livesLabel.fontName = Constants.fontName
        livesLabel.fontSize = 20
        livesLabel.fontColor = .white
        livesLabel.horizontalAlignmentMode = .left
        livesLabel.verticalAlignmentMode = .center
        livesLabel.position = CGPoint(x: 522, y: 292)
        livesLabel.isHidden = true
        addChild(livesLabel)

        updateLives(Constants.startingLives)
        updateGold(0)
        updateLevel(era: .triassic, level: 1)
    }

    private var currentDisplayedLives: Int = -1

    func updateLives(_ lives: Int) {
        let safeLives = Swift.max(0, lives)
        guard safeLives != currentDisplayedLives else { return }
        currentDisplayedLives = safeLives

        heartNodes.forEach { $0.removeFromParent() }
        heartNodes.removeAll()

        let heartTexture = NodeFactory.hdTexture(named: "heart")

        if safeLives <= 5 {
            livesLabel.isHidden = true
            let rightEdge: CGFloat = 584
            let spacing: CGFloat = 31
            for i in 0..<safeLives {
                let heart = SKSpriteNode(texture: heartTexture)
                heart.size = CGSize(width: 26, height: 24)
                heart.position = CGPoint(x: rightEdge - CGFloat(i) * spacing, y: 292)
                addChild(heart)
                heartNodes.append(heart)
            }
        } else {
            let heart = SKSpriteNode(texture: heartTexture)
            heart.size = CGSize(width: 28, height: 26)
            heart.position = CGPoint(x: 500, y: 292)
            addChild(heart)
            heartNodes.append(heart)

            livesLabel.text = "x\(safeLives)"
            livesLabel.isHidden = false
        }
    }

    private var currentDisplayedGold: Int = -1

    func updateGold(_ gold: Int) {
        guard gold != currentDisplayedGold else { return }
        currentDisplayedGold = gold
        goldLabel.text = "\(gold)"
    }

    func updateActiveBuffs(_ icons: [String]) {
        buffsLabel.text = icons.isEmpty ? "" : icons.joined(separator: " ")
    }

    func updateLevel(era: Era, level: Int) {
        levelLabel.text = "\(era.name) • Bölüm \(level)"
    }

    func updateProgress(_ progress: CGFloat) {
        let clampedProgress = progress.clamped(to: 0...1)
        progressFillBar.xScale = clampedProgress
    }

    private var currentGoldReqValue: Int = -1
    private var currentGoldReqTarget: Int = -1

    func showGoldRequirement(current: Int, required: Int) {
        guard current != currentGoldReqValue || required != currentGoldReqTarget else { return }
        currentGoldReqValue = current
        currentGoldReqTarget = required

        childNode(withName: "goldReq")?.removeFromParent()

        let reqLabel = SKLabelNode(text: "Hedef Altın: \(current)/\(required)")
        reqLabel.fontName = Constants.fontName
        reqLabel.fontSize = 12
        reqLabel.fontColor = current >= required
            ? SKColor(red: 0.4, green: 1.0, blue: 0.55, alpha: 1.0)
            : ColorPalette.goldColor
        reqLabel.verticalAlignmentMode = .center
        reqLabel.position = CGPoint(x: 0, y: 258)
        reqLabel.name = "goldReq"
        addChild(reqLabel)
    }

    func showExtraLifeAnimation() {
        let label = SKLabelNode(text: "+1 CAN!")
        label.fontName = Constants.fontName
        label.fontSize = 34
        label.fontColor = ColorPalette.heartColor
        label.position = CGPoint(x: 0, y: 0)
        addChild(label)

        let anim = SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: 0, y: 90, duration: 1.0),
                SKAction.fadeOut(withDuration: 1.0),
                SKAction.scale(to: 1.5, duration: 1.0)
            ]),
            SKAction.removeFromParent()
        ])
        label.run(anim)
    }
}
