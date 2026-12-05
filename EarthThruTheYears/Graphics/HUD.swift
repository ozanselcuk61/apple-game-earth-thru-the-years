import SpriteKit

class HUD: SKNode {

    private let leftCluster = SKNode()
    private let centerCluster = SKNode()
    private let rightCluster = SKNode()

    private let livesLabel = SKLabelNode()
    private let goldLabel = SKLabelNode()
    private let levelLabel = SKLabelNode()
    private let buffsLabel = SKLabelNode()
    private var heartNodes: [SKNode] = []
    private let progressBar: SKShapeNode
    private let progressFill: SKCropNode
    private let progressFillBar: SKSpriteNode

    private let barWidth: CGFloat = 200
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

        let glassFill = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.74)
        let glassStroke = SKColor(white: 1.0, alpha: 0.24)

        // --- LEFT CLUSTER (Pause button + Gold pill + Buff icons) ---
        addChild(leftCluster)

        let pauseButton = SKShapeNode(rectOf: CGSize(width: 44, height: 40), cornerRadius: 14)
        pauseButton.fillColor = glassFill
        pauseButton.strokeColor = SKColor(white: 1.0, alpha: 0.30)
        pauseButton.lineWidth = 1.5
        pauseButton.position = CGPoint(x: 22, y: 0)
        pauseButton.name = "pauseButton"
        leftCluster.addChild(pauseButton)

        // Crisp vector pause bars (no emoji)
        let bar1 = SKShapeNode(rectOf: CGSize(width: 5, height: 16), cornerRadius: 2)
        bar1.fillColor = .white
        bar1.strokeColor = .clear
        bar1.position = CGPoint(x: -5, y: 0)
        bar1.name = "pauseButton"
        pauseButton.addChild(bar1)

        let bar2 = SKShapeNode(rectOf: CGSize(width: 5, height: 16), cornerRadius: 2)
        bar2.fillColor = .white
        bar2.strokeColor = .clear
        bar2.position = CGPoint(x: 5, y: 0)
        bar2.name = "pauseButton"
        pauseButton.addChild(bar2)

        let goldPill = SKShapeNode(rectOf: CGSize(width: 112, height: 40), cornerRadius: 20)
        goldPill.fillColor = glassFill
        goldPill.strokeColor = ColorPalette.goldColor.withAlphaComponent(0.65)
        goldPill.lineWidth = 1.5
        goldPill.position = CGPoint(x: 110, y: 0)
        leftCluster.addChild(goldPill)

        let coinIcon = SKSpriteNode(texture: NodeFactory.hdTexture(named: "coin"))
        coinIcon.size = CGSize(width: 26, height: 26)
        coinIcon.position = CGPoint(x: 74, y: 0)
        leftCluster.addChild(coinIcon)

        goldLabel.fontName = Constants.fontName
        goldLabel.fontSize = 19
        goldLabel.fontColor = ColorPalette.goldColor
        goldLabel.horizontalAlignmentMode = .left
        goldLabel.verticalAlignmentMode = .center
        goldLabel.position = CGPoint(x: 94, y: 0)
        leftCluster.addChild(goldLabel)

        buffsLabel.fontName = Constants.fontNameRegular
        buffsLabel.fontSize = 14
        buffsLabel.fontColor = ColorPalette.goldColor
        buffsLabel.horizontalAlignmentMode = .left
        buffsLabel.verticalAlignmentMode = .center
        buffsLabel.position = CGPoint(x: 6, y: -32)
        leftCluster.addChild(buffsLabel)

        // --- CENTER CLUSTER (Level title + Progress bar + Goal gold) ---
        addChild(centerCluster)

        let centerPill = SKShapeNode(rectOf: CGSize(width: 246, height: 60), cornerRadius: 18)
        centerPill.fillColor = glassFill
        centerPill.strokeColor = glassStroke
        centerPill.lineWidth = 1.5
        centerPill.position = CGPoint(x: 0, y: -8)
        centerCluster.addChild(centerPill)

        levelLabel.fontName = Constants.fontName
        levelLabel.fontSize = 16
        levelLabel.fontColor = .white
        levelLabel.horizontalAlignmentMode = .center
        levelLabel.verticalAlignmentMode = .center
        levelLabel.position = CGPoint(x: 0, y: 9)
        centerCluster.addChild(levelLabel)

        progressBar.fillColor = SKColor(white: 1.0, alpha: 0.14)
        progressBar.strokeColor = SKColor(white: 1.0, alpha: 0.25)
        progressBar.lineWidth = 1
        progressBar.position = CGPoint(x: 0, y: -9)
        centerCluster.addChild(progressBar)

        progressFillBar.anchorPoint = CGPoint(x: 0, y: 0.5)
        progressFillBar.position = CGPoint(x: -(barWidth - 2) / 2, y: 0)
        progressFill.addChild(progressFillBar)

        let maskNode = SKSpriteNode(color: .white, size: CGSize(width: barWidth - 2, height: barHeight - 2))
        progressFill.maskNode = maskNode
        progressFill.position = CGPoint(x: 0, y: -9)
        centerCluster.addChild(progressFill)

        // --- RIGHT CLUSTER (Lives pill anchored strictly to safeRight) ---
        addChild(rightCluster)

        let livesPill = SKShapeNode(rectOf: CGSize(width: 164, height: 40), cornerRadius: 20)
        livesPill.fillColor = glassFill
        livesPill.strokeColor = ColorPalette.heartColor.withAlphaComponent(0.65)
        livesPill.lineWidth = 1.5
        livesPill.position = CGPoint(x: -82, y: 0)
        rightCluster.addChild(livesPill)

        livesLabel.fontName = Constants.fontName
        livesLabel.fontSize = 19
        livesLabel.fontColor = .white
        livesLabel.horizontalAlignmentMode = .left
        livesLabel.verticalAlignmentMode = .center
        livesLabel.position = CGPoint(x: -74, y: 0)
        livesLabel.isHidden = true
        rightCluster.addChild(livesLabel)

        updateLives(Constants.startingLives)
        updateGold(0)
        updateLevel(era: .triassic, level: 1)
        updateLayout(ViewportLayout.compute(for: nil, sceneSize: Constants.sceneSize))
    }

    // MARK: - Responsive Safe-Area Layout

    func updateLayout(_ layout: ViewportLayout) {
        // Scale HUD cleanly if screen is narrow (e.g., iPhone Portrait) so pills never overlap or clip
        let hudScale = (layout.safeWidth / 760.0).clamped(to: 0.45...1.0)
        leftCluster.setScale(hudScale)
        centerCluster.setScale(hudScale)
        rightCluster.setScale(hudScale)

        let topY = layout.safeTop - 28 * hudScale
        leftCluster.position = CGPoint(x: layout.safeLeft, y: topY)
        centerCluster.position = CGPoint(x: layout.safeCenterX, y: topY)
        rightCluster.position = CGPoint(x: layout.safeRight, y: topY)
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
            let spacing: CGFloat = 29
            let startX: CGFloat = -22
            for i in 0..<safeLives {
                let heart = SKSpriteNode(texture: heartTexture)
                heart.size = CGSize(width: 24, height: 22)
                heart.position = CGPoint(x: startX - CGFloat(i) * spacing, y: 0)
                rightCluster.addChild(heart)
                heartNodes.append(heart)
            }
        } else {
            let heart = SKSpriteNode(texture: heartTexture)
            heart.size = CGSize(width: 26, height: 24)
            heart.position = CGPoint(x: -96, y: 0)
            rightCluster.addChild(heart)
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

        centerCluster.childNode(withName: "goldReq")?.removeFromParent()

        let reqLabel = SKLabelNode(text: "Hedef Altın: \(current)/\(required)")
        reqLabel.fontName = Constants.fontName
        reqLabel.fontSize = 12
        reqLabel.fontColor = current >= required
            ? SKColor(red: 0.4, green: 1.0, blue: 0.55, alpha: 1.0)
            : ColorPalette.goldColor
        reqLabel.verticalAlignmentMode = .center
        reqLabel.position = CGPoint(x: 0, y: -26)
        reqLabel.name = "goldReq"
        centerCluster.addChild(reqLabel)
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
