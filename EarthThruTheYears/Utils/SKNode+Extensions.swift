import SpriteKit

extension SKNode {
    func addGlow(radius: CGFloat = 30, color: SKColor = .white) {
        let glow = SKEffectNode()
        glow.shouldRasterize = true
        let sprite = SKSpriteNode(color: color, size: CGSize(width: radius * 2, height: radius * 2))
        sprite.alpha = 0.3
        glow.addChild(sprite)
        glow.filter = CIFilter(name: "CIGaussianBlur", parameters: ["inputRadius": radius])
        addChild(glow)
    }
}

extension SKSpriteNode {
    static func makeRect(color: SKColor, size: CGSize) -> SKSpriteNode {
        let node = SKSpriteNode(color: color, size: size)
        return node
    }
}

extension SKScene {
    func transitionTo(_ scene: SKScene, duration: TimeInterval = 0.5) {
        if scene is GameScene {
            if let skView = view {
                scene.size = ViewportLayout.sceneSize(for: skView)
            }
            scene.scaleMode = .aspectFit
        } else {
            scene.size = Constants.sceneSize
            scene.scaleMode = .aspectFill
        }
        let transition = SKTransition.fade(withDuration: duration)
        view?.presentScene(scene, transition: transition)
    }

    /// Wraps all non-backdrop children into a centered responsive container and scales it to fit any device/orientation.
    func setupResponsiveMenuRoot(designSize: CGSize = CGSize(width: 1250, height: 690)) -> SKNode {
        if let existing = childNode(withName: "responsiveMenuRoot") {
            return existing
        }
        let menuRoot = SKNode()
        menuRoot.name = "responsiveMenuRoot"
        menuRoot.position = CGPoint(x: size.width / 2, y: size.height / 2)

        let shiftNode = SKNode()
        shiftNode.name = "responsiveShiftNode"
        shiftNode.position = CGPoint(x: -size.width / 2, y: -size.height / 2)
        menuRoot.addChild(shiftNode)

        let childrenToWrap = children.filter { $0.zPosition > -40 }
        for child in childrenToWrap {
            child.removeFromParent()
            shiftNode.addChild(child)
        }
        addChild(menuRoot)
        applyResponsiveMenuScale(to: menuRoot, designSize: designSize, in: view)
        return menuRoot
    }

    func applyResponsiveMenuScale(to menuRoot: SKNode, designSize: CGSize = CGSize(width: 1250, height: 690), in view: SKView?) {
        let layout = ViewportLayout.compute(for: view, sceneSize: size, scaleMode: scaleMode)
        let scaleX = layout.safeWidth / designSize.width
        let scaleY = layout.safeHeight / designSize.height
        let scale = Swift.min(1.0, Swift.min(scaleX, scaleY))
        menuRoot.setScale(scale)
        menuRoot.position = CGPoint(x: size.width / 2 + layout.safeCenterX,
                                    y: size.height / 2 + layout.safeCenterY)
    }
}
