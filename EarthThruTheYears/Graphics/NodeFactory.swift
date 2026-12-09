import SpriteKit

enum ButtonStyle {
    case primary
    case gold
    case secondary
    case danger
}

enum NodeFactory {

    // MARK: - Texture Helpers

    static func hdTexture(named name: String) -> SKTexture {
        let texture = SKTexture(imageNamed: name)
        texture.filteringMode = .linear
        return texture
    }

    static func pixelTexture(named name: String) -> SKTexture {
        return hdTexture(named: name)
    }

    // MARK: - Player Character

    static func makePlayer(type: CharacterType) -> SKNode {
        let root = SKNode()
        root.name = "player"

        // Ground contact shadow
        let shadow = SKShapeNode(ellipseOf: CGSize(width: 58, height: 14))
        shadow.fillColor = SKColor(white: 0, alpha: 0.28)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: 2)
        shadow.zPosition = -1
        shadow.name = "shadow"
        root.addChild(shadow)

        let texture = hdTexture(named: type == .boy ? "boy_idle" : "girl_idle")
        let sprite = SKSpriteNode(texture: texture)
        sprite.name = "sprite"
        sprite.size = CGSize(width: 96, height: 122)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0) // Bottom-center anchor
        sprite.position = CGPoint(x: 0, y: 0)
        root.addChild(sprite)

        return root
    }

    // MARK: - Robot Companion

    static func makeRobot() -> SKNode {
        let root = SKNode()
        root.name = "robot"

        // Soft cyan thruster glow
        let glow = SKShapeNode(circleOfRadius: 28)
        glow.fillColor = SKColor(red: 0.2, green: 0.85, blue: 1.0, alpha: 0.16)
        glow.strokeColor = .clear
        glow.position = CGPoint(x: 0, y: -4)
        glow.zPosition = -1
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.18, duration: 0.7),
            SKAction.scale(to: 0.92, duration: 0.7)
        ])
        glow.run(SKAction.repeatForever(pulse))
        root.addChild(glow)

        let sprite = SKSpriteNode(texture: hdTexture(named: "robot"))
        sprite.size = CGSize(width: 64, height: 72)
        root.addChild(sprite)

        return root
    }

    // MARK: - Dinosaurs

    static func makeDinosaur(type: DinosaurType) -> SKNode {
        let root = SKNode()
        root.name = "dinosaur"

        let imageName: String
        let spriteSize: CGSize

        switch type {
        case .coelophysis:
            imageName = "dino_coelophysis"
            spriteSize = CGSize(width: 118, height: 76)
        case .smallRaptor:
            imageName = "dino_raptor"
            spriteSize = CGSize(width: 124, height: 94)
        case .plateosaurus:
            imageName = "dino_plateosaurus"
            spriteSize = CGSize(width: 150, height: 130)
        case .stegosaurus:
            imageName = "dino_stegosaurus"
            spriteSize = CGSize(width: 164, height: 112)
        case .triceratops:
            imageName = "dino_triceratops"
            spriteSize = CGSize(width: 164, height: 112)
        case .tRex:
            imageName = "dino_trex"
            spriteSize = CGSize(width: 186, height: 154)
        case .largeSauropod:
            imageName = "dino_sauropod"
            spriteSize = CGSize(width: 210, height: 210)
        case .pterodactyl:
            imageName = "dino_pterodactyl"
            spriteSize = CGSize(width: 138, height: 94)
        }

        if !type.isFlying {
            let shadow = SKShapeNode(ellipseOf: CGSize(width: spriteSize.width * 0.65, height: 16))
            shadow.fillColor = SKColor(white: 0, alpha: 0.28)
            shadow.strokeColor = .clear
            shadow.position = CGPoint(x: 0, y: 2)
            shadow.zPosition = -1
            root.addChild(shadow)
        }

        let sprite = SKSpriteNode(texture: hdTexture(named: imageName))
        sprite.name = "sprite"
        sprite.size = spriteSize
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        root.addChild(sprite)

        if type.isFlying {
            let flap = SKAction.sequence([
                SKAction.scaleY(to: 0.90, duration: 0.24),
                SKAction.scaleY(to: 1.06, duration: 0.24)
            ])
            sprite.run(SKAction.repeatForever(flap))
        } else {
            let strideBob = SKAction.sequence([
                SKAction.scaleY(to: 0.97, duration: 0.35),
                SKAction.scaleY(to: 1.02, duration: 0.35)
            ])
            sprite.run(SKAction.repeatForever(strideBob))
        }

        return root
    }

    // MARK: - Coin

    static func makeCoin() -> SKNode {
        let container = SKNode()
        container.name = "coin"

        let glow = SKShapeNode(circleOfRadius: 24)
        glow.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.15, alpha: 0.22)
        glow.strokeColor = .clear
        glow.zPosition = -1
        container.addChild(glow)

        let sprite = SKSpriteNode(texture: hdTexture(named: "coin"))
        sprite.size = CGSize(width: 44, height: 44)
        container.addChild(sprite)

        let float = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 6, duration: 0.75),
            SKAction.moveBy(x: 0, y: -6, duration: 0.75)
        ])
        float.timingMode = .easeInEaseOut
        container.run(SKAction.repeatForever(float))

        let shimmer = SKAction.sequence([
            SKAction.scaleX(to: 0.82, duration: 0.6),
            SKAction.scaleX(to: 1.0, duration: 0.6)
        ])
        sprite.run(SKAction.repeatForever(shimmer))

        return container
    }

    // MARK: - End Flag

    static func makeEndFlag() -> SKNode {
        let root = SKNode()
        root.name = "endFlag"

        let glow = SKShapeNode(circleOfRadius: 54)
        glow.fillColor = SKColor(red: 1.0, green: 0.85, blue: 0.2, alpha: 0.16)
        glow.strokeColor = .clear
        glow.position = CGPoint(x: 15, y: 140)
        glow.zPosition = -1
        root.addChild(glow)

        let sprite = SKSpriteNode(texture: hdTexture(named: "end_flag"))
        sprite.size = CGSize(width: 120, height: 190)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        sprite.position = CGPoint(x: 0, y: 0)
        root.addChild(sprite)

        let wave = SKAction.sequence([
            SKAction.scaleX(to: 1.04, duration: 0.7),
            SKAction.scaleX(to: 0.96, duration: 0.7)
        ])
        sprite.run(SKAction.repeatForever(wave))

        return root
    }

    // MARK: - Trees & Scenery

    static func makeTree(era: Era) -> SKNode {
        let root = SKNode()

        let imageName: String
        let treeSize: CGSize
        switch era {
        case .triassic:
            imageName = "tree_triassic"
            treeSize = CGSize(width: 175, height: 230)
        case .jurassic:
            imageName = "tree_jurassic"
            treeSize = CGSize(width: 210, height: 255)
        case .cretaceous:
            imageName = "tree_cretaceous"
            treeSize = CGSize(width: 185, height: 230)
        }

        let sprite = SKSpriteNode(texture: hdTexture(named: imageName))
        sprite.size = treeSize
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        sprite.position = CGPoint(x: 0, y: -6)
        root.addChild(sprite)

        // Subtle wind sway
        let sway = SKAction.sequence([
            SKAction.rotate(toAngle: 0.022, duration: 2.2),
            SKAction.rotate(toAngle: -0.022, duration: 2.2)
        ])
        sway.timingMode = .easeInEaseOut
        sprite.run(SKAction.repeatForever(sway))

        return root
    }

    static func makeRockBush() -> SKNode {
        let root = SKNode()
        let sprite = SKSpriteNode(texture: hdTexture(named: "rock_bush"))
        sprite.size = CGSize(width: 112, height: 84)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        sprite.position = CGPoint(x: 0, y: -4)
        root.addChild(sprite)
        return root
    }

    // MARK: - Power-ups

    static func makePowerUp(type: PowerUpType) -> SKNode {
        let root = SKNode()
        root.name = "powerUp"

        let imageName: String
        let glowColor: SKColor
        switch type {
        case .extraLife:
            imageName = "powerup_life"
            glowColor = SKColor(red: 0.25, green: 0.95, blue: 0.45, alpha: 0.28)
        case .shield:
            imageName = "powerup_shield"
            glowColor = SKColor(red: 0.2, green: 0.85, blue: 1.0, alpha: 0.28)
        case .speedBoost:
            imageName = "powerup_speed"
            glowColor = SKColor(red: 1.0, green: 0.82, blue: 0.15, alpha: 0.30)
        }

        let aura = SKShapeNode(circleOfRadius: 32)
        aura.fillColor = glowColor
        aura.strokeColor = .clear
        aura.zPosition = -1
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.25, duration: 0.65),
            SKAction.scale(to: 0.9, duration: 0.65)
        ])
        aura.run(SKAction.repeatForever(pulse))
        root.addChild(aura)

        let sprite = SKSpriteNode(texture: hdTexture(named: imageName))
        sprite.size = CGSize(width: 56, height: 56)
        root.addChild(sprite)

        let bounce = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 8, duration: 0.6),
            SKAction.moveBy(x: 0, y: -8, duration: 0.6)
        ])
        bounce.timingMode = .easeInEaseOut
        root.run(SKAction.repeatForever(bounce))

        return root
    }

    // MARK: - Modern UI Components

    static func makeMenuBackdrop(era: Era = .jurassic, sceneSize: CGSize) -> SKNode {
        let root = SKNode()
        root.name = "menuBackdrop"
        root.zPosition = -50

        let bgName: String
        switch era {
        case .triassic: bgName = "bg_triassic"
        case .jurassic: bgName = "bg_jurassic"
        case .cretaceous: bgName = "bg_cretaceous"
        }

        // Crop left half of panoramic texture and aspect-fill the scene size
        let fullTexture = hdTexture(named: bgName)
        let leftHalf = SKTexture(rect: CGRect(x: 0, y: 0, width: 0.5, height: 1.0), in: fullTexture)
        let bgAspect: CGFloat = 16.0 / 9.0
        let fillW = Swift.max(sceneSize.width, sceneSize.height * bgAspect)
        let fillH = fillW / bgAspect
        let bgSprite = SKSpriteNode(texture: leftHalf, size: CGSize(width: fillW, height: fillH))
        bgSprite.name = "backdropSprite"
        bgSprite.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)
        root.addChild(bgSprite)

        // Sleek dark atmospheric scrim so foreground UI pops cleanly
        let scrim = SKSpriteNode(color: SKColor(red: 0.04, green: 0.08, blue: 0.10, alpha: 0.56), size: sceneSize)
        scrim.name = "backdropScrim"
        scrim.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)
        scrim.zPosition = 1
        root.addChild(scrim)

        return root
    }

    static func makeGlassCard(size: CGSize, accentColor: SKColor = ColorPalette.goldColor, cornerRadius: CGFloat = 18) -> SKShapeNode {
        let card = SKShapeNode(rectOf: size, cornerRadius: cornerRadius)
        card.fillColor = SKColor(red: 0.06, green: 0.11, blue: 0.15, alpha: 0.78)
        card.strokeColor = accentColor.withAlphaComponent(0.65)
        card.lineWidth = 2.0
        return card
    }

    static func makeTitleLabel(text: String, fontSize: CGFloat = 40, color: SKColor = ColorPalette.goldColor) -> SKNode {
        let container = SKNode()

        let shadow = SKLabelNode(text: text)
        shadow.fontName = Constants.fontName
        shadow.fontSize = fontSize
        shadow.fontColor = SKColor(white: 0, alpha: 0.65)
        shadow.verticalAlignmentMode = .center
        shadow.position = CGPoint(x: 2, y: -3)
        container.addChild(shadow)

        let main = SKLabelNode(text: text)
        main.fontName = Constants.fontName
        main.fontSize = fontSize
        main.fontColor = color
        main.verticalAlignmentMode = .center
        container.addChild(main)

        return container
    }

    static func makeButton(text: String,
                           size: CGSize = CGSize(width: 260, height: 55),
                           style: ButtonStyle = .primary) -> SKNode {
        let root = SKNode()
        root.name = text

        let fill: SKColor
        let border: SKColor
        let bottomShade: SKColor
        switch style {
        case .primary:
            fill = SKColor(red: 0.14, green: 0.62, blue: 0.34, alpha: 1.0)
            border = SKColor(red: 0.45, green: 0.92, blue: 0.58, alpha: 0.9)
            bottomShade = SKColor(red: 0.07, green: 0.36, blue: 0.18, alpha: 1.0)
        case .gold:
            fill = SKColor(red: 0.88, green: 0.60, blue: 0.08, alpha: 1.0)
            border = SKColor(red: 1.0, green: 0.90, blue: 0.45, alpha: 0.95)
            bottomShade = SKColor(red: 0.55, green: 0.34, blue: 0.02, alpha: 1.0)
        case .secondary:
            fill = SKColor(red: 0.12, green: 0.22, blue: 0.30, alpha: 0.92)
            border = SKColor(red: 0.48, green: 0.72, blue: 0.88, alpha: 0.75)
            bottomShade = SKColor(red: 0.05, green: 0.11, blue: 0.16, alpha: 1.0)
        case .danger:
            fill = SKColor(red: 0.76, green: 0.18, blue: 0.22, alpha: 1.0)
            border = SKColor(red: 1.0, green: 0.52, blue: 0.54, alpha: 0.9)
            bottomShade = SKColor(red: 0.45, green: 0.08, blue: 0.10, alpha: 1.0)
        }

        let radius = size.height * 0.32

        // 3D drop bevel underneath
        let bevel = SKShapeNode(rectOf: size, cornerRadius: radius)
        bevel.fillColor = bottomShade
        bevel.strokeColor = .clear
        bevel.position = CGPoint(x: 0, y: -4)
        bevel.name = "\(text)_bevel"
        root.addChild(bevel)

        // Main pill body
        let bg = SKShapeNode(rectOf: size, cornerRadius: radius)
        bg.fillColor = fill
        bg.strokeColor = border
        bg.lineWidth = 2.0
        bg.name = "\(text)_bg"
        root.addChild(bg)

        // Top glossy highlight band
        let gloss = SKShapeNode(rectOf: CGSize(width: size.width - 18, height: size.height * 0.36),
                                cornerRadius: radius * 0.6)
        gloss.fillColor = SKColor(white: 1.0, alpha: 0.16)
        gloss.strokeColor = .clear
        gloss.position = CGPoint(x: 0, y: size.height * 0.22)
        gloss.name = "\(text)_gloss"
        root.addChild(gloss)

        // Subtle label shadow
        let labelShadow = SKLabelNode(text: text)
        labelShadow.fontName = Constants.fontName
        labelShadow.fontSize = 21
        labelShadow.fontColor = SKColor(white: 0, alpha: 0.45)
        labelShadow.verticalAlignmentMode = .center
        labelShadow.position = CGPoint(x: 1, y: -2)
        labelShadow.name = "\(text)_shadow"
        root.addChild(labelShadow)

        let label = SKLabelNode(text: text)
        label.fontName = Constants.fontName
        label.fontSize = 21
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.name = "\(text)_label"
        root.addChild(label)

        return root
    }

    // MARK: - Lightweight Particle Effects (Game Juice)

    static func spawnCoinBurst(at position: CGPoint, in parent: SKNode) {
        for i in 0..<6 {
            let angle = Double(i) * (Double.pi * 2.0 / 6.0) + Double.random(in: -0.2...0.2)
            let spark = SKShapeNode(circleOfRadius: CGFloat.random(in: 3...5))
            spark.fillColor = i % 2 == 0 ? ColorPalette.goldColor : .white
            spark.strokeColor = .clear
            spark.position = position
            spark.zPosition = Constants.ZPosition.foreground
            parent.addChild(spark)

            let dist = CGFloat.random(in: 24...44)
            let dx = CGFloat(cos(angle)) * dist
            let dy = CGFloat(sin(angle)) * dist
            spark.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: dx, y: dy, duration: 0.32),
                    SKAction.fadeOut(withDuration: 0.32),
                    SKAction.scale(to: 0.2, duration: 0.32)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    static func spawnDustPuff(at position: CGPoint, in parent: SKNode) {
        for i in 0..<5 {
            let puff = SKShapeNode(circleOfRadius: CGFloat.random(in: 5...9))
            puff.fillColor = SKColor(white: 0.95, alpha: 0.45)
            puff.strokeColor = .clear
            puff.position = CGPoint(x: position.x + CGFloat(i - 2) * 8, y: position.y + 4)
            puff.zPosition = Constants.ZPosition.foreground
            parent.addChild(puff)

            let dx = CGFloat(i - 2) * CGFloat.random(in: 6...12)
            let dy = CGFloat.random(in: 6...18)
            puff.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: dx, y: dy, duration: 0.28),
                    SKAction.scale(to: 1.6, duration: 0.28),
                    SKAction.fadeOut(withDuration: 0.28)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    static func spawnStompBurst(at position: CGPoint, in parent: SKNode) {
        for i in 0..<8 {
            let angle = Double(i) * (Double.pi * 2.0 / 8.0)
            let star = SKShapeNode(circleOfRadius: CGFloat.random(in: 4...7))
            star.fillColor = i % 2 == 0 ? SKColor(red: 1.0, green: 0.65, blue: 0.15, alpha: 1.0) : ColorPalette.goldColor
            star.strokeColor = .clear
            star.position = position
            star.zPosition = Constants.ZPosition.foreground
            parent.addChild(star)

            let dist = CGFloat.random(in: 36...64)
            star.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: CGFloat(cos(angle)) * dist, y: CGFloat(sin(angle)) * dist, duration: 0.38),
                    SKAction.fadeOut(withDuration: 0.38),
                    SKAction.scale(to: 0.15, duration: 0.38)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    static func makeAmberGem() -> SKNode {
        let container = SKNode()
        container.name = "amberGem"

        let glow = SKShapeNode(circleOfRadius: 28)
        glow.fillColor = ColorPalette.amberColor.withAlphaComponent(0.28)
        glow.strokeColor = ColorPalette.amberColor.withAlphaComponent(0.55)
        glow.lineWidth = 1.5
        glow.zPosition = -1
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.2, duration: 0.7),
            SKAction.scale(to: 0.9, duration: 0.7)
        ])
        glow.run(SKAction.repeatForever(pulse))
        container.addChild(glow)

        let sprite = SKSpriteNode(texture: hdTexture(named: "amber_gem"))
        sprite.size = CGSize(width: 38, height: 50)
        container.addChild(sprite)

        let float = SKAction.sequence([
            SKAction.moveBy(x: 0, y: 8, duration: 0.85),
            SKAction.moveBy(x: 0, y: -8, duration: 0.85)
        ])
        float.timingMode = .easeInEaseOut
        container.run(SKAction.repeatForever(float))

        return container
    }

    static func makeTreasureChest(isOpen: Bool = false) -> SKNode {
        let container = SKNode()
        container.name = "treasureChest"

        let glow = SKShapeNode(circleOfRadius: 42)
        glow.name = "chestGlow"
        glow.fillColor = ColorPalette.goldColor.withAlphaComponent(0.22)
        glow.strokeColor = ColorPalette.goldColor.withAlphaComponent(0.45)
        glow.lineWidth = 1.5
        glow.position = CGPoint(x: 0, y: 26)
        glow.zPosition = -1
        let pulse = SKAction.sequence([
            SKAction.scale(to: 1.15, duration: 0.9),
            SKAction.scale(to: 0.92, duration: 0.9)
        ])
        glow.run(SKAction.repeatForever(pulse))
        container.addChild(glow)

        let sprite = SKSpriteNode(texture: hdTexture(named: isOpen ? "chest_open" : "chest_closed"))
        sprite.name = "chestSprite"
        sprite.size = CGSize(width: 72, height: 62)
        sprite.anchorPoint = CGPoint(x: 0.5, y: 0)
        sprite.position = CGPoint(x: 0, y: 0)
        container.addChild(sprite)

        return container
    }

    static func spawnTreasureBurst(at position: CGPoint, in parent: SKNode) {
        for i in 0..<14 {
            let angle = Double(i) * (Double.pi * 2.0 / 14.0) + Double.random(in: -0.12...0.12)
            let spark = SKShapeNode(circleOfRadius: CGFloat.random(in: 4...7))
            spark.fillColor = i % 3 == 0 ? ColorPalette.amberColor : (i % 3 == 1 ? ColorPalette.goldColor : .white)
            spark.strokeColor = .clear
            spark.position = position
            spark.zPosition = Constants.ZPosition.foreground
            parent.addChild(spark)

            let dist = CGFloat.random(in: 42...92)
            let dx = CGFloat(cos(angle)) * dist
            let dy = CGFloat(sin(angle)) * dist + 28
            spark.run(SKAction.sequence([
                SKAction.group([
                    SKAction.moveBy(x: dx, y: dy, duration: 0.55),
                    SKAction.fadeOut(withDuration: 0.55),
                    SKAction.scale(to: 0.2, duration: 0.55)
                ]),
                SKAction.removeFromParent()
            ]))
        }
    }

    static func spawnFloatingText(_ text: String, at position: CGPoint, color: SKColor, in parent: SKNode) {
        let label = SKLabelNode(text: text)
        label.fontName = Constants.fontName
        label.fontSize = 20
        label.fontColor = color
        label.position = position
        label.zPosition = Constants.ZPosition.overlay
        parent.addChild(label)

        label.run(SKAction.sequence([
            SKAction.group([
                SKAction.moveBy(x: 0, y: 46, duration: 0.7),
                SKAction.fadeOut(withDuration: 0.7)
            ]),
            SKAction.removeFromParent()
        ]))
    }
}
