import Foundation
import SpriteKit

class RobotCompanion: SKNode {

    private let baseScale: CGFloat = 0.7
    private let followOffset = CGPoint(x: -55, y: 75)
    private let followSpeed: CGFloat = 0.08
    private weak var target: SKNode?
    private var attackCooldown: TimeInterval = 0
    private var bobTime: TimeInterval = 0
    private var visualNode: SKNode?

    init(target: SKNode) {
        self.target = target
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        name = "robotCompanion"
        zPosition = Constants.ZPosition.robot

        let visual = NodeFactory.makeRobot()
        visual.setScale(baseScale)
        addChild(visual)
        visualNode = visual

        // No physics collisions - the robot is a visual & attack companion
        let body = SKPhysicsBody(rectangleOf: CGSize(width: 16, height: 20), center: CGPoint(x: 0, y: 10))
        body.categoryBitMask = PhysicsCategory.robot
        body.contactTestBitMask = PhysicsCategory.none
        body.collisionBitMask = PhysicsCategory.none
        body.affectedByGravity = false
        body.allowsRotation = false
        physicsBody = body
    }

    func update(deltaTime: TimeInterval) {
        guard let target = target else { return }

        if attackCooldown > 0 {
            attackCooldown = Swift.max(0, attackCooldown - deltaTime)
        }

        let facing: CGFloat = (target.childNode(withName: "visual")?.xScale ?? 1) >= 0 ? 1 : -1
        let targetX = target.position.x + followOffset.x * facing
        let targetY = target.position.y + followOffset.y

        let smoothFactor = CGFloat(Swift.min(1.0, Swift.max(0.01, Double(followSpeed) * deltaTime * 60.0)))
        let newX = CGFloat.lerp(from: position.x, to: targetX, t: smoothFactor)
        let newY = CGFloat.lerp(from: position.y, to: targetY, t: smoothFactor)

        bobTime += deltaTime * 3.0
        let bob = CGFloat(sin(bobTime)) * 2.5

        position = CGPoint(x: newX, y: newY + bob)

        // Preserve uniform scale when flipping horizontally
        visualNode?.xScale = facing * baseScale
        visualNode?.yScale = baseScale
    }

    /// Fires a laser bolt at the closest dinosaur within range when Robot Attack booster or permanent Robot Laser upgrade is active.
    func tryAttack(dinosaurs: [Dinosaur], cooldown: TimeInterval = 1.8, in scene: SKScene, onDefeat: (Dinosaur) -> Void) {
        guard attackCooldown <= 0 else { return }

        let attackRange: CGFloat = 340
        guard let targetDino = dinosaurs.first(where: { dino in
            guard dino.isAlive else { return false }
            let dx = Double(dino.position.x - position.x)
            let dy = Double((dino.position.y + dino.effectiveBodySize.height / 2) - position.y)
            return CGFloat((dx * dx + dy * dy).squareRoot()) <= attackRange
        }) else { return }

        attackCooldown = cooldown
        AudioManager.shared.playLaserSound(on: scene)

        let startPoint = position
        let endPoint = CGPoint(x: targetDino.position.x,
                               y: targetDino.position.y + targetDino.effectiveBodySize.height / 2)

        let path = CGMutablePath()
        path.move(to: startPoint)
        path.addLine(to: endPoint)

        let beam = SKShapeNode(path: path)
        beam.strokeColor = ColorPalette.robotAccent
        beam.lineWidth = 4
        beam.glowWidth = 4
        beam.zPosition = Constants.ZPosition.foreground
        scene.addChild(beam)

        beam.run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.2),
            SKAction.removeFromParent()
        ]))

        if targetDino.takeHit() {
            onDefeat(targetDino)
        }
    }
}
