import SpriteKit

class GameOverScene: SKScene, ResponsiveScene {

    private var menuRoot: SKNode?

    override func didMove(to view: SKView) {
        backgroundColor = SKColor(red: 0.12, green: 0.04, blue: 0.05, alpha: 1)
        setupUI()
        menuRoot = setupResponsiveMenuRoot(designSize: CGSize(width: 600, height: 540))
    }

    func updateLayout(for view: SKView) {
        if let root = menuRoot {
            applyResponsiveMenuScale(to: root, designSize: CGSize(width: 600, height: 540), in: view)
        }
    }

    private func setupUI() {
        addChild(NodeFactory.makeMenuBackdrop(era: .cretaceous, sceneSize: size))

        // Game Over glass card
        let card = NodeFactory.makeGlassCard(size: CGSize(width: 520, height: 460),
                                             accentColor: ColorPalette.heartColor,
                                             cornerRadius: 28)
        card.position = CGPoint(x: size.width / 2, y: size.height / 2)
        card.zPosition = 4
        addChild(card)

        // Game Over title
        let title = NodeFactory.makeTitleLabel(text: "OYUN BİTTİ", fontSize: 44, color: SKColor(red: 1.0, green: 0.35, blue: 0.38, alpha: 1.0))
        title.position = CGPoint(x: size.width / 2, y: size.height / 2 + 160)
        title.zPosition = 10
        addChild(title)

        // Dramatic T-Rex icon
        let dino = NodeFactory.makeDinosaur(type: .tRex)
        dino.setScale(0.75)
        dino.position = CGPoint(x: size.width / 2, y: size.height / 2 + 10)
        dino.zPosition = 8
        addChild(dino)

        // Stats
        let goldLabel = SKLabelNode(text: "Bu Bölümde Toplanan: \(GameManager.shared.levelGold) altın")
        goldLabel.fontName = Constants.fontName
        goldLabel.fontSize = 19
        goldLabel.fontColor = ColorPalette.goldColor
        goldLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 22)
        goldLabel.zPosition = 10
        addChild(goldLabel)

        let totalLabel = SKLabelNode(text: "Toplam Altın: \(GameManager.shared.totalGold)")
        totalLabel.fontName = Constants.fontNameRegular
        totalLabel.fontSize = 16
        totalLabel.fontColor = SKColor(white: 0.85, alpha: 0.9)
        totalLabel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 54)
        totalLabel.zPosition = 10
        addChild(totalLabel)

        // Retry button
        let retryButton = NodeFactory.makeButton(text: "Tekrar Dene", size: CGSize(width: 240, height: 54), style: .primary)
        retryButton.position = CGPoint(x: size.width / 2, y: size.height / 2 - 122)
        retryButton.name = "retryButton"
        retryButton.zPosition = 10
        addChild(retryButton)

        // Menu button
        let menuButton = NodeFactory.makeButton(text: "Ana Menü", size: CGSize(width: 240, height: 50), style: .secondary)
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

            if name == "retryButton" || name.hasPrefix("Tekrar") {
                AudioManager.shared.playButtonSound(on: self)
                GameManager.shared.resetForLevel()
                GameManager.shared.resetForNewGame()
                let scene = GameScene(size: size)
                transitionTo(scene)
                return
            }
            if name == "menuButton" || name.hasPrefix("Ana Menü") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = MainMenuScene(size: size)
                transitionTo(scene)
                return
            }
        }
    }
}
