import SpriteKit

class MainMenuScene: SKScene, ResponsiveScene {

    private var menuRoot: SKNode?

    override func didMove(to view: SKView) {
        backgroundColor = ColorPalette.menuBackground
        setupUI()
        menuRoot = setupResponsiveMenuRoot()
    }

    func updateLayout(for view: SKView) {
        if let root = menuRoot {
            applyResponsiveMenuScale(to: root, in: view)
        }
    }

    private func setupUI() {
        // Lush HD Jurassic illustrated backdrop
        addChild(NodeFactory.makeMenuBackdrop(era: .jurassic, sceneSize: size))

        // Showcase hero + hover-robot on left side
        let heroShowcase = NodeFactory.makePlayer(type: GameManager.shared.selectedCharacter)
        heroShowcase.setScale(1.65)
        heroShowcase.position = CGPoint(x: size.width * 0.17, y: 120)
        heroShowcase.zPosition = 2
        addChild(heroShowcase)

        let robotShowcase = NodeFactory.makeRobot()
        robotShowcase.setScale(1.1)
        robotShowcase.position = CGPoint(x: size.width * 0.25, y: 315)
        robotShowcase.zPosition = 3
        let hover = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 10, duration: 1.1),
            SKAction.moveBy(x: 0, y: -10, duration: 1.1)
        ])
        hover.timingMode = .easeInEaseOut
        robotShowcase.run(SKAction.repeatForever(hover))
        addChild(robotShowcase)

        // Showcase T-Rex on right side facing inward
        let trexShowcase = NodeFactory.makeDinosaur(type: .tRex)
        trexShowcase.xScale = -1.35
        trexShowcase.yScale = 1.35
        trexShowcase.position = CGPoint(x: size.width * 0.83, y: 115)
        trexShowcase.zPosition = 2
        addChild(trexShowcase)

        // Title banner
        let title = NodeFactory.makeTitleLabel(text: "Earth Throughout the Years", fontSize: 42, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height - 96)
        title.zPosition = 10
        addChild(title)

        let eraInfo = SKLabelNode(text: "Dinozorlar Çağında Zaman Yolculuğu")
        eraInfo.fontName = Constants.fontName
        eraInfo.fontSize = 17
        eraInfo.fontColor = SKColor(white: 1.0, alpha: 0.88)
        eraInfo.position = CGPoint(x: size.width / 2, y: size.height - 136)
        eraInfo.zPosition = 10
        addChild(eraInfo)

        // Menu panel glass backing
        let panel = NodeFactory.makeGlassCard(size: CGSize(width: 310, height: 300),
                                              accentColor: ColorPalette.goldColor.withAlphaComponent(0.5),
                                              cornerRadius: 24)
        panel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 42)
        panel.zPosition = 5
        addChild(panel)

        // Menu buttons
        let buttonSpacing: CGFloat = 64
        let startY = size.height / 2 + 54

        let playButton = NodeFactory.makeButton(text: "Maceraya Başla", size: CGSize(width: 256, height: 52), style: .primary)
        playButton.position = CGPoint(x: size.width / 2, y: startY)
        playButton.name = "playButton"
        playButton.zPosition = 10
        addChild(playButton)

        let characterButton = NodeFactory.makeButton(text: "Karakter Seçimi", size: CGSize(width: 256, height: 50), style: .secondary)
        characterButton.position = CGPoint(x: size.width / 2, y: startY - buttonSpacing)
        characterButton.name = "characterButton"
        characterButton.zPosition = 10
        addChild(characterButton)

        let marketButton = NodeFactory.makeButton(text: "Market", size: CGSize(width: 256, height: 50), style: .gold)
        marketButton.position = CGPoint(x: size.width / 2, y: startY - buttonSpacing * 2)
        marketButton.name = "marketButton"
        marketButton.zPosition = 10
        addChild(marketButton)

        let optionsButton = NodeFactory.makeButton(text: "Ayarlar", size: CGSize(width: 256, height: 50), style: .secondary)
        optionsButton.position = CGPoint(x: size.width / 2, y: startY - buttonSpacing * 3)
        optionsButton.name = "optionsButton"
        optionsButton.zPosition = 10
        addChild(optionsButton)

        // Gold + Amber currency pills (top right)
        let goldPill = SKShapeNode(rectOf: CGSize(width: 132, height: 40), cornerRadius: 20)
        goldPill.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.78)
        goldPill.strokeColor = ColorPalette.goldColor.withAlphaComponent(0.7)
        goldPill.lineWidth = 1.5
        goldPill.position = CGPoint(x: size.width - 218, y: size.height - 64)
        goldPill.zPosition = 10
        addChild(goldPill)

        let coinIcon = SKSpriteNode(texture: NodeFactory.hdTexture(named: "coin"))
        coinIcon.size = CGSize(width: 24, height: 24)
        coinIcon.position = CGPoint(x: size.width - 262, y: size.height - 64)
        coinIcon.zPosition = 11
        addChild(coinIcon)

        let goldLabel = SKLabelNode(text: "\(GameManager.shared.totalGold)")
        goldLabel.fontName = Constants.fontName
        goldLabel.fontSize = 17
        goldLabel.fontColor = ColorPalette.goldColor
        goldLabel.horizontalAlignmentMode = .left
        goldLabel.verticalAlignmentMode = .center
        goldLabel.position = CGPoint(x: size.width - 242, y: size.height - 64)
        goldLabel.zPosition = 11
        addChild(goldLabel)

        let amberPill = SKShapeNode(rectOf: CGSize(width: 96, height: 40), cornerRadius: 20)
        amberPill.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.78)
        amberPill.strokeColor = ColorPalette.amberColor.withAlphaComponent(0.75)
        amberPill.lineWidth = 1.5
        amberPill.position = CGPoint(x: size.width - 96, y: size.height - 64)
        amberPill.zPosition = 10
        addChild(amberPill)

        let amberIcon = SKSpriteNode(texture: NodeFactory.hdTexture(named: "amber_gem"))
        amberIcon.size = CGSize(width: 20, height: 26)
        amberIcon.position = CGPoint(x: size.width - 124, y: size.height - 64)
        amberIcon.zPosition = 11
        addChild(amberIcon)

        let amberLabel = SKLabelNode(text: "\(GameManager.shared.totalAmber)")
        amberLabel.fontName = Constants.fontName
        amberLabel.fontSize = 17
        amberLabel.fontColor = ColorPalette.amberColor
        amberLabel.horizontalAlignmentMode = .left
        amberLabel.verticalAlignmentMode = .center
        amberLabel.position = CGPoint(x: size.width - 108, y: size.height - 64)
        amberLabel.zPosition = 11
        addChild(amberLabel)

        // Character + Stars pill (top left)
        let charPill = SKShapeNode(rectOf: CGSize(width: 224, height: 40), cornerRadius: 20)
        charPill.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.76)
        charPill.strokeColor = SKColor(white: 1.0, alpha: 0.25)
        charPill.lineWidth = 1.5
        charPill.position = CGPoint(x: 168, y: size.height - 64)
        charPill.zPosition = 10
        addChild(charPill)

        let currentChar = GameManager.shared.selectedCharacter
        let starsEarned = GameManager.shared.totalStarsEarned
        let maxStars = GameManager.shared.maxPossibleStars
        let charLabel = SKLabelNode(text: "\(currentChar == .boy ? "Erkek" : "Kız") • ★ \(starsEarned)/\(maxStars)")
        charLabel.fontName = Constants.fontName
        charLabel.fontSize = 14
        charLabel.fontColor = .white
        charLabel.verticalAlignmentMode = .center
        charLabel.position = CGPoint(x: 168, y: size.height - 64)
        charLabel.zPosition = 11
        addChild(charLabel)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)

        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            let name = node.name ?? node.parent?.name ?? ""

            if name == "playButton" || name.hasPrefix("Maceraya Başla") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = EraSelectScene(size: size)
                transitionTo(scene)
                return
            }
            if name == "characterButton" || name.hasPrefix("Karakter Seçimi") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = CharacterSelectScene(size: size)
                transitionTo(scene)
                return
            }
            if name == "marketButton" || name.hasPrefix("Market") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = MarketScene(size: size)
                transitionTo(scene)
                return
            }
            if name == "optionsButton" || name.hasPrefix("Ayarlar") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = OptionsScene(size: size)
                transitionTo(scene)
                return
            }
        }
    }
}
