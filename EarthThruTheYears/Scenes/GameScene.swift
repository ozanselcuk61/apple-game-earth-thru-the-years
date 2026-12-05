import UIKit
import SpriteKit

class GameScene: SKScene, SKPhysicsContactDelegate, ResponsiveScene {

    // Core components
    private var player: PlayerCharacter!
    private var robot: RobotCompanion!
    private var cameraManager: CameraManager!
    private var touchControls: TouchControlManager!
    private var hud: HUD!
    private var parallaxBackground: ParallaxBackground!

    // Level components
    private var levelComponents: LevelComponents!
    private let levelData: LevelData
    private var dinosaurs: [Dinosaur] = []
    private var coins: [Coin] = []
    private var platforms: [SKNode] = []

    // State
    private var lastUpdateTime: TimeInterval = 0
    private var isLevelComplete = false
    private var isRespawning = false
    private var isPaused2 = false // avoid conflict with SKScene.isPaused

    // Checkpoint system
    private var lastCheckpointX: CGFloat = 150
    private var checkpointPositions: [CGFloat] = []

    // Hardware keyboard state (Simulator & iPad keyboard)
    private var pressedKeys: Set<UIKeyboardHIDUsage> = []
    private var keyboardJumpJustPressed = false

    // Live layout tracking so safe-area or rotation changes always snap HUD & controls immediately
    private var lastLayoutViewSize: CGSize = .zero
    private var lastLayoutSafeInsets: UIEdgeInsets = .zero

    override init(size: CGSize) {
        self.levelData = LevelCatalog.level(era: GameManager.shared.currentEra,
                                             subLevel: GameManager.shared.currentLevel)
        super.init(size: size)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    override func didMove(to view: SKView) {
        // Enable multitouch!
        view.isMultipleTouchEnabled = true

        // Ensure scene size matches exact view aspect ratio before building camera & parallax
        let exactSize = ViewportLayout.sceneSize(for: view)
        if size != exactSize {
            size = exactSize
        }
        scaleMode = .aspectFit

        setupPhysics()
        setupBackground()
        buildLevel()
        setupPlayer()
        setupRobot()
        setupCamera()
        setupHUD()
        setupControls()

        // Position HUD and controls accurately for current device & orientation
        updateLayout(for: view)

        // Apply market power-ups after player & HUD are initialized
        applyMarketPowerUps()
    }

    override func didChangeSize(_ oldSize: CGSize) {
        super.didChangeSize(oldSize)
        if let skView = view {
            updateLayout(for: skView)
        }
    }

    func updateLayout(for view: SKView) {
        guard hud != nil, touchControls != nil else { return }

        let targetSize = ViewportLayout.sceneSize(for: view)
        if size != targetSize {
            size = targetSize
        }
        scaleMode = .aspectFit

        lastLayoutViewSize = view.bounds.size
        lastLayoutSafeInsets = view.safeAreaInsets

        cameraManager?.updateSceneSize(size)
        parallaxBackground?.updateSceneSize(size)

        let layout = ViewportLayout.compute(for: view, sceneSize: size, scaleMode: scaleMode)
        hud.updateLayout(layout)
        touchControls.updateLayout(layout)

        if let pauseCard = cameraManager?.cameraNode.childNode(withName: "pauseOverlay")?.childNode(withName: "pauseCardGroup") {
            let scale = Swift.min(1.0, layout.safeWidth / 460.0)
            pauseCard.setScale(scale)
        }
    }

    private func applyMarketPowerUps() {
        var activeIcons: [String] = []

        // Shield start: 10 seconds of shield protection without losing a life
        if GameManager.shared.hasShieldStart {
            player.activateShield(duration: 10.0)
            GameManager.shared.consumeMarketItem("shield_start")
            activeIcons.append("🛡")
        }

        // Double coins: activate for the full level before consuming 1 use
        if GameManager.shared.hasDoubleCoins {
            GameManager.shared.activeDoubleCoins = true
            GameManager.shared.consumeMarketItem("double_coins")
            activeIcons.append("2x💰")
        }

        // Gold magnet: pulls nearby coins toward player for the entire level
        if GameManager.shared.hasGoldMagnet {
            GameManager.shared.activeGoldMagnet = true
            GameManager.shared.consumeMarketItem("gold_magnet")
            activeIcons.append("🧲")
        }

        // Extra jump: grants 1 mid-air double jump per ground touch
        if GameManager.shared.hasExtraJump {
            GameManager.shared.activeExtraJump = true
            player.hasExtraJumpBuff = true
            GameManager.shared.consumeMarketItem("extra_jump")
            activeIcons.append("🦘")
        }

        // Robot attack: companion fires lasers at nearby dinosaurs
        if GameManager.shared.hasRobotAttack {
            GameManager.shared.activeRobotAttack = true
            GameManager.shared.consumeMarketItem("robot_attack")
            activeIcons.append("⚡")
        }

        hud.updateActiveBuffs(activeIcons)
    }

    // MARK: - Setup

    private func setupPhysics() {
        physicsWorld.gravity = CGVector(dx: 0, dy: Constants.gravity)
        physicsWorld.contactDelegate = self
    }

    private func setupBackground() {
        parallaxBackground = ParallaxBackground(scene: self, era: GameManager.shared.currentEra)
    }

    private func buildLevel() {
        let builder = LevelBuilder(levelData: levelData, scene: self)
        levelComponents = builder.build()
        dinosaurs = levelComponents.dinosaurs
        coins = levelComponents.coins
        platforms = levelComponents.platforms
        setupCheckpoints()
    }

    private func setupCheckpoints() {
        let levelWidth = levelComponents.levelWidth
        let segments = levelComponents.groundSegments
        // Place checkpoints near 25%, 50%, 75% of level, snapped onto safe solid ground
        let checkpointCount = 3
        for i in 1...checkpointCount {
            let desiredX = levelWidth * CGFloat(i) / CGFloat(checkpointCount + 1)
            let safeX = safeGroundX(near: desiredX, in: segments)
            checkpointPositions.append(safeX)

            // Visual checkpoint flag
            let flag = SKNode()
            flag.position = CGPoint(x: safeX, y: Constants.groundHeight)
            flag.zPosition = Constants.ZPosition.decoration

            let pole = SKSpriteNode(color: SKColor(white: 0.7, alpha: 0.8), size: CGSize(width: 4, height: 80))
            pole.position = CGPoint(x: 0, y: 40)
            flag.addChild(pole)

            let banner = SKSpriteNode(color: SKColor(red: 0.2, green: 0.7, blue: 1.0, alpha: 0.8),
                                       size: CGSize(width: 28, height: 18))
            banner.position = CGPoint(x: 16, y: 70)
            flag.addChild(banner)

            let cpLabel = SKLabelNode(text: "✓")
            cpLabel.fontSize = 14
            cpLabel.fontColor = .white
            cpLabel.verticalAlignmentMode = .center
            cpLabel.position = CGPoint(x: 16, y: 70)
            flag.addChild(cpLabel)

            flag.name = "checkpoint_\(i)"
            addChild(flag)
        }
    }

    private func safeGroundX(near targetX: CGFloat, in segments: [ClosedRange<CGFloat>]) -> CGFloat {
        let margin: CGFloat = 50
        let validSegments = segments.filter { $0.upperBound - $0.lowerBound >= margin * 2 }
        let chosen = validSegments.first(where: { $0.contains(targetX) })
            ?? validSegments.min(by: {
                let dA = Swift.min(abs($0.lowerBound - targetX), abs($0.upperBound - targetX))
                let dB = Swift.min(abs($1.lowerBound - targetX), abs($1.upperBound - targetX))
                return dA < dB
            })
        guard let segment = chosen else { return 150 }
        return targetX.clamped(to: (segment.lowerBound + margin)...(segment.upperBound - margin))
    }

    private func setupPlayer() {
        player = PlayerCharacter(type: GameManager.shared.selectedCharacter)
        player.position = CGPoint(x: 150, y: Constants.groundHeight + 20)
        addChild(player)
    }

    private func setupRobot() {
        robot = RobotCompanion(target: player)
        robot.position = CGPoint(x: 100, y: Constants.groundHeight + 90)
        addChild(robot)
    }

    private func setupCamera() {
        cameraManager = CameraManager(scene: self, levelWidth: levelComponents.levelWidth)
    }

    private func setupHUD() {
        hud = HUD()
        cameraManager.cameraNode.addChild(hud)

        hud.updateLives(GameManager.shared.lives)
        hud.updateGold(GameManager.shared.levelGold)
        hud.updateLevel(era: GameManager.shared.currentEra, level: GameManager.shared.currentLevel)
        hud.showGoldRequirement(current: 0, required: levelData.minimumGold)
    }

    private func setupControls() {
        touchControls = TouchControlManager()
        cameraManager.cameraNode.addChild(touchControls)
    }

    // MARK: - Game Loop

    override func update(_ currentTime: TimeInterval) {
        if let skView = view,
           (skView.bounds.size != lastLayoutViewSize || skView.safeAreaInsets != lastLayoutSafeInsets) {
            updateLayout(for: skView)
        }
        guard !isLevelComplete && !isPaused2 else { return }

        let deltaTime: TimeInterval
        if lastUpdateTime == 0 {
            deltaTime = 1.0 / 60.0
        } else {
            // Clamp deltaTime to avoid spikes when returning from pause or background
            deltaTime = Swift.min(Swift.max(currentTime - lastUpdateTime, 0), 1.0 / 20.0)
        }
        lastUpdateTime = currentTime

        // Player input (touch + hardware keyboard)
        if !isRespawning {
            let input = touchControls.inputState
            let moveDir = abs(input.horizontalDirection) > 0.05 ? input.horizontalDirection : keyboardHorizontalDirection()
            player.applyMovement(direction: moveDir)

            let jumpHeld = input.jumpPressed || isKeyboardJumpHeld()
            let jumpJustPressed = input.jumpJustPressed || keyboardJumpJustPressed
            if jumpHeld {
                player.jump(isJustPressed: jumpJustPressed)
            }
        }
        keyboardJumpJustPressed = false

        // One-way platform pass-through: let player jump UP through platforms and land solidly on top
        updateOneWayPlatforms()

        // Updates
        player.update(deltaTime: deltaTime)
        robot.update(deltaTime: deltaTime)

        for dino in dinosaurs where dino.isAlive {
            dino.update(deltaTime: deltaTime)
        }

        // Market Gold Magnet: pull nearby uncollected coins toward player
        if GameManager.shared.activeGoldMagnet {
            updateGoldMagnet(deltaTime: deltaTime)
        }

        // Market Robot Attack: automatically zap nearby dinosaurs
        if GameManager.shared.activeRobotAttack {
            robot.tryAttack(dinosaurs: dinosaurs, in: self) { [weak self] defeatedDino in
                guard let self = self else { return }
                self.awardGold(defeatedDino.rewardPoints)
                AudioManager.shared.playEnemyDefeatSound(on: self)
            }
        }

        cameraManager.update(playerPosition: player.position, deltaTime: deltaTime)
        parallaxBackground.update(cameraX: cameraManager.cameraNode.position.x - size.width / 2)

        // Update checkpoint
        updateCheckpoint()

        // HUD updates
        hud.updateGold(GameManager.shared.levelGold)
        hud.updateLives(player.health.lives)
        hud.showGoldRequirement(current: GameManager.shared.levelGold, required: levelData.minimumGold)

        // Progress
        let progress = player.position.x / levelComponents.levelWidth
        hud.updateProgress(progress)

        // Check if player fell off the world
        if !isRespawning && player.position.y < -200 {
            handlePitFall()
        }

        touchControls.postUpdate()
    }

    private func updateOneWayPlatforms() {
        let playerFeetY = player.position.y
        let playerVelY = player.physicsBody?.velocity.dy ?? 0

        for platform in platforms {
            // Physics box is centered at y + 8 with height 18 -> top surface is at y + 17
            let platformTopY = platform.position.y + 17
            // Only make platform solid when player's feet are above its top and descending (or standing)
            let isSolid = playerFeetY >= platformTopY - 10 && playerVelY <= 40
            platform.physicsBody?.categoryBitMask = isSolid ? PhysicsCategory.platform : PhysicsCategory.none
        }
    }

    private func updateGoldMagnet(deltaTime: TimeInterval) {
        let magnetRadius: CGFloat = 280
        let pullSpeed: CGFloat = 520
        let targetPoint = CGPoint(x: player.position.x, y: player.position.y + 50)

        for coin in coins where !coin.isCollected {
            let dx = targetPoint.x - coin.position.x
            let dy = targetPoint.y - coin.position.y
            let dist = CGFloat((Double(dx) * Double(dx) + Double(dy) * Double(dy)).squareRoot())
            if dist > 1 && dist < magnetRadius {
                let step = Swift.min(dist, pullSpeed * CGFloat(deltaTime))
                coin.position.x += (dx / dist) * step
                coin.position.y += (dy / dist) * step
            }
        }
    }

    // MARK: - Physics Contact

    func didBegin(_ contact: SKPhysicsContact) {
        let (bodyA, bodyB) = sortBodies(contact)

        // Player + Coin
        if bodyA.categoryBitMask == PhysicsCategory.player && bodyB.categoryBitMask == PhysicsCategory.coin {
            if let coin = bodyB.node?.parent as? Coin ?? bodyB.node as? Coin, !coin.isCollected {
                let coinPos = coin.position
                coin.collect()
                let gained = GameManager.shared.activeDoubleCoins ? Constants.coinValue * 2 : Constants.coinValue
                awardGold(Constants.coinValue)
                NodeFactory.spawnCoinBurst(at: coinPos, in: self)
                NodeFactory.spawnFloatingText("+\(gained)", at: CGPoint(x: coinPos.x, y: coinPos.y + 18), color: ColorPalette.goldColor, in: self)
                AudioManager.shared.playCoinSound(on: self)
            }
            return
        }

        // Player + Enemy
        if bodyA.categoryBitMask == PhysicsCategory.player && bodyB.categoryBitMask == PhysicsCategory.enemy {
            if let dino = findDinosaur(from: bodyB.node), dino.isAlive {
                if dino.isStompedBy(player: player) {
                    // Player stomped the dinosaur
                    let impactPos = CGPoint(x: dino.position.x, y: dino.position.y + dino.effectiveBodySize.height * 0.6)
                    player.physicsBody?.velocity.dy = Constants.playerJumpImpulse * 0.65
                    NodeFactory.spawnStompBurst(at: impactPos, in: self)
                    shakeCamera(intensity: dino.isBoss ? 10 : 6)
                    if dino.takeHit() {
                        let bonus = GameManager.shared.activeDoubleCoins ? dino.rewardPoints * 2 : dino.rewardPoints
                        awardGold(dino.rewardPoints)
                        NodeFactory.spawnFloatingText("+\(bonus) 🪙", at: CGPoint(x: impactPos.x, y: impactPos.y + 24), color: ColorPalette.goldColor, in: self)
                    } else {
                        NodeFactory.spawnFloatingText("BOOM!", at: CGPoint(x: impactPos.x, y: impactPos.y + 24), color: .orange, in: self)
                    }
                    AudioManager.shared.playEnemyDefeatSound(on: self)
                } else {
                    // Player takes damage
                    if player.takeDamage() {
                        shakeCamera(intensity: 12)
                        player.syncLivesToManager()
                        hud.updateLives(player.health.lives)
                        if !player.health.isAlive {
                            triggerGameOver()
                        }
                    }
                }
            }
            return
        }

        // Player + PowerUp
        if bodyA.categoryBitMask == PhysicsCategory.player && bodyB.categoryBitMask == PhysicsCategory.powerUp {
            if let powerUp = bodyB.node?.parent as? PowerUp ?? bodyB.node as? PowerUp, !powerUp.isCollected {
                let pPos = powerUp.position
                powerUp.collect(player: player)
                NodeFactory.spawnCoinBurst(at: pPos, in: self)
                hud.updateLives(player.health.lives)
                switch powerUp.type {
                case .extraLife:
                    hud.showExtraLifeAnimation()
                case .shield:
                    NodeFactory.spawnFloatingText("KALKAN!", at: CGPoint(x: pPos.x, y: pPos.y + 24), color: ColorPalette.robotAccent, in: self)
                case .speedBoost:
                    NodeFactory.spawnFloatingText("HIZ ARTIŞI!", at: CGPoint(x: pPos.x, y: pPos.y + 24), color: ColorPalette.goldColor, in: self)
                }
            }
            return
        }

        // Player + Boundary (death pit)
        if bodyA.categoryBitMask == PhysicsCategory.player && bodyB.categoryBitMask == PhysicsCategory.boundary {
            handlePitFall()
            return
        }

        // Player + End Flag
        if bodyA.categoryBitMask == PhysicsCategory.player && bodyB.categoryBitMask == PhysicsCategory.endFlag {
            handleLevelComplete()
            return
        }

        // Player + Ground / Platform (only count as grounded when landing from above)
        if bodyA.categoryBitMask == PhysicsCategory.player &&
           (bodyB.categoryBitMask == PhysicsCategory.ground || bodyB.categoryBitMask == PhysicsCategory.platform),
           let surfaceNode = bodyB.node {
            let surfaceTopY: CGFloat = bodyB.categoryBitMask == PhysicsCategory.platform
                ? surfaceNode.position.y + 17
                : surfaceNode.position.y + (surfaceNode.frame.height / 2)
            if player.position.y >= surfaceTopY - 14 && (player.physicsBody?.velocity.dy ?? 0) <= 80 {
                player.beginGroundContact(with: surfaceNode)
            }
        }
    }

    func didEnd(_ contact: SKPhysicsContact) {
        let (bodyA, bodyB) = sortBodies(contact)

        if bodyA.categoryBitMask == PhysicsCategory.player &&
           (bodyB.categoryBitMask == PhysicsCategory.ground || bodyB.categoryBitMask == PhysicsCategory.platform),
           let surfaceNode = bodyB.node {
            player.endGroundContact(with: surfaceNode)
        }
    }

    private func sortBodies(_ contact: SKPhysicsContact) -> (SKPhysicsBody, SKPhysicsBody) {
        if contact.bodyA.categoryBitMask < contact.bodyB.categoryBitMask {
            return (contact.bodyA, contact.bodyB)
        }
        return (contact.bodyB, contact.bodyA)
    }

    private func findDinosaur(from node: SKNode?) -> Dinosaur? {
        var current = node
        while let n = current {
            if let dino = n as? Dinosaur { return dino }
            current = n.parent
        }
        return nil
    }

    // MARK: - Game Events

    private func awardGold(_ amount: Int) {
        let gainedExtraLife = GameManager.shared.collectGold(amount)
        if gainedExtraLife {
            // Keep PlayerCharacter health in sync with GameManager so next frame doesn't overwrite it
            player.health.setLives(GameManager.shared.lives)
            hud.showExtraLifeAnimation()
            hud.updateLives(player.health.lives)
            AudioManager.shared.playPowerUpSound(on: self)
        }
    }

    private func updateCheckpoint() {
        for (index, cpX) in checkpointPositions.enumerated() {
            if player.position.x >= cpX && cpX > lastCheckpointX {
                lastCheckpointX = cpX
                // Visual feedback - change checkpoint flag color
                if let cpFlag = childNode(withName: "//checkpoint_\(index + 1)") {
                    cpFlag.children.forEach { child in
                        if let sprite = child as? SKSpriteNode, sprite.size.width == 28 {
                            sprite.color = .green
                        }
                    }
                }
                // Show checkpoint notification
                let notify = SKLabelNode(text: "✓ Checkpoint!")
                notify.fontName = Constants.fontName
                notify.fontSize = 22
                notify.fontColor = SKColor(red: 0.2, green: 0.8, blue: 1.0, alpha: 1)
                notify.position = CGPoint(x: 0, y: 50)
                notify.zPosition = Constants.ZPosition.overlay
                cameraManager.cameraNode.addChild(notify)
                notify.run(SKAction.sequence([
                    SKAction.group([
                        SKAction.moveBy(x: 0, y: 40, duration: 1.0),
                        SKAction.fadeOut(withDuration: 1.0)
                    ]),
                    SKAction.removeFromParent()
                ]))
            }
        }
    }

    private func handlePitFall() {
        guard !isLevelComplete && !isRespawning else { return }
        isRespawning = true

        AudioManager.shared.playHurtSound(on: self)

        if GameManager.shared.loseLife() {
            // Respawn at last safe checkpoint
            player.physicsBody?.velocity = .zero
            player.physicsBody?.isDynamic = false
            player.resetGroundState()
            player.position = CGPoint(x: lastCheckpointX, y: Constants.groundHeight + 60)
            player.health.setLives(GameManager.shared.lives)
            player.health.grantInvincibility(duration: Constants.invincibilityDuration)
            hud.updateLives(GameManager.shared.lives)

            // Re-enable physics after a brief delay
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
                guard let self = self else { return }
                self.player.physicsBody?.isDynamic = true
                self.isRespawning = false
            }
        } else {
            player.health.setLives(0)
            hud.updateLives(0)
            triggerGameOver()
        }
    }

    private func triggerGameOver() {
        guard !isLevelComplete else { return }
        isLevelComplete = true
        GameManager.shared.saveProgress()
        AudioManager.shared.playGameOverSound(on: self)
        let gameOverScene = GameOverScene(size: size)
        transitionTo(gameOverScene)
    }

    private func handleLevelComplete() {
        guard !isLevelComplete else { return }

        // Check minimum gold requirement
        if GameManager.shared.levelGold < levelData.minimumGold {
            // Avoid stacking duplicate warnings
            if cameraManager.cameraNode.childNode(withName: "goldWarning") == nil {
                let warning = SKLabelNode(text: "Yeterli altın toplanmadı! (\(GameManager.shared.levelGold)/\(levelData.minimumGold))")
                warning.name = "goldWarning"
                warning.fontName = Constants.fontName
                warning.fontSize = 20
                warning.fontColor = .red
                warning.position = CGPoint(x: 0, y: 0)
                warning.zPosition = Constants.ZPosition.overlay
                cameraManager.cameraNode.addChild(warning)

                let fadeAction = SKAction.sequence([
                    SKAction.wait(forDuration: 2.0),
                    SKAction.fadeOut(withDuration: 0.5),
                    SKAction.removeFromParent()
                ])
                warning.run(fadeAction)
            }
            return
        }

        isLevelComplete = true
        AudioManager.shared.playLevelCompleteSound(on: self)
        player.syncLivesToManager()
        GameManager.shared.completeCurrentLevel()

        let completeScene = LevelCompleteScene(size: size,
                                               goldCollected: GameManager.shared.levelGold,
                                               minimumGold: levelData.minimumGold,
                                               totalCoins: levelData.totalCoins)
        transitionTo(completeScene, duration: 1.0)
    }

    // MARK: - Touch Handling (multitouch)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let location = touch.location(in: cameraManager.cameraNode)
            let touchedNodes = cameraManager.cameraNode.nodes(at: location)

            // Check UI buttons first
            var handledByUI = false
            for node in touchedNodes {
                if node.name == "pauseButton" {
                    AudioManager.shared.playButtonSound(on: self)
                    togglePause()
                    handledByUI = true
                    break
                }
                if isPaused2 && (node.name == "resumeButton" || (node.name ?? "").hasPrefix("Devam")) {
                    AudioManager.shared.playButtonSound(on: self)
                    togglePause()
                    handledByUI = true
                    break
                }
                if isPaused2 && (node.name == "quitButton" || (node.name ?? "").hasPrefix("Çık")) {
                    AudioManager.shared.playButtonSound(on: self)
                    let menuScene = MainMenuScene(size: size)
                    transitionTo(menuScene)
                    handledByUI = true
                    break
                }
            }

            // Do not forward touches to movement controls while paused
            if !handledByUI && !isPaused2 {
                touchControls.handleTouchBegan(touch, in: cameraManager.cameraNode)
            }
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard !isPaused2 else { return }
        for touch in touches {
            touchControls.handleTouchMoved(touch, in: cameraManager.cameraNode)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            touchControls.handleTouchEnded(touch)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            touchControls.handleTouchEnded(touch)
        }
    }

    // MARK: - Keyboard Handling (Simulator & iPad Keyboard)

    func handleKeyDown(_ keyCode: UIKeyboardHIDUsage) -> Bool {
        switch keyCode {
        case .keyboardEscape, .keyboardP:
            if !isLevelComplete {
                AudioManager.shared.playButtonSound(on: self)
                togglePause()
            }
            return true
        case .keyboardLeftArrow, .keyboardRightArrow, .keyboardA, .keyboardD:
            pressedKeys.insert(keyCode)
            return true
        case .keyboardUpArrow, .keyboardW, .keyboardSpacebar:
            if !pressedKeys.contains(keyCode) {
                keyboardJumpJustPressed = true
            }
            pressedKeys.insert(keyCode)
            return true
        default:
            return false
        }
    }

    func handleKeyUp(_ keyCode: UIKeyboardHIDUsage) -> Bool {
        switch keyCode {
        case .keyboardLeftArrow, .keyboardRightArrow, .keyboardA, .keyboardD,
             .keyboardUpArrow, .keyboardW, .keyboardSpacebar:
            pressedKeys.remove(keyCode)
            return true
        default:
            return false
        }
    }

    func resetKeyboardInput() {
        pressedKeys.removeAll()
        keyboardJumpJustPressed = false
    }

    private func keyboardHorizontalDirection() -> CGFloat {
        let left = pressedKeys.contains(.keyboardLeftArrow) || pressedKeys.contains(.keyboardA)
        let right = pressedKeys.contains(.keyboardRightArrow) || pressedKeys.contains(.keyboardD)
        if left && !right { return -1 }
        if right && !left { return 1 }
        return 0
    }

    private func isKeyboardJumpHeld() -> Bool {
        return pressedKeys.contains(.keyboardSpacebar)
            || pressedKeys.contains(.keyboardUpArrow)
            || pressedKeys.contains(.keyboardW)
    }

    private func togglePause() {
        isPaused2 = !isPaused2
        physicsWorld.speed = isPaused2 ? 0 : 1

        if isPaused2 {
            touchControls.resetTouches()
            resetKeyboardInput()
            showPauseOverlay()
        } else {
            lastUpdateTime = 0
            cameraManager.cameraNode.childNode(withName: "pauseOverlay")?.removeFromParent()
        }
    }

    private func shakeCamera(intensity: CGFloat) {
        let shake = SKAction.sequence([
            SKAction.moveBy(x: intensity, y: intensity * 0.5, duration: 0.03),
            SKAction.moveBy(x: -intensity * 2, y: -intensity, duration: 0.04),
            SKAction.moveBy(x: intensity * 1.5, y: intensity * 0.5, duration: 0.04),
            SKAction.moveBy(x: -intensity * 0.5, y: 0, duration: 0.03)
        ])
        cameraManager.cameraNode.run(shake)
    }

    private func showPauseOverlay() {
        let overlay = SKNode()
        overlay.name = "pauseOverlay"
        overlay.zPosition = Constants.ZPosition.overlay

        let dim = SKSpriteNode(color: SKColor(white: 0, alpha: 0.48), size: CGSize(width: size.width * 2, height: size.height * 2))
        overlay.addChild(dim)

        let cardGroup = SKNode()
        cardGroup.name = "pauseCardGroup"
        let layout = ViewportLayout.compute(for: view, sceneSize: size, scaleMode: scaleMode)
        cardGroup.setScale(Swift.min(1.0, layout.safeWidth / 460.0))
        overlay.addChild(cardGroup)

        let bg = NodeFactory.makeGlassCard(size: CGSize(width: 420, height: 310), accentColor: ColorPalette.goldColor, cornerRadius: 24)
        cardGroup.addChild(bg)

        let title = NodeFactory.makeTitleLabel(text: "DURAKLADI", fontSize: 32, color: ColorPalette.goldColor)
        title.position = CGPoint(x: 0, y: 92)
        cardGroup.addChild(title)

        let resumeButton = NodeFactory.makeButton(text: "Devam Et", size: CGSize(width: 220, height: 52), style: .primary)
        resumeButton.position = CGPoint(x: 0, y: 8)
        resumeButton.name = "resumeButton"
        cardGroup.addChild(resumeButton)

        let quitButton = NodeFactory.makeButton(text: "Çık", size: CGSize(width: 220, height: 52), style: .danger)
        quitButton.position = CGPoint(x: 0, y: -68)
        quitButton.name = "quitButton"
        cardGroup.addChild(quitButton)

        cameraManager.cameraNode.addChild(overlay)
    }
}
