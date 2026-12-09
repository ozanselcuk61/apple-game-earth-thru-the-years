import SpriteKit

class EraSelectScene: SKScene, ResponsiveScene {

    private var menuRoot: SKNode?

    override func didMove(to view: SKView) {
        backgroundColor = ColorPalette.menuBackground
        setupUI()
        menuRoot = setupResponsiveMenuRoot(designSize: CGSize(width: 1250, height: 690))
    }

    func updateLayout(for view: SKView) {
        if let root = menuRoot {
            applyResponsiveMenuScale(to: root, designSize: CGSize(width: 1250, height: 690), in: view)
        }
    }

    private func setupUI() {
        addChild(NodeFactory.makeMenuBackdrop(era: .triassic, sceneSize: size))

        // Title
        let title = NodeFactory.makeTitleLabel(text: "Çağ Seçimi", fontSize: 38, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height - 76)
        title.zPosition = 10
        addChild(title)

        let subtitle = SKLabelNode(text: "Hangi tarih öncesi döneme yolculuk yapmak istiyorsun?")
        subtitle.fontName = Constants.fontNameRegular
        subtitle.fontSize = 16
        subtitle.fontColor = SKColor(white: 1.0, alpha: 0.85)
        subtitle.position = CGPoint(x: size.width / 2, y: size.height - 114)
        subtitle.zPosition = 10
        addChild(subtitle)

        // Era cards arranged horizontally side-by-side with HD landscape previews
        let eras: [(Era, String, String)] = [
            (.triassic, "İlk dinozorların yükselişi", "bg_triassic"),
            (.jurassic, "Dev dinozorların altın çağı", "bg_jurassic"),
            (.cretaceous, "Volkanik son çağ", "bg_cretaceous")
        ]

        let cardWidth: CGFloat = 320
        let cardHeight: CGFloat = 330
        let cardSpacing: CGFloat = 355
        let startX = size.width / 2 - cardSpacing
        let centerY = size.height / 2 - 10

        for (index, (era, description, bgName)) in eras.enumerated() {
            let isUnlocked = GameManager.shared.isEraUnlocked(era)
            let colors = ColorPalette.colors(for: era)

            let card = SKNode()
            card.position = CGPoint(x: startX + CGFloat(index) * cardSpacing, y: centerY)
            card.name = "era_\(era.rawValue)"
            card.zPosition = 5

            let bg = NodeFactory.makeGlassCard(
                size: CGSize(width: cardWidth, height: cardHeight),
                accentColor: isUnlocked ? colors.accent : ColorPalette.lockedColor,
                cornerRadius: 22
            )
            bg.name = "era_\(era.rawValue)"
            card.addChild(bg)

            // HD landscape preview thumbnail inside card top
            let fullTex = NodeFactory.hdTexture(named: bgName)
            let halfTex = SKTexture(rect: CGRect(x: 0, y: 0, width: 0.5, height: 1.0), in: fullTex)
            let thumb = SKSpriteNode(texture: halfTex, size: CGSize(width: cardWidth - 28, height: 145))
            thumb.position = CGPoint(x: 0, y: 74)
            thumb.alpha = isUnlocked ? 1.0 : 0.35
            thumb.name = "era_\(era.rawValue)"
            card.addChild(thumb)

            // Era badge
            let numLabel = SKLabelNode(text: "\(index + 1). ÇAĞ")
            numLabel.fontName = Constants.fontName
            numLabel.fontSize = 12
            numLabel.fontColor = colors.accent
            numLabel.position = CGPoint(x: 0, y: -16)
            card.addChild(numLabel)

            // Era name
            let nameLabel = SKLabelNode(text: era.name)
            nameLabel.fontName = Constants.fontName
            nameLabel.fontSize = 30
            nameLabel.fontColor = isUnlocked ? .white : ColorPalette.lockedColor
            nameLabel.position = CGPoint(x: 0, y: -48)
            card.addChild(nameLabel)

            // Time period
            let timeLabel = SKLabelNode(text: era.subtitle)
            timeLabel.fontName = Constants.fontNameRegular
            timeLabel.fontSize = 12
            timeLabel.fontColor = SKColor(white: 0.82, alpha: 0.85)
            timeLabel.position = CGPoint(x: 0, y: -74)
            card.addChild(timeLabel)

            // Description
            let descLabel = SKLabelNode(text: description)
            descLabel.fontName = Constants.fontNameRegular
            descLabel.fontSize = 13
            descLabel.fontColor = SKColor(white: 0.92, alpha: 0.85)
            descLabel.position = CGPoint(x: 0, y: -98)
            card.addChild(descLabel)

            if !isUnlocked {
                let lock = SKLabelNode(text: "🔒 Kilitli")
                lock.fontName = Constants.fontName
                lock.fontSize = 16
                lock.fontColor = ColorPalette.lockedColor
                lock.position = CGPoint(x: 0, y: -136)
                card.addChild(lock)
            } else {
                let unlocked = GameManager.shared.unlockedLevels[era] ?? 0
                let eraStars = GameManager.shared.totalStars(for: era)
                let maxEraStars = era.totalLevels * 3
                let progressLabel = SKLabelNode(text: "★ \(eraStars)/\(maxEraStars) Yıldız • \(Swift.min(unlocked, era.totalLevels))/\(era.totalLevels) Bölüm")
                progressLabel.fontName = Constants.fontName
                progressLabel.fontSize = 13
                progressLabel.fontColor = ColorPalette.goldColor
                progressLabel.position = CGPoint(x: 0, y: -136)
                card.addChild(progressLabel)
            }

            addChild(card)
        }

        // Back button
        let backButton = NodeFactory.makeButton(text: "Ana Menü", size: CGSize(width: 170, height: 48), style: .secondary)
        backButton.position = CGPoint(x: 135, y: 88)
        backButton.name = "backButton"
        backButton.zPosition = 10
        addChild(backButton)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            let name = node.name ?? node.parent?.name ?? ""

            for era in Era.allCases {
                if name == "era_\(era.rawValue)" && GameManager.shared.isEraUnlocked(era) {
                    AudioManager.shared.playButtonSound(on: self)
                    GameManager.shared.currentEra = era
                    let scene = LevelSelectScene(size: size)
                    transitionTo(scene)
                    return
                }
            }

            if name == "backButton" || name.hasPrefix("Ana Menü") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = MainMenuScene(size: size)
                transitionTo(scene)
                return
            }
        }
    }
}
