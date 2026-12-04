import SpriteKit

class PlayerCharacter: SKNode {

    let characterType: CharacterType
    let health: HealthComponent
    private(set) var isGrounded = false
    var hasExtraJumpBuff = false

    private var groundedSurfaces: Set<ObjectIdentifier> = []
    private var coyoteTimer: TimeInterval = 0
    private var airJumpsRemaining = 0

    // Active temporary power-up timers
    private var speedBoostTimer: TimeInterval = 0
    private var shieldAuraNode: SKShapeNode?

    // Pixel art textures for animation
    private let idleTexture: SKTexture
    private let walk1Texture: SKTexture
    private let walk2Texture: SKTexture
    private let jumpTexture: SKTexture
    private var visualSprite: SKSpriteNode?
    private var walkAnimTimer: TimeInterval = 0
    private var walkFrameIndex = 0

    var isSpeedBoostActive: Bool { speedBoostTimer > 0 }

    init(type: CharacterType) {
        self.characterType = type
        self.health = HealthComponent(lives: GameManager.shared.lives)
        let prefix = type == .boy ? "boy" : "girl"
        self.idleTexture = NodeFactory.pixelTexture(named: "\(prefix)_idle")
        self.walk1Texture = NodeFactory.pixelTexture(named: "\(prefix)_walk1")
        self.walk2Texture = NodeFactory.pixelTexture(named: "\(prefix)_walk2")
        self.jumpTexture = NodeFactory.pixelTexture(named: "\(prefix)_jump")
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        name = "playerCharacter"
        zPosition = Constants.ZPosition.player

        // Add visual node
        let visual = NodeFactory.makePlayer(type: characterType)
        visual.name = "visual"
        addChild(visual)
        visualSprite = visual.childNode(withName: "sprite") as? SKSpriteNode

        // Compound physics body: rounded circle at feet + 76pt total height so player clears platforms cleanly
        let feetCircle = SKPhysicsBody(circleOfRadius: 18, center: CGPoint(x: 0, y: 18))
        let torsoRect = SKPhysicsBody(rectangleOf: CGSize(width: 32, height: 44), center: CGPoint(x: 0, y: 54))
        let body = SKPhysicsBody(bodies: [feetCircle, torsoRect])
        body.categoryBitMask = PhysicsCategory.player
        body.contactTestBitMask = PhysicsCategory.coin | PhysicsCategory.enemy | PhysicsCategory.powerUp |
                                   PhysicsCategory.boundary | PhysicsCategory.endFlag |
                                   PhysicsCategory.ground | PhysicsCategory.platform
        body.collisionBitMask = PhysicsCategory.ground | PhysicsCategory.platform
        body.allowsRotation = false
        body.friction = 0.0
        body.restitution = 0
        body.mass = 1.0
        physicsBody = body
    }

    // MARK: - Movement

    func applyMovement(direction: CGFloat) {
        guard let body = physicsBody else { return }
        let speedMultiplier: CGFloat = isSpeedBoostActive ? 1.45 : 1.0
        let targetVelocityX = direction * Constants.playerMoveSpeed * speedMultiplier
        body.velocity.dx = targetVelocityX

        // Flip sprite based on direction
        if direction < -0.1 {
            childNode(withName: "visual")?.xScale = -1
        } else if direction > 0.1 {
            childNode(withName: "visual")?.xScale = 1
        }
    }

    func jump(isJustPressed: Bool) {
        guard let body = physicsBody else { return }

        if isGrounded || coyoteTimer > 0 {
            body.velocity.dy = 0
            body.applyImpulse(CGVector(dx: 0, dy: Constants.playerJumpImpulse * body.mass))
            isGrounded = false
            coyoteTimer = 0
            AudioManager.shared.playJumpSound(on: self)
        } else if isJustPressed && airJumpsRemaining > 0 {
            airJumpsRemaining -= 1
            body.velocity.dy = 0
            body.applyImpulse(CGVector(dx: 0, dy: Constants.playerJumpImpulse * 0.9 * body.mass))
            showDoubleJumpEffect()
            AudioManager.shared.playJumpSound(on: self)
        }
    }

    func beginGroundContact(with surface: SKNode) {
        groundedSurfaces.insert(ObjectIdentifier(surface))
        isGrounded = true
        coyoteTimer = 0
        airJumpsRemaining = hasExtraJumpBuff ? 1 : 0
    }

    func endGroundContact(with surface: SKNode) {
        let wasTracked = groundedSurfaces.remove(ObjectIdentifier(surface)) != nil
        if wasTracked && groundedSurfaces.isEmpty {
            if isGrounded {
                coyoteTimer = 0.1
            }
            isGrounded = false
        }
    }

    func resetGroundState() {
        groundedSurfaces.removeAll()
        isGrounded = false
        coyoteTimer = 0
        airJumpsRemaining = hasExtraJumpBuff ? 1 : 0
    }

    // MARK: - Power-Ups & Damage

    func activateShield(duration: TimeInterval) {
        health.grantInvincibility(duration: duration)
        showShieldAura()
    }

    func activateSpeedBoost(duration: TimeInterval) {
        speedBoostTimer = Swift.max(speedBoostTimer, duration)
        visualSprite?.color = ColorPalette.goldColor
        visualSprite?.colorBlendFactor = 0.3
    }

    func takeDamage() -> Bool {
        let damaged = health.takeDamage()
        if damaged {
            AudioManager.shared.playHurtSound(on: self)
            // Knockback
            physicsBody?.velocity = CGVector(dx: -200, dy: 300)
        }
        return damaged
    }

    private func showShieldAura() {
        if shieldAuraNode == nil {
            let aura = SKShapeNode(circleOfRadius: 68)
            aura.fillColor = SKColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 0.18)
            aura.strokeColor = SKColor(red: 0.4, green: 0.9, blue: 1.0, alpha: 0.8)
            aura.lineWidth = 3
            aura.position = CGPoint(x: 0, y: 68)
            aura.zPosition = 5
            addChild(aura)
            shieldAuraNode = aura
        }
        shieldAuraNode?.isHidden = false
    }

    private func showDoubleJumpEffect() {
        let puff = SKShapeNode(circleOfRadius: 18)
        puff.fillColor = SKColor(white: 1.0, alpha: 0.6)
        puff.strokeColor = .clear
        puff.position = CGPoint(x: 0, y: 6)
        addChild(puff)
        puff.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 2.0, duration: 0.25),
                SKAction.fadeOut(withDuration: 0.25)
            ]),
            SKAction.removeFromParent()
        ]))
    }

    // MARK: - Update

    func update(deltaTime: TimeInterval) {
        health.update(deltaTime: deltaTime)

        if coyoteTimer > 0 {
            coyoteTimer = Swift.max(0, coyoteTimer - deltaTime)
        }

        if speedBoostTimer > 0 {
            speedBoostTimer -= deltaTime
            if speedBoostTimer <= 0 {
                speedBoostTimer = 0
                visualSprite?.colorBlendFactor = 0.0
            }
        }

        if let visual = childNode(withName: "visual") {
            health.applyInvincibilityVisual(to: visual)
        }

        if !health.isInvincible {
            shieldAuraNode?.isHidden = true
        }

        // Clamp vertical velocity
        if let body = physicsBody {
            body.velocity.dy = body.velocity.dy.clamped(to: -Constants.maxPlayerVelocityY...Constants.maxPlayerVelocityY)
        }

        // Pixel-art sprite animation
        animateWalk(deltaTime: deltaTime)
    }

    private func animateWalk(deltaTime: TimeInterval) {
        guard let sprite = visualSprite else { return }
        let isMoving = abs(physicsBody?.velocity.dx ?? 0) > 10

        if !isGrounded {
            sprite.texture = jumpTexture
        } else if isMoving {
            walkAnimTimer += deltaTime
            if walkAnimTimer >= 0.14 {
                walkAnimTimer = 0
                walkFrameIndex = (walkFrameIndex + 1) % 2
            }
            sprite.texture = walkFrameIndex == 0 ? walk1Texture : walk2Texture
        } else {
            walkAnimTimer = 0
            sprite.texture = idleTexture
        }
    }

    func syncLivesToManager() {
        GameManager.shared.lives = health.lives
    }
}
