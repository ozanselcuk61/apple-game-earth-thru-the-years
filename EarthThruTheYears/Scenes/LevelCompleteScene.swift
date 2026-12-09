import SpriteKit

class LevelCompleteScene: SKScene, ResponsiveScene {

    private let goldCollected: Int
    private let amberCollected: Int
    private let minimumGold: Int
    private let totalCoins: Int
    private let missionOutcomes: [MissionOutcome]
    private var menuRoot: SKNode?

    init(size: CGSize,
         goldCollected: Int,
         amberCollected: Int = 0,
         minimumGold: Int,
         totalCoins: Int? = nil,
         missionOutcomes: [MissionOutcome] = []) {
        self.goldCollected = goldCollected
        self.amberCollected = amberCollected
        self.minimumGold = minimumGold
        let fallbackTotal = LevelCatalog.level(era: GameManager.shared.currentEra,
                                               subLevel: GameManager.shared.currentLevel).totalCoins
        self.totalCoins = totalCoins ?? fallbackTotal
        self.missionOutcomes = missionOutcomes
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        backgroundColor = ColorPalette.menuBackground
        setupUI()
        menuRoot = setupResponsiveMenuRoot(designSize: CGSize(width: 720, height: 670))
    }

    func updateLayout(for view: SKView) {
        if let root = menuRoot {
            applyResponsiveMenuScale(to: root, designSize: CGSize(width: 720, height: 670), in: view)
        }
    }

    private func setupUI() {
        addChild(NodeFactory.makeMenuBackdrop(era: GameManager.shared.currentEra, sceneSize: size))

        // Victory glass card
        let card = NodeFactory.makeGlassCard(size: CGSize(width: 640, height: 610),
                                             accentColor: ColorPalette.goldColor,
                                             cornerRadius: 28)
        card.position = CGPoint(x: size.width / 2, y: size.height / 2)
        card.zPosition = 4
        addChild(card)

        // Victory title
        let title = NodeFactory.makeTitleLabel(text: "BÖLÜM TAMAMLANDI!", fontSize: 36, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height / 2 + 248)
        title.zPosition = 10
        addChild(title)

        // Stars based on achievable thresholds relative to total coins in level
        let twoStarTarget = Swift.max(minimumGold + 1, Int(Double(totalCoins) * 0.55))
        let threeStarTarget = Swift.max(twoStarTarget + 1, Int(Double(totalCoins) * 0.80))
        let starCount: Int
        if goldCollected >= threeStarTarget {
            starCount = 3
        } else if goldCollected >= twoStarTarget {
            starCount = 2
        } else {
            starCount = 1
        }

        let starsContainer = SKNode()
        starsContainer.position = CGPoint(x: size.width / 2, y: size.height / 2 + 184)
        starsContainer.zPosition = 10
        addChild(starsContainer)

        for i in 0..<3 {
            let star = SKLabelNode(text: i < starCount ? "★" : "☆")
            star.fontSize = 50
            star.fontColor = i < starCount ? ColorPalette.goldColor : SKColor(white: 0.5, alpha: 0.6)
            star.verticalAlignmentMode = .center
            star.position = CGPoint(x: CGFloat(i - 1) * 64, y: 0)
            starsContainer.addChild(star)

            if i < starCount {
                star.setScale(0)
                let delay = SKAction.wait(forDuration: Double(i) * 0.22 + 0.3)
                let appear = SKAction.sequence([
                    SKAction.scale(to: 1.35, duration: 0.18),
                    SKAction.scale(to: 1.0, duration: 0.12)
                ])
                star.run(SKAction.sequence([delay, appear]))
            }
        }

        // Currency summary row (Gold + Amber + Lives)
        let statsY = size.height / 2 + 116
        let goldStat = SKLabelNode(text: "🪙 +\(goldCollected) Altın")
        goldStat.fontName = Constants.fontName
        goldStat.fontSize = 20
        goldStat.fontColor = ColorPalette.goldColor
        goldStat.position = CGPoint(x: size.width / 2 - 145, y: statsY)
        goldStat.zPosition = 10
        addChild(goldStat)

        let amberStat = SKLabelNode(text: "🔶 +\(amberCollected) Kehribar")
        amberStat.fontName = Constants.fontName
        amberStat.fontSize = 20
        amberStat.fontColor = ColorPalette.amberColor
        amberStat.position = CGPoint(x: size.width / 2 + 18, y: statsY)
        amberStat.zPosition = 10
        addChild(amberStat)

        let livesLabel = SKLabelNode(text: "♥ \(GameManager.shared.lives)")
        livesLabel.fontName = Constants.fontName
        livesLabel.fontSize = 20
        livesLabel.fontColor = SKColor(red: 1.0, green: 0.45, blue: 0.5, alpha: 1.0)
        livesLabel.position = CGPoint(x: size.width / 2 + 175, y: statsY)
        livesLabel.zPosition = 10
        addChild(livesLabel)

        // Side Missions Checklist Box
        let missionHeader = SKLabelNode(text: "BÖLÜM GÖREVLERİ")
        missionHeader.fontName = Constants.fontName
        missionHeader.fontSize = 14
        missionHeader.fontColor = SKColor(white: 0.85, alpha: 0.9)
        missionHeader.position = CGPoint(x: size.width / 2, y: size.height / 2 + 72)
        missionHeader.zPosition = 10
        addChild(missionHeader)

        let rowStartY = size.height / 2 + 34
        for (idx, outcome) in missionOutcomes.prefix(3).enumerated() {
            let rowY = rowStartY - CGFloat(idx) * 46
            let rowBg = SKShapeNode(rectOf: CGSize(width: 560, height: 38), cornerRadius: 12)
            rowBg.fillColor = outcome.completed
                ? SKColor(red: 0.08, green: 0.34, blue: 0.20, alpha: 0.78)
                : SKColor(white: 1.0, alpha: 0.07)
            rowBg.strokeColor = outcome.completed
                ? SKColor(red: 0.35, green: 0.95, blue: 0.55, alpha: 0.75)
                : SKColor(white: 1.0, alpha: 0.16)
            rowBg.lineWidth = 1.2
            rowBg.position = CGPoint(x: size.width / 2, y: rowY)
            rowBg.zPosition = 8
            addChild(rowBg)

            let iconText = outcome.completed ? "✓" : "○"
            let titleLabel = SKLabelNode(text: "\(iconText)  \(outcome.mission.title)")
            titleLabel.fontName = Constants.fontName
            titleLabel.fontSize = 15
            titleLabel.fontColor = outcome.completed ? .white : SKColor(white: 0.72, alpha: 0.9)
            titleLabel.horizontalAlignmentMode = .left
            titleLabel.verticalAlignmentMode = .center
            titleLabel.position = CGPoint(x: size.width / 2 - 260, y: rowY)
            titleLabel.zPosition = 10
            addChild(titleLabel)

            let rewardText: String
            let rewardColor: SKColor
            if outcome.completed && outcome.isFirstTime {
                rewardText = "+\(outcome.mission.rewardGold)🪙 +\(outcome.mission.rewardAmber)🔶"
                rewardColor = ColorPalette.goldColor
            } else if outcome.completed {
                rewardText = "Tamamlandı"
                rewardColor = SKColor(red: 0.45, green: 0.95, blue: 0.62, alpha: 1.0)
            } else {
                rewardText = "Ödül: \(outcome.mission.rewardGold)🪙 \(outcome.mission.rewardAmber)🔶"
                rewardColor = SKColor(white: 0.65, alpha: 0.85)
            }

            let rewardLabel = SKLabelNode(text: rewardText)
            rewardLabel.fontName = Constants.fontName
            rewardLabel.fontSize = 13
            rewardLabel.fontColor = rewardColor
            rewardLabel.horizontalAlignmentMode = .right
            rewardLabel.verticalAlignmentMode = .center
            rewardLabel.position = CGPoint(x: size.width / 2 + 260, y: rowY)
            rewardLabel.zPosition = 10
            addChild(rewardLabel)
        }

        // Totals line
        let totalLabel = SKLabelNode(text: "Kasa: \(GameManager.shared.totalGold) Altın  •  \(GameManager.shared.totalAmber) Kehribar")
        totalLabel.fontName = Constants.fontNameRegular
        totalLabel.fontSize = 15
        totalLabel.fontColor = SKColor(white: 0.90, alpha: 0.95)
        totalLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 118)
        totalLabel.zPosition = 10
        addChild(totalLabel)

        // Buttons side-by-side at bottom of card
        if GameManager.shared.hasNextLevel() {
            let nextButton = NodeFactory.makeButton(text: "Sonraki Bölüm", size: CGSize(width: 240, height: 52), style: .primary)
            nextButton.position = CGPoint(x: size.width / 2 + 135, y: size.height / 2 - 210)
            nextButton.name = "nextButton"
            nextButton.zPosition = 10
            addChild(nextButton)

            let menuButton = NodeFactory.makeButton(text: "Bölüm Seçimi", size: CGSize(width: 220, height: 50), style: .secondary)
            menuButton.position = CGPoint(x: size.width / 2 - 135, y: size.height / 2 - 210)
            menuButton.name = "menuButton"
            menuButton.zPosition = 10
            addChild(menuButton)
        } else {
            let menuButton = NodeFactory.makeButton(text: "Bölüm Seçimi", size: CGSize(width: 250, height: 52), style: .primary)
            menuButton.position = CGPoint(x: size.width / 2, y: size.height / 2 - 210)
            menuButton.name = "menuButton"
            menuButton.zPosition = 10
            addChild(menuButton)
        }
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            let name = node.name ?? node.parent?.name ?? ""

            if name == "nextButton" || name.hasPrefix("Sonraki") {
                AudioManager.shared.playButtonSound(on: self)
                GameManager.shared.advanceToNextLevel()
                GameManager.shared.resetForLevel()
                let scene = GameScene(size: size)
                transitionTo(scene)
                return
            }
            if name == "menuButton" || name.hasPrefix("Bölüm Seçimi") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = LevelSelectScene(size: size)
                transitionTo(scene)
                return
            }
        }
    }
}
