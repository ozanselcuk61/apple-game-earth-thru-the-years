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

    // HD illustrated animation textures
    private let idleTexture: SKTexture
    private let walk1Texture: SKTexture
    private let walk2Texture: SKTexture
    private let jumpTexture: SKTexture
    private var visualSprite: SKSpriteNode?
    private var shadowNode: SKNode?
    private var walkAnimTimer: TimeInterval = 0
    private var walkFrameIndex = 0
    private var facingDirection: CGFloat = 1

    var isSpeedBoostActive: Bool { speedBoostTimer > 0 }

    init(type: CharacterType) {
        self.characterType = type
        self.health = HealthComponent(lives: GameManager.shared.lives)
        let prefix = type == .boy ? "boy" : "girl"
        self.idleTexture = NodeFactory.hdTexture(named: "\(prefix)_idle")
        self.walk1Texture = NodeFactory.hdTexture(named: "\(prefix)_walk1")
        self.walk2Texture = NodeFactory.hdTexture(named: "\(prefix)_walk2")
        self.jumpTexture = NodeFactory.hdTexture(named: "\(prefix)_jump")
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        name = "playerCharacter"
        zPosition = Constants.ZPosition.player

        let visual = NodeFactory.makePlayer(type: characterType)
        visual.name = "visual"
        addChild(visual)
        visualSprite = visual.childNode(withName: "sprite") as? SKSpriteNode
        shadowNode = visual.childNode(withName: "shadow")

        // Subtle perk aura badge for unlocked special explorer perks
        applyActivePerkVisual()

        // Compound physics body: rounded circle at feet + 76pt total height so player clears platforms cleanly
        let feetCircle = SKPhysicsBody(circleOfRadius: 18, center: CGPoint(x: 0, y: 18))
        let torsoRect = SKPhysicsBody(rectangleOf: CGSize(width: 32, height: 44), center: CGPoint(x: 0, y: 54))
        let body = SKPhysicsBody(bodies: [feetCircle, torsoRect])
        body.categoryBitMask = PhysicsCategory.player
        body.contactTestBitMask = PhysicsCategory.coin | PhysicsCategory.amber | PhysicsCategory.chest |
                                   PhysicsCategory.enemy | PhysicsCategory.powerUp |
                                   PhysicsCategory.boundary | PhysicsCategory.endFlag |
                                   PhysicsCategory.ground | PhysicsCategory.platform
        body.collisionBitMask = PhysicsCategory.ground | PhysicsCategory.platform
        body.allowsRotation = false
        body.friction = 0.0
        body.linearDamping = 0.0
        body.restitution = 0
        body.mass = 1.0
        physicsBody = body
    }

    private func applyActivePerkVisual() {
        let perk = GameManager.shared.activePerk
        guard perk != .classic else { return }
        let ringColor: SKColor
        switch perk {
        case .classic: return
        case .goldHunter: ringColor = ColorPalette.goldColor
        case .astronaut: ringColor = ColorPalette.robotAccent
        case .knight: ringColor = SKColor(red: 0.30, green: 0.92, blue: 0.52, alpha: 1.0)
        }
        let ring = SKShapeNode(ellipseOf: CGSize(width: 66, height: 18))
        ring.fillColor = ringColor.withAlphaComponent(0.18)
        ring.strokeColor = ringColor.withAlphaComponent(0.75)
        ring.lineWidth = 2.0
        ring.glowWidth = 2.0
        ring.position = CGPoint(x: 0, y: 4)
        ring.zPosition = -0.5
        addChild(ring)
    }

    // MARK: - Movement

    func applyMovement(direction: CGFloat) {
        guard let body = physicsBody else { return }
        let speedMultiplier: CGFloat = isSpeedBoostActive ? 1.45 : 1.0
        let targetVelocityX = direction * Constants.playerMoveSpeed * speedMultiplier
        body.velocity.dx = targetVelocityX

        // Flip sprite based on direction
        if direction < -0.1 {
            facingDirection = -1
            childNode(withName: "visual")?.xScale = -1
        } else if direction > 0.1 {
            facingDirection = 1
            childNode(withName: "visual")?.xScale = 1
        }
    }

    func jump(isJustPressed: Bool) {
        guard let body = physicsBody else { return }
        let jumpVelocity = Constants.playerJumpImpulse * GameManager.shared.jumpBoostMultiplier

        if isGrounded || coyoteTimer > 0 {
            body.velocity.dy = jumpVelocity
            groundedSurfaces.removeAll()
            isGrounded = false
            coyoteTimer = 0
            playSquashStretch(scaleX: 0.86, scaleY: 1.16)
            if let parent = parent {
                NodeFactory.spawnDustPuff(at: position, in: parent)
            }
            AudioManager.shared.playJumpSound(on: self)
        } else if isJustPressed && airJumpsRemaining > 0 {
            airJumpsRemaining -= 1
            body.velocity.dy = jumpVelocity * 0.92
            playSquashStretch(scaleX: 0.84, scaleY: 1.18)
            showDoubleJumpEffect()
            AudioManager.shared.playJumpSound(on: self)
        }
    }

    func beginGroundContact(with surface: SKNode) {
        let wasAirborne = !isGrounded
        groundedSurfaces.insert(ObjectIdentifier(surface))
        isGrounded = true
        coyoteTimer = 0
        airJumpsRemaining = (hasExtraJumpBuff || GameManager.shared.hasPermanentDoubleJump) ? 1 : 0

        if wasAirborne {
            playSquashStretch(scaleX: 1.16, scaleY: 0.86)
            if let parent = parent {
                NodeFactory.spawnDustPuff(at: position, in: parent)
            }
        }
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
        airJumpsRemaining = (hasExtraJumpBuff || GameManager.shared.hasPermanentDoubleJump) ? 1 : 0
    }

    private func playSquashStretch(scaleX: CGFloat, scaleY: CGFloat) {
        guard let sprite = visualSprite else { return }
        sprite.removeAction(forKey: "squash")
        let squash = SKAction.sequence([
            SKAction.group([
                SKAction.scaleX(to: scaleX, duration: 0.07),
                SKAction.scaleY(to: scaleY, duration: 0.07)
            ]),
            SKAction.group([
                SKAction.scaleX(to: 1.0, duration: 0.12),
                SKAction.scaleY(to: 1.0, duration: 0.12)
            ])
        ])
        sprite.run(squash, withKey: "squash")
    }

    // MARK: - Power-Ups & Damage

    func activateShield(duration: TimeInterval) {
        health.grantInvincibility(duration: duration)
        showShieldAura()
    }

    func activateSpeedBoost(duration: TimeInterval) {
        speedBoostTimer = Swift.max(speedBoostTimer, duration)
        visualSprite?.color = ColorPalette.goldColor
        visualSprite?.colorBlendFactor = 0.25
    }

    func takeDamage() -> Bool {
        let damaged = health.takeDamage()
        if damaged {
            AudioManager.shared.playHurtSound(on: self)
            physicsBody?.velocity = CGVector(dx: -200 * facingDirection, dy: 300)
        }
        return damaged
    }

    private func showShieldAura() {
        if shieldAuraNode == nil {
            let aura = SKShapeNode(circleOfRadius: 68)
            aura.fillColor = SKColor(red: 0.2, green: 0.85, blue: 1.0, alpha: 0.16)
            aura.strokeColor = SKColor(red: 0.45, green: 0.95, blue: 1.0, alpha: 0.85)
            aura.lineWidth = 3
            aura.glowWidth = 4
            aura.position = CGPoint(x: 0, y: 62)
            aura.zPosition = 5
            addChild(aura)
            shieldAuraNode = aura
        }
        shieldAuraNode?.isHidden = false
    }

    private func showDoubleJumpEffect() {
        let ring = SKShapeNode(ellipseOf: CGSize(width: 44, height: 14))
        ring.fillColor = SKColor(red: 0.45, green: 0.92, blue: 1.0, alpha: 0.45)
        ring.strokeColor = .white
        ring.lineWidth = 2
        ring.position = CGPoint(x: 0, y: 6)
        addChild(ring)
        ring.run(SKAction.sequence([
            SKAction.group([
                SKAction.scale(to: 2.1, duration: 0.28),
                SKAction.fadeOut(withDuration: 0.28)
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

        shadowNode?.isHidden = !isGrounded

        // Clamp vertical velocity
        if let body = physicsBody {
            body.velocity.dy = body.velocity.dy.clamped(to: -Constants.maxPlayerVelocityY...Constants.maxPlayerVelocityY)
        }

        animateWalk(deltaTime: deltaTime)
    }

    private func animateWalk(deltaTime: TimeInterval) {
        guard let sprite = visualSprite else { return }
        let isMoving = abs(physicsBody?.velocity.dx ?? 0) > 10

        if !isGrounded {
            sprite.texture = jumpTexture
        } else if isMoving {
            walkAnimTimer += deltaTime
            let frameDuration = isSpeedBoostActive ? 0.10 : 0.14
            if walkAnimTimer >= frameDuration {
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
