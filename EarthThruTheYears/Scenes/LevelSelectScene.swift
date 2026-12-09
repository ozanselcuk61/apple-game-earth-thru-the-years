import SpriteKit

class LevelSelectScene: SKScene, ResponsiveScene {

    private let era: Era
    private var menuRoot: SKNode?

    override init(size: CGSize) {
        self.era = GameManager.shared.currentEra
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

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
        let colors = ColorPalette.colors(for: era)

        // Era-specific HD illustrated backdrop
        addChild(NodeFactory.makeMenuBackdrop(era: era, sceneSize: size))

        // Title
        let title = NodeFactory.makeTitleLabel(text: "\(era.name) Dönemi", fontSize: 38, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height - 78)
        title.zPosition = 10
        addChild(title)

        let subtitle = SKLabelNode(text: era.subtitle)
        subtitle.fontName = Constants.fontNameRegular
        subtitle.fontSize = 15
        subtitle.fontColor = SKColor(white: 1.0, alpha: 0.85)
        subtitle.position = CGPoint(x: size.width / 2, y: size.height - 114)
        subtitle.zPosition = 10
        addChild(subtitle)

        // Adventure map level path
        let levelPositions: [CGPoint] = [
            CGPoint(x: size.width * 0.20, y: size.height * 0.48),
            CGPoint(x: size.width * 0.40, y: size.height * 0.58),
            CGPoint(x: size.width * 0.60, y: size.height * 0.44),
            CGPoint(x: size.width * 0.80, y: size.height * 0.54)
        ]

        let unlockedLevel = GameManager.shared.unlockedLevels[era] ?? 0

        // Glowing golden map trail between levels
        let pathShape = SKShapeNode()
        let path = CGMutablePath()
        path.move(to: levelPositions[0])
        for i in 1..<levelPositions.count {
            path.addLine(to: levelPositions[i])
        }
        pathShape.path = path
        pathShape.strokeColor = ColorPalette.goldColor.withAlphaComponent(0.55)
        pathShape.lineWidth = 6
        pathShape.glowWidth = 3
        pathShape.lineCap = .round
        pathShape.zPosition = 2
        addChild(pathShape)

        for i in 0..<4 {
            let level = i + 1
            let isUnlocked = level <= unlockedLevel
            let pos = levelPositions[i]

            let levelNode = SKNode()
            levelNode.position = pos
            levelNode.name = "level_\(level)"
            levelNode.zPosition = 5

            let outerRing = SKShapeNode(circleOfRadius: 50)
            outerRing.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.78)
            outerRing.strokeColor = isUnlocked ? ColorPalette.goldColor : ColorPalette.lockedColor
            outerRing.lineWidth = 3
            outerRing.name = "level_\(level)"
            levelNode.addChild(outerRing)

            let circle = SKShapeNode(circleOfRadius: 42)
            circle.fillColor = isUnlocked ? colors.accent : ColorPalette.lockedColor
            circle.strokeColor = SKColor(white: 1.0, alpha: isUnlocked ? 0.65 : 0.2)
            circle.lineWidth = 2
            circle.name = "level_\(level)"
            levelNode.addChild(circle)

            if isUnlocked {
                let label = SKLabelNode(text: "\(level)")
                label.fontName = Constants.fontName
                label.fontSize = 32
                label.fontColor = .white
                label.verticalAlignmentMode = .center
                label.name = "level_\(level)"
                levelNode.addChild(label)

                let earnedStars = GameManager.shared.stars(for: era, level: level)
                let starStr = String(repeating: "★", count: earnedStars) + String(repeating: "☆", count: 3 - earnedStars)
                let starLabel = SKLabelNode(text: starStr)
                starLabel.fontName = Constants.fontName
                starLabel.fontSize = 18
                starLabel.fontColor = earnedStars > 0 ? ColorPalette.goldColor : SKColor(white: 0.7, alpha: 0.65)
                starLabel.position = CGPoint(x: 0, y: -74)
                levelNode.addChild(starLabel)

                let levelData = LevelCatalog.level(era: era, subLevel: level)
                let doneMissions = levelData.missions.filter {
                    GameManager.shared.isMissionCompleted($0, levelId: levelData.levelId)
                }.count

                let infoBg = SKShapeNode(rectOf: CGSize(width: 142, height: 24), cornerRadius: 12)
                infoBg.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.78)
                infoBg.strokeColor = ColorPalette.goldColor.withAlphaComponent(0.5)
                infoBg.lineWidth = 1
                infoBg.position = CGPoint(x: 0, y: -96)
                levelNode.addChild(infoBg)

                let infoLabel = SKLabelNode(text: "🪙\(levelData.minimumGold) • ✓\(doneMissions)/3 Görev")
                infoLabel.fontName = Constants.fontName
                infoLabel.fontSize = 11
                infoLabel.fontColor = ColorPalette.goldColor
                infoLabel.verticalAlignmentMode = .center
                infoLabel.position = CGPoint(x: 0, y: -96)
                levelNode.addChild(infoLabel)
            } else {
                let lock = SKLabelNode(text: "🔒")
                lock.fontSize = 28
                lock.verticalAlignmentMode = .center
                levelNode.addChild(lock)
            }

            let nameLabel = SKLabelNode(text: "Bölüm \(level)")
            nameLabel.fontName = Constants.fontName
            nameLabel.fontSize = 15
            nameLabel.fontColor = .white
            nameLabel.position = CGPoint(x: 0, y: 60)
            levelNode.addChild(nameLabel)

            if level == 4 {
                let bossLabel = SKLabelNode(text: "⭐ BOSS")
                bossLabel.fontName = Constants.fontName
                bossLabel.fontSize = 13
                bossLabel.fontColor = SKColor(red: 1.0, green: 0.35, blue: 0.35, alpha: 1.0)
                bossLabel.position = CGPoint(x: 0, y: -120)
                levelNode.addChild(bossLabel)
            }

            addChild(levelNode)
        }

        // Era dinosaur showcase (bottom right)
        let types = DinosaurFactory.dinosaurTypes(for: era)
        if let showcaseType = types.last {
            let deco = NodeFactory.makeDinosaur(type: showcaseType)
            deco.xScale = -0.85
            deco.yScale = 0.85
            deco.position = CGPoint(x: size.width - 140, y: 70)
            deco.zPosition = 4
            addChild(deco)
        }

        // Back button
        let backButton = NodeFactory.makeButton(text: "Geri", size: CGSize(width: 150, height: 48), style: .secondary)
        backButton.position = CGPoint(x: 130, y: 95)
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

            for level in 1...4 {
                if name == "level_\(level)" && GameManager.shared.isLevelUnlocked(era: era, level: level) {
                    AudioManager.shared.playButtonSound(on: self)
                    GameManager.shared.currentLevel = level
                    GameManager.shared.resetForLevel()
                    let scene = GameScene(size: size)
                    transitionTo(scene)
                    return
                }
            }

            if name == "backButton" || name.hasPrefix("Geri") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = EraSelectScene(size: size)
                transitionTo(scene)
                return
            }
        }
    }
}
