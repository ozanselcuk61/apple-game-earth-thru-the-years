import SpriteKit

class OptionsScene: SKScene, ResponsiveScene {

    private var soundToggle: SKNode?
    private var musicToggle: SKNode?
    private var menuRoot: SKNode?

    override func didMove(to view: SKView) {
        backgroundColor = ColorPalette.menuBackground
        setupUI()
    }

    func updateLayout(for view: SKView) {
        if let root = menuRoot {
            applyResponsiveMenuScale(to: root, in: view)
        }
    }

    private func setupUI() {
        addChild(NodeFactory.makeMenuBackdrop(era: .jurassic, sceneSize: size))

        // Title
        let title = NodeFactory.makeTitleLabel(text: "Ayarlar", fontSize: 38, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height - 96)
        title.zPosition = 10
        addChild(title)

        // Settings glass panel
        let panel = NodeFactory.makeGlassCard(size: CGSize(width: 480, height: 340), accentColor: ColorPalette.goldColor.withAlphaComponent(0.6), cornerRadius: 24)
        panel.position = CGPoint(x: size.width / 2, y: size.height / 2 - 10)
        panel.zPosition = 4
        addChild(panel)

        // Sound toggle
        let soundRow = createToggleRow(
            label: "Ses Efektleri",
            isOn: SaveManager.shared.soundEnabled,
            yPos: size.height / 2 + 80,
            name: "sound"
        )
        soundRow.zPosition = 6
        addChild(soundRow)
        soundToggle = soundRow

        // Music toggle
        let musicRow = createToggleRow(
            label: "Müzik",
            isOn: SaveManager.shared.musicEnabled,
            yPos: size.height / 2 + 6,
            name: "music"
        )
        musicRow.zPosition = 6
        addChild(musicRow)
        musicToggle = musicRow

        // Reset progress button
        let resetButton = NodeFactory.makeButton(text: "İlerlemeyi Sıfırla", size: CGSize(width: 260, height: 50), style: .danger)
        resetButton.position = CGPoint(x: size.width / 2, y: size.height / 2 - 96)
        resetButton.name = "resetButton"
        resetButton.zPosition = 6
        addChild(resetButton)

        // Version info
        let version = SKLabelNode(text: "Earth Throughout the Years v2.0 HD")
        version.fontName = Constants.fontNameRegular
        version.fontSize = 13
        version.fontColor = SKColor(white: 0.85, alpha: 0.7)
        version.position = CGPoint(x: size.width / 2, y: 112)
        version.zPosition = 6
        addChild(version)

        // Back button
        let backButton = NodeFactory.makeButton(text: "Geri", size: CGSize(width: 150, height: 48), style: .secondary)
        backButton.position = CGPoint(x: 140, y: 100)
        backButton.name = "backButton"
        backButton.zPosition = 10
        addChild(backButton)

        menuRoot = setupResponsiveMenuRoot()
    }

    private func createToggleRow(label: String, isOn: Bool, yPos: CGFloat, name: String) -> SKNode {
        let row = SKNode()
        row.position = CGPoint(x: size.width / 2, y: yPos)
        row.name = name

        let labelNode = SKLabelNode(text: label)
        labelNode.fontName = Constants.fontName
        labelNode.fontSize = 22
        labelNode.fontColor = .white
        labelNode.horizontalAlignmentMode = .left
        labelNode.verticalAlignmentMode = .center
        labelNode.position = CGPoint(x: -185, y: 0)
        row.addChild(labelNode)

        let toggleBg = SKShapeNode(rectOf: CGSize(width: 76, height: 36), cornerRadius: 18)
        toggleBg.fillColor = isOn ? SKColor(red: 0.16, green: 0.72, blue: 0.38, alpha: 1.0) : SKColor(white: 0.28, alpha: 0.9)
        toggleBg.strokeColor = isOn ? SKColor(red: 0.5, green: 0.95, blue: 0.65, alpha: 0.9) : SKColor(white: 0.55, alpha: 0.7)
        toggleBg.lineWidth = 2
        toggleBg.position = CGPoint(x: 140, y: 0)
        toggleBg.name = "\(name)Toggle"
        row.addChild(toggleBg)

        let toggleCircle = SKShapeNode(circleOfRadius: 14)
        toggleCircle.fillColor = .white
        toggleCircle.strokeColor = .clear
        toggleCircle.position = CGPoint(x: isOn ? 160 : 120, y: 0)
        toggleCircle.name = "\(name)Circle"
        row.addChild(toggleCircle)

        let stateLabel = SKLabelNode(text: isOn ? "AÇIK" : "KAPALI")
        stateLabel.fontName = Constants.fontName
        stateLabel.fontSize = 11
        stateLabel.fontColor = isOn ? SKColor(red: 0.45, green: 0.95, blue: 0.6, alpha: 1.0) : SKColor(white: 0.7, alpha: 1)
        stateLabel.position = CGPoint(x: 140, y: -28)
        stateLabel.name = "\(name)State"
        row.addChild(stateLabel)

        return row
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            let name = node.name ?? node.parent?.name ?? ""

            if name.contains("sound") || name == "sound" {
                SaveManager.shared.soundEnabled.toggle()
                AudioManager.shared.playButtonSound(on: self)
                refreshUI()
                return
            }
            if name.contains("music") || name == "music" {
                SaveManager.shared.musicEnabled.toggle()
                AudioManager.shared.playButtonSound(on: self)
                refreshUI()
                return
            }
            if name == "resetButton" || name.hasPrefix("İlerlemeyi") {
                AudioManager.shared.playButtonSound(on: self)
                resetProgress()
                return
            }
            if name == "backButton" || name.hasPrefix("Geri") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = MainMenuScene(size: size)
                transitionTo(scene)
                return
            }
        }
    }

    private func refreshUI() {
        removeAllChildren()
        setupUI()
    }

    private func resetProgress() {
        GameManager.shared.resetAllProgress()

        let label = SKLabelNode(text: "İlerleme sıfırlandı!")
        label.fontName = Constants.fontName
        label.fontSize = 20
        label.fontColor = SKColor(red: 1.0, green: 0.45, blue: 0.45, alpha: 1.0)
        label.position = CGPoint(x: size.width / 2, y: size.height / 2 - 150)
        label.zPosition = Constants.ZPosition.overlay
        addChild(label)

        label.run(SKAction.sequence([
            SKAction.wait(forDuration: 2),
            SKAction.fadeOut(withDuration: 0.5),
            SKAction.removeFromParent()
        ]))
    }
}
