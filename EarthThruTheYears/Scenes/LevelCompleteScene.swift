import SpriteKit

class LevelCompleteScene: SKScene, ResponsiveScene {

    private let goldCollected: Int
    private let minimumGold: Int
    private let totalCoins: Int
    private var menuRoot: SKNode?

    init(size: CGSize, goldCollected: Int, minimumGold: Int, totalCoins: Int? = nil) {
        self.goldCollected = goldCollected
        self.minimumGold = minimumGold
        let fallbackTotal = LevelCatalog.level(era: GameManager.shared.currentEra,
                                               subLevel: GameManager.shared.currentLevel).totalCoins
        self.totalCoins = totalCoins ?? fallbackTotal
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        backgroundColor = ColorPalette.menuBackground
        setupUI()
        menuRoot = setupResponsiveMenuRoot(designSize: CGSize(width: 640, height: 580))
    }

    func updateLayout(for view: SKView) {
        if let root = menuRoot {
            applyResponsiveMenuScale(to: root, designSize: CGSize(width: 640, height: 580), in: view)
        }
    }

    private func setupUI() {
        addChild(NodeFactory.makeMenuBackdrop(era: GameManager.shared.currentEra, sceneSize: size))

        // Victory glass card
        let card = NodeFactory.makeGlassCard(size: CGSize(width: 560, height: 500),
                                             accentColor: ColorPalette.goldColor,
                                             cornerRadius: 28)
        card.position = CGPoint(x: size.width / 2, y: size.height / 2)
        card.zPosition = 4
        addChild(card)

        // Victory title
        let title = NodeFactory.makeTitleLabel(text: "BÖLÜM TAMAMLANDI!", fontSize: 38, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height / 2 + 185)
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
        starsContainer.position = CGPoint(x: size.width / 2, y: size.height / 2 + 110)
        starsContainer.zPosition = 10
        addChild(starsContainer)

        for i in 0..<3 {
            let star = SKLabelNode(text: i < starCount ? "★" : "☆")
            star.fontSize = 54
            star.fontColor = i < starCount ? ColorPalette.goldColor : SKColor(white: 0.5, alpha: 0.6)
            star.verticalAlignmentMode = .center
            star.position = CGPoint(x: CGFloat(i - 1) * 68, y: 0)
            starsContainer.addChild(star)

            if i < starCount {
                star.setScale(0)
                let delay = SKAction.wait(forDuration: Double(i) * 0.25 + 0.35)
                let appear = SKAction.sequence([
                    SKAction.scale(to: 1.35, duration: 0.2),
                    SKAction.scale(to: 1.0, duration: 0.12)
                ])
                star.run(SKAction.sequence([delay, appear]))
            }
        }

        // Stats
        let goldLabel = SKLabelNode(text: "🪙 Toplanan Altın: \(goldCollected)")
        goldLabel.fontName = Constants.fontName
        goldLabel.fontSize = 24
        goldLabel.fontColor = ColorPalette.goldColor
        goldLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 + 28)
        goldLabel.zPosition = 10
        addChild(goldLabel)

        let totalLabel = SKLabelNode(text: "Toplam Altın: \(GameManager.shared.totalGold)")
        totalLabel.fontName = Constants.fontNameRegular
        totalLabel.fontSize = 18
        totalLabel.fontColor = .white
        totalLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 12)
        totalLabel.zPosition = 10
        addChild(totalLabel)

        let livesLabel = SKLabelNode(text: "♥ Kalan Can: \(GameManager.shared.lives)")
        livesLabel.fontName = Constants.fontName
        livesLabel.fontSize = 18
        livesLabel.fontColor = SKColor(red: 1.0, green: 0.45, blue: 0.5, alpha: 1.0)
        livesLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 48)
        livesLabel.zPosition = 10
        addChild(livesLabel)

        // Buttons
        if GameManager.shared.hasNextLevel() {
            let nextButton = NodeFactory.makeButton(text: "Sonraki Bölüm", size: CGSize(width: 240, height: 54), style: .primary)
            nextButton.position = CGPoint(x: size.width / 2, y: size.height / 2 - 122)
            nextButton.name = "nextButton"
            nextButton.zPosition = 10
            addChild(nextButton)
        }

        let menuButton = NodeFactory.makeButton(text: "Bölüm Seçimi", size: CGSize(width: 240, height: 50), style: .secondary)
        menuButton.position = CGPoint(x: size.width / 2, y: size.height / 2 - 190)
        menuButton.name = "menuButton"
        menuButton.zPosition = 10
        addChild(menuButton)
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
