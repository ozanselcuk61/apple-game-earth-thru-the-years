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

    private let barWidth: CGFloat = 200
    private let barHeight: CGFloat = 12

    override init() {
        progressBar = SKShapeNode(rectOf: CGSize(width: barWidth, height: barHeight), cornerRadius: 6)
        progressFill = SKCropNode()
        progressFillBar = SKSpriteNode(color: ColorPalette.buttonColor,
                                        size: CGSize(width: barWidth - 4, height: barHeight - 4))
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        zPosition = Constants.ZPosition.hud

        // Gold icon + label (top left, right of pause button)
        let coinIcon = SKSpriteNode(texture: NodeFactory.pixelTexture(named: "coin"))
        coinIcon.size = CGSize(width: 24, height: 24)
        coinIcon.position = CGPoint(x: -540, y: 290)
        addChild(coinIcon)

        goldLabel.fontName = Constants.fontName
        goldLabel.fontSize = 20
        goldLabel.fontColor = ColorPalette.textColor
        goldLabel.horizontalAlignmentMode = .left
        goldLabel.verticalAlignmentMode = .center
        goldLabel.position = CGPoint(x: -522, y: 290)
        addChild(goldLabel)

        // Active buffs indicator (below gold)
        buffsLabel.fontName = Constants.fontNameRegular
        buffsLabel.fontSize = 14
        buffsLabel.fontColor = ColorPalette.goldColor
        buffsLabel.horizontalAlignmentMode = .left
        buffsLabel.verticalAlignmentMode = .center
        buffsLabel.position = CGPoint(x: -550, y: 260)
        addChild(buffsLabel)

        // Level label (top center)
        levelLabel.fontName = Constants.fontName
        levelLabel.fontSize = 18
        levelLabel.fontColor = ColorPalette.textColor
        levelLabel.horizontalAlignmentMode = .center
        levelLabel.verticalAlignmentMode = .center
        levelLabel.position = CGPoint(x: 0, y: 292)
        addChild(levelLabel)

        // Progress bar (top center, below level label)
        progressBar.fillColor = SKColor(white: 0.2, alpha: 0.6)
        progressBar.strokeColor = SKColor(white: 0.5, alpha: 0.8)
        progressBar.lineWidth = 1
        progressBar.position = CGPoint(x: 0, y: 270)
        addChild(progressBar)

        progressFillBar.anchorPoint = CGPoint(x: 0, y: 0.5)
        progressFillBar.position = CGPoint(x: -(barWidth - 4) / 2, y: 0)
        progressFill.addChild(progressFillBar)

        let maskNode = SKSpriteNode(color: .white, size: CGSize(width: barWidth - 4, height: barHeight - 4))
        progressFill.maskNode = maskNode
        progressFill.position = CGPoint(x: 0, y: 270)
        addChild(progressFill)

        // Lives compact counter label (shown when lives > 5)
        livesLabel.fontName = Constants.fontName
        livesLabel.fontSize = 20
        livesLabel.fontColor = ColorPalette.textColor
        livesLabel.horizontalAlignmentMode = .left
        livesLabel.verticalAlignmentMode = .center
        livesLabel.position = CGPoint(x: 545, y: 290)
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

        // Remove all previous heart nodes cleanly (no leak regardless of life count)
        heartNodes.forEach { $0.removeFromParent() }
        heartNodes.removeAll()

        let heartTexture = NodeFactory.pixelTexture(named: "heart")

        if safeLives <= 5 {
            livesLabel.isHidden = true
            // Right-aligned inside safe area (x <= 590)
            let rightEdge: CGFloat = 585
            let spacing: CGFloat = 30
            for i in 0..<safeLives {
                let heart = SKSpriteNode(texture: heartTexture)
                heart.size = CGSize(width: 24, height: 22)
                heart.position = CGPoint(x: rightEdge - CGFloat(i) * spacing, y: 290)
                addChild(heart)
                heartNodes.append(heart)
            }
        } else {
            // Compact "heart xN" display so hearts never overflow off screen
            let heart = SKSpriteNode(texture: heartTexture)
            heart.size = CGSize(width: 26, height: 24)
            heart.position = CGPoint(x: 525, y: 290)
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
        levelLabel.text = "\(era.name) - Bölüm \(level)"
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

        let reqLabel = SKLabelNode(text: "Gereken Altın: \(current)/\(required)")
        reqLabel.fontName = Constants.fontNameRegular
        reqLabel.fontSize = 14
        reqLabel.fontColor = current >= required ? .green : ColorPalette.goldColor
        reqLabel.position = CGPoint(x: 0, y: 246)
        reqLabel.name = "goldReq"
        addChild(reqLabel)
    }

    func showExtraLifeAnimation() {
        let label = SKLabelNode(text: "+1 CAN!")
        label.fontName = Constants.fontName
        label.fontSize = 30
        label.fontColor = ColorPalette.heartColor
        label.position = CGPoint(x: 0, y: 0)
        addChild(label)

        let anim = SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: 0, y: 80, duration: 1.0),
                SKAction.fadeOut(withDuration: 1.0),
                SKAction.scale(to: 1.5, duration: 1.0)
            ]),
            SKAction.removeFromParent()
        ])
        label.run(anim)
    }
}
