import Foundation
import SpriteKit

class CameraManager {
    let cameraNode: SKCameraNode
    private var levelWidth: CGFloat = 0
    private var sceneSize: CGSize

    init(scene: SKScene, levelWidth: CGFloat) {
        self.cameraNode = SKCameraNode()
        self.levelWidth = levelWidth
        self.sceneSize = scene.size
        scene.addChild(cameraNode)
        scene.camera = cameraNode

        // Start camera at the left edge
        cameraNode.position = CGPoint(x: sceneSize.width / 2, y: sceneSize.height / 2)
    }

    func updateSceneSize(_ newSize: CGSize) {
        self.sceneSize = newSize
        cameraNode.position.y = newSize.height / 2
    }

    func update(playerPosition: CGPoint, deltaTime: TimeInterval = 1.0 / 60.0) {
        let targetX = playerPosition.x
        let minX = sceneSize.width / 2
        let maxX = Swift.max(levelWidth - sceneSize.width / 2, minX)
        let clampedX = targetX.clamped(to: minX...maxX)

        let currentX = cameraNode.position.x
        let smoothFactor = CGFloat(Swift.min(1.0, Swift.max(0.01, Double(Constants.cameraLerpFactor) * deltaTime * 60.0)))
        let newX = CGFloat.lerp(from: currentX, to: clampedX, t: smoothFactor)
        cameraNode.position.x = newX
        cameraNode.position.y = sceneSize.height / 2
    }

    func setLevelWidth(_ width: CGFloat) {
        self.levelWidth = width
    }
}
