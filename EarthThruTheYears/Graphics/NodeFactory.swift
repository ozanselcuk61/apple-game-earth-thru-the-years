import SpriteKit

enum NodeFactory {

    // MARK: - Texture Helper

    static func pixelTexture(named name: String) -> SKTexture {
        let texture = SKTexture(imageNamed: name)
        texture.filteringMode = .nearest
        return texture
    }

    // MARK: - Player Character

    static func makePlayer(type: CharacterType) -> SKNode {
        let root = SKNode()
        root.name = "player"

        let texture = pixelTexture(named: type == .boy ? "boy_idle" : "girl_idle")
        let sprite = SKSpriteNode(texture: texture)
        sprite.name = "sprite"
        sprite.setScale(2.0)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0) // Bottom-center anchor
        sprite.position = CGPoint(x: 0, y: 0)
        root.addChild(sprite)

        return root
    }

    // MARK: - Robot Companion

    static func makeRobot() -> SKNode {
        let root = SKNode()
        root.name = "robot"

        let sprite = SKSpriteNode(texture: pixelTexture(named: "robot"))
        sprite.setScale(2.0)
        root.addChild(sprite)

        return root
    }

    // MARK: - Dinosaurs

    static func makeDinosaur(type: DinosaurType) -> SKNode {
        let root = SKNode()
        root.name = "dinosaur"

        let imageName: String
        var scale: CGFloat = 2.0
        var tintColor: SKColor? = nil
        var tintBlend: CGFloat = 0.0

        switch type {
        case .coelophysis:
            imageName = "dino_coelophysis"
        case .smallRaptor:
            imageName = "dino_raptor"
        case .tRex:
            imageName = "dino_trex"
        case .triceratops:
            imageName = "dino_triceratops"
        case .stegosaurus:
            imageName = "dino_stegosaurus"
        case .largeSauropod:
            imageName = "dino_sauropod"
        case .pterodactyl:
            // Distinct purple-crimson tint and compact scale for flying dinosaur
            imageName = "dino_raptor"
            scale = 1.6
            tintColor = SKColor(red: 0.65, green: 0.25, blue: 0.85, alpha: 1.0)
            tintBlend = 0.45
        case .plateosaurus:
            // Distinct warm ochre tint and medium scale for Triassic prosauropod
            imageName = "dino_sauropod"
            scale = 1.45
            tintColor = SKColor(red: 0.85, green: 0.55, blue: 0.2, alpha: 1.0)
            tintBlend = 0.35
        }

        let sprite = SKSpriteNode(texture: pixelTexture(named: imageName))
        sprite.name = "sprite"
        sprite.setScale(scale)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0) // Bottom-center so dino sits on ground
        if let tintColor = tintColor {
            sprite.color = tintColor
            sprite.colorBlendFactor = tintBlend
        }
        root.addChild(sprite)

        return root
    }

    // MARK: - Coin

    static func makeCoin() -> SKNode {
        let container = SKNode()
        container.name = "coin"

        let sprite = SKSpriteNode(texture: pixelTexture(named: "coin"))
        sprite.setScale(2.0)
        container.addChild(sprite)

        // Subtle float animation
        let float = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 4, duration: 0.8),
            SKAction.moveBy(x: 0, y: -4, duration: 0.8)
        ])
        container.run(SKAction.repeatForever(float))

        return container
    }

    // MARK: - End Flag

    static func makeEndFlag() -> SKNode {
        let root = SKNode()
        root.name = "endFlag"

        let sprite = SKSpriteNode(texture: pixelTexture(named: "end_flag"))
        sprite.setScale(2.0)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0) // Base rests squarely on ground
        sprite.position = CGPoint(x: 0, y: 0)
        root.addChild(sprite)

        return root
    }

    // MARK: - Trees

    static func makeTree(era: Era) -> SKNode {
        let root = SKNode()

        let imageName: String
        switch era {
        case .triassic:
            imageName = "tree_triassic"
        case .jurassic:
            imageName = "tree_jurassic"
        case .cretaceous:
            imageName = "tree_cretaceous"
        }

        let sprite = SKSpriteNode(texture: pixelTexture(named: imageName))
        sprite.setScale(2.0)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0) // Trunk sits squarely on ground
        sprite.position = CGPoint(x: 0, y: 0)
        root.addChild(sprite)

        return root
    }

    // MARK: - UI Buttons

    static func makeButton(text: String, size: CGSize = CGSize(width: 260, height: 55)) -> SKNode {
        let root = SKNode()
        root.name = text

        let bg = SKShapeNode(rectOf: size, cornerRadius: 12)
        bg.fillColor = ColorPalette.buttonColor
        bg.strokeColor = ColorPalette.buttonHighlight
        bg.lineWidth = 2
        bg.name = "\(text)_bg"
        root.addChild(bg)

        let label = SKLabelNode(text: text)
        label.fontName = Constants.fontName
        label.fontSize = 22
        label.fontColor = ColorPalette.textColor
        label.verticalAlignmentMode = .center
        label.name = "\(text)_label"
        root.addChild(label)

        return root
    }

    // MARK: - Power-ups

    static func makePowerUp(type: PowerUpType) -> SKNode {
        let root = SKNode()
        root.name = "powerUp"

        switch type {
        case .extraLife:
            let sprite = SKSpriteNode(texture: pixelTexture(named: "powerup_life"))
            sprite.setScale(2.0)
            root.addChild(sprite)
        case .shield:
            let sprite = SKSpriteNode(texture: pixelTexture(named: "powerup_shield"))
            sprite.setScale(2.0)
            root.addChild(sprite)
        case .speedBoost:
            // Distinct golden speed badge so it doesn't look like an extra-life heart
            let badge = SKShapeNode(circleOfRadius: 24)
            badge.fillColor = SKColor(red: 1.0, green: 0.75, blue: 0.1, alpha: 0.9)
            badge.strokeColor = .white
            badge.lineWidth = 2.5
            root.addChild(badge)

            let bolt = SKLabelNode(text: "⚡")
            bolt.fontSize = 26
            bolt.verticalAlignmentMode = .center
            root.addChild(bolt)
        }

        // Bounce animation
        let bounce = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 8, duration: 0.6),
            SKAction.moveBy(x: 0, y: -8, duration: 0.6)
        ])
        root.run(SKAction.repeatForever(bounce))

        return root
    }
}
