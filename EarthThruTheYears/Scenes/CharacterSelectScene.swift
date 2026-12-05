import SpriteKit

class CharacterSelectScene: SKScene, ResponsiveScene {

    private var selectedType: CharacterType = GameManager.shared.selectedCharacter
    private var boyPreview: SKNode?
    private var girlPreview: SKNode?
    private var selectionIndicator: SKShapeNode?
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
        addChild(NodeFactory.makeMenuBackdrop(era: .jurassic, sceneSize: size))

        // Title
        let title = NodeFactory.makeTitleLabel(text: "Karakter Seçimi", fontSize: 38, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height - 86)
        title.zPosition = 10
        addChild(title)

        let subtitle = SKLabelNode(text: "Maceranı seninle paylaşacak kahramanını seç!")
        subtitle.fontName = Constants.fontNameRegular
        subtitle.fontSize = 17
        subtitle.fontColor = SKColor(white: 1.0, alpha: 0.85)
        subtitle.position = CGPoint(x: size.width / 2, y: size.height - 128)
        subtitle.zPosition = 10
        addChild(subtitle)

        // Boy option card
        let boyContainer = SKNode()
        boyContainer.position = CGPoint(x: size.width / 2 - 170, y: size.height / 2 + 12)
        boyContainer.name = "boyOption"
        boyContainer.zPosition = 5
        addChild(boyContainer)

        let boyBg = NodeFactory.makeGlassCard(size: CGSize(width: 220, height: 270), accentColor: ColorPalette.boyColor, cornerRadius: 22)
        boyBg.name = "boyOption"
        boyContainer.addChild(boyBg)

        let boyChar = NodeFactory.makePlayer(type: .boy)
        boyChar.setScale(1.35)
        boyChar.position = CGPoint(x: 0, y: -68)
        boyContainer.addChild(boyChar)
        boyPreview = boyChar

        let boyLabel = SKLabelNode(text: "Erkek Kaşif")
        boyLabel.fontName = Constants.fontName
        boyLabel.fontSize = 20
        boyLabel.fontColor = SKColor(red: 0.55, green: 0.82, blue: 1.0, alpha: 1.0)
        boyLabel.position = CGPoint(x: 0, y: -110)
        boyContainer.addChild(boyLabel)

        // Girl option card
        let girlContainer = SKNode()
        girlContainer.position = CGPoint(x: size.width / 2 + 170, y: size.height / 2 + 12)
        girlContainer.name = "girlOption"
        girlContainer.zPosition = 5
        addChild(girlContainer)

        let girlBg = NodeFactory.makeGlassCard(size: CGSize(width: 220, height: 270), accentColor: ColorPalette.girlColor, cornerRadius: 22)
        girlBg.name = "girlOption"
        girlContainer.addChild(girlBg)

        let girlChar = NodeFactory.makePlayer(type: .girl)
        girlChar.setScale(1.35)
        girlChar.position = CGPoint(x: 0, y: -68)
        girlContainer.addChild(girlChar)
        girlPreview = girlChar

        let girlLabel = SKLabelNode(text: "Kız Kaşif")
        girlLabel.fontName = Constants.fontName
        girlLabel.fontSize = 20
        girlLabel.fontColor = SKColor(red: 1.0, green: 0.65, blue: 0.78, alpha: 1.0)
        girlLabel.position = CGPoint(x: 0, y: -110)
        girlContainer.addChild(girlLabel)

        // Glowing golden selection indicator
        let indicator = SKShapeNode(rectOf: CGSize(width: 232, height: 282), cornerRadius: 24)
        indicator.fillColor = .clear
        indicator.strokeColor = ColorPalette.goldColor
        indicator.lineWidth = 4
        indicator.glowWidth = 5
        indicator.name = "indicator"
        indicator.zPosition = 8
        addChild(indicator)
        selectionIndicator = indicator
        updateSelection()

        // Robot companion preview banner
        let robotPreview = NodeFactory.makeRobot()
        robotPreview.setScale(1.0)
        robotPreview.position = CGPoint(x: size.width / 2, y: 158)
        robotPreview.zPosition = 6
        addChild(robotPreview)

        let robotLabel = SKLabelNode(text: "Rehber Robot — Macerada sana eşlik edecek!")
        robotLabel.fontName = Constants.fontName
        robotLabel.fontSize = 14
        robotLabel.fontColor = ColorPalette.robotAccent
        robotLabel.position = CGPoint(x: size.width / 2, y: 102)
        robotLabel.zPosition = 6
        addChild(robotLabel)

        // Back button
        let backButton = NodeFactory.makeButton(text: "Geri", size: CGSize(width: 150, height: 48), style: .secondary)
        backButton.position = CGPoint(x: size.width * 0.15, y: 120)
        backButton.name = "backButton"
        backButton.zPosition = 10
        addChild(backButton)

        // Confirm button
        let confirmButton = NodeFactory.makeButton(text: "Onayla", size: CGSize(width: 170, height: 52), style: .primary)
        confirmButton.position = CGPoint(x: size.width * 0.85, y: 120)
        confirmButton.name = "confirmButton"
        confirmButton.zPosition = 10
        addChild(confirmButton)
    }

    private func updateSelection() {
        let targetX = selectedType == .boy ? size.width / 2 - 170 : size.width / 2 + 170
        let moveAction = SKAction.move(to: CGPoint(x: targetX, y: size.height / 2 + 12), duration: 0.2)
        moveAction.timingMode = .easeOut
        selectionIndicator?.run(moveAction)
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            let name = node.name ?? node.parent?.name ?? ""

            if name == "boyOption" {
                AudioManager.shared.playButtonSound(on: self)
                selectedType = .boy
                updateSelection()
                return
            }
            if name == "girlOption" {
                AudioManager.shared.playButtonSound(on: self)
                selectedType = .girl
                updateSelection()
                return
            }
            if name == "backButton" || name.hasPrefix("Geri") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = MainMenuScene(size: size)
                transitionTo(scene)
                return
            }
            if name == "confirmButton" || name.hasPrefix("Onayla") {
                AudioManager.shared.playButtonSound(on: self)
                GameManager.shared.selectedCharacter = selectedType
                GameManager.shared.saveProgress()
                let scene = MainMenuScene(size: size)
                transitionTo(scene)
                return
            }
        }
    }
}
