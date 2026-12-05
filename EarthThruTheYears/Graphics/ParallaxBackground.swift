import SpriteKit

class ParallaxBackground {

    private struct WrappingLayer {
        let nodeA: SKNode
        let nodeB: SKNode
        var tileWidth: CGFloat
        let speed: CGFloat
    }

    private var wrappingLayers: [WrappingLayer] = []
    private var skySprites: [SKSpriteNode] = []
    private var sceneSize: CGSize

    init(scene: SKScene, era: Era) {
        self.sceneSize = scene.size
        let colors = ColorPalette.colors(for: era)
        setupLayers(scene: scene, colors: colors, era: era)
    }

    private func setupLayers(scene: SKScene, colors: EraColors, era: Era) {
        // Layer 1: Seamless mirror-tiled HD panoramic era backdrop (32:9 aspect ratio)
        let bgName: String
        switch era {
        case .triassic: bgName = "bg_triassic"
        case .jurassic: bgName = "bg_jurassic"
        case .cretaceous: bgName = "bg_cretaceous"
        }

        let panoWidth = Swift.max(sceneSize.width * 2.0, sceneSize.height * (32.0 / 9.0))
        let skyA = makeBackgroundSprite(named: bgName, width: panoWidth, height: sceneSize.height, fallbackColor: colors.skyBottom)
        let skyB = makeBackgroundSprite(named: bgName, width: panoWidth, height: sceneSize.height, fallbackColor: colors.skyBottom)
        skyA.zPosition = Constants.ZPosition.background
        skyB.zPosition = Constants.ZPosition.background
        scene.addChild(skyA)
        scene.addChild(skyB)
        skySprites = [skyA, skyB]
        wrappingLayers.append(WrappingLayer(nodeA: skyA, nodeB: skyB, tileWidth: panoWidth, speed: 0.20))

        // Layer 2: Animated era-specific ambient particles (pollen, fireflies, volcanic embers)
        let atmoWidth = Swift.max(sceneSize.width, 1334.0)
        let atmoA = createAtmosphereLayer(era: era, width: atmoWidth)
        let atmoB = createAtmosphereLayer(era: era, width: atmoWidth)
        atmoA.zPosition = Constants.ZPosition.backgroundLayer3
        atmoB.zPosition = Constants.ZPosition.backgroundLayer3
        scene.addChild(atmoA)
        scene.addChild(atmoB)
        wrappingLayers.append(WrappingLayer(nodeA: atmoA, nodeB: atmoB, tileWidth: atmoWidth, speed: 0.42))
    }

    func updateSceneSize(_ newSize: CGSize) {
        self.sceneSize = newSize
        let panoWidth = Swift.max(newSize.width * 2.0, newSize.height * (32.0 / 9.0))
        for sprite in skySprites {
            sprite.size = CGSize(width: panoWidth + 2, height: newSize.height)
        }
        if !wrappingLayers.isEmpty {
            wrappingLayers[0].tileWidth = panoWidth
        }
    }

    private func makeBackgroundSprite(named name: String, width: CGFloat, height: CGFloat, fallbackColor: SKColor) -> SKSpriteNode {
        let texture = NodeFactory.hdTexture(named: name)
        let sprite = SKSpriteNode(texture: texture)
        sprite.size = CGSize(width: width + 2, height: height)
        sprite.anchorPoint = CGPoint(x: 0, y: 0)
        sprite.position = .zero
        if texture.size() == .zero {
            sprite.color = fallbackColor
            sprite.colorBlendFactor = 1.0
        }
        return sprite
    }

    private func createAtmosphereLayer(era: Era, width: CGFloat) -> SKNode {
        let node = SKNode()

        switch era {
        case .triassic:
            // Warm sunlit dust motes floating lazily
            for i in 0..<14 {
                let mote = SKShapeNode(circleOfRadius: CGFloat(3 + (i % 3) * 2))
                mote.fillColor = SKColor(red: 1.0, green: 0.92, blue: 0.65, alpha: 0.45)
                mote.strokeColor = .clear
                mote.position = CGPoint(x: CGFloat(i) * (width / 14.0) + 40,
                                        y: CGFloat(180 + (i * 89) % 440))
                let drift = SKAction.sequence([
                    SKAction.moveBy(x: 18, y: 14, duration: 2.4 + Double(i % 3) * 0.5),
                    SKAction.moveBy(x: -18, y: -14, duration: 2.4 + Double(i % 3) * 0.5)
                ])
                drift.timingMode = .easeInEaseOut
                mote.run(SKAction.repeatForever(drift))
                node.addChild(mote)
            }
        case .jurassic:
            // Glowing jungle fireflies pulsing gently
            for i in 0..<16 {
                let firefly = SKShapeNode(circleOfRadius: CGFloat(3 + (i % 2) * 2))
                firefly.fillColor = SKColor(red: 0.72, green: 1.0, blue: 0.42, alpha: 0.75)
                firefly.glowWidth = 4
                firefly.strokeColor = .clear
                firefly.position = CGPoint(x: CGFloat(i) * (width / 16.0) + 30,
                                           y: CGFloat(170 + (i * 73) % 420))
                let float = SKAction.sequence([
                    SKAction.group([
                        SKAction.moveBy(x: 12, y: 20, duration: 1.8 + Double(i % 4) * 0.4),
                        SKAction.fadeAlpha(to: 0.25, duration: 1.8 + Double(i % 4) * 0.4)
                    ]),
                    SKAction.group([
                        SKAction.moveBy(x: -12, y: -20, duration: 1.8 + Double(i % 4) * 0.4),
                        SKAction.fadeAlpha(to: 0.85, duration: 1.8 + Double(i % 4) * 0.4)
                    ])
                ])
                firefly.run(SKAction.repeatForever(float))
                node.addChild(firefly)
            }
        case .cretaceous:
            // Rising glowing volcanic embers
            for i in 0..<18 {
                let ember = SKShapeNode(circleOfRadius: CGFloat(2.5 + Double(i % 3) * 1.2))
                ember.fillColor = i % 2 == 0
                    ? SKColor(red: 1.0, green: 0.52, blue: 0.12, alpha: 0.85)
                    : SKColor(red: 1.0, green: 0.82, blue: 0.25, alpha: 0.80)
                ember.glowWidth = 3
                ember.strokeColor = .clear
                let startY = CGFloat(140 + (i * 67) % 360)
                ember.position = CGPoint(x: CGFloat(i) * (width / 18.0) + 20, y: startY)
                let rise = SKAction.sequence([
                    SKAction.group([
                        SKAction.moveBy(x: 24, y: 120, duration: 2.2 + Double(i % 3) * 0.6),
                        SKAction.fadeOut(withDuration: 2.2 + Double(i % 3) * 0.6)
                    ]),
                    SKAction.moveBy(x: -24, y: -120, duration: 0),
                    SKAction.fadeIn(withDuration: 0.2)
                ])
                ember.run(SKAction.repeatForever(rise))
                node.addChild(ember)
            }
        }

        return node
    }

    func update(cameraX: CGFloat) {
        let leftEdge = cameraX
        for layer in wrappingLayers {
            var scrollOffset = (leftEdge * layer.speed).truncatingRemainder(dividingBy: layer.tileWidth)
            if scrollOffset < 0 {
                scrollOffset += layer.tileWidth
            }
            layer.nodeA.position.x = leftEdge - scrollOffset
            layer.nodeB.position.x = leftEdge - scrollOffset + layer.tileWidth
        }
    }
}
