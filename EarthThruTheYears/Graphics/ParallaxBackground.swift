import SpriteKit

class ParallaxBackground {

    private struct WrappingLayer {
        let nodeA: SKNode
        let nodeB: SKNode
        let tileWidth: CGFloat
        let speed: CGFloat
    }

    private var skyNode: SKNode?
    private var wrappingLayers: [WrappingLayer] = []
    private let sceneSize: CGSize

    init(scene: SKScene, era: Era) {
        self.sceneSize = scene.size
        let colors = ColorPalette.colors(for: era)
        setupLayers(scene: scene, colors: colors, era: era)
    }

    private func setupLayers(scene: SKScene, colors: EraColors, era: Era) {
        // Layer 1: Pixel-art sky backdrop (tiled seamlessly, slow parallax)
        let bgName: String
        switch era {
        case .triassic: bgName = "bg_triassic"
        case .jurassic: bgName = "bg_jurassic"
        case .cretaceous: bgName = "bg_cretaceous"
        }

        let tileWidth = sceneSize.width
        let skyA = makeBackgroundSprite(named: bgName, fallbackColor: colors.skyBottom)
        let skyB = makeBackgroundSprite(named: bgName, fallbackColor: colors.skyBottom)
        skyA.zPosition = Constants.ZPosition.background
        skyB.zPosition = Constants.ZPosition.background
        scene.addChild(skyA)
        scene.addChild(skyB)
        wrappingLayers.append(WrappingLayer(nodeA: skyA, nodeB: skyB, tileWidth: tileWidth, speed: 0.15))

        // Layer 2: Atmosphere particles/clouds (wrapped infinitely across any level length)
        let atmoWidth: CGFloat = sceneSize.width
        let atmoA = createAtmosphereLayer(era: era, width: atmoWidth)
        let atmoB = createAtmosphereLayer(era: era, width: atmoWidth)
        atmoA.zPosition = Constants.ZPosition.backgroundLayer3
        atmoB.zPosition = Constants.ZPosition.backgroundLayer3
        scene.addChild(atmoA)
        scene.addChild(atmoB)
        wrappingLayers.append(WrappingLayer(nodeA: atmoA, nodeB: atmoB, tileWidth: atmoWidth, speed: 0.35))
    }

    private func makeBackgroundSprite(named name: String, fallbackColor: SKColor) -> SKNode {
        let texture = NodeFactory.pixelTexture(named: name)
        let sprite = SKSpriteNode(texture: texture)
        sprite.size = CGSize(width: sceneSize.width + 2, height: sceneSize.height)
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
            for i in 0..<5 {
                let dust = SKShapeNode(circleOfRadius: CGFloat(30 + (i % 3) * 12))
                dust.fillColor = SKColor(red: 0.95, green: 0.82, blue: 0.60, alpha: 0.14)
                dust.strokeColor = .clear
                dust.position = CGPoint(x: CGFloat(i) * (width / 5.0) + 80,
                                        y: CGFloat(360 + (i * 53) % 240))
                node.addChild(dust)
            }
        case .jurassic:
            for i in 0..<4 {
                let mist = SKShapeNode(ellipseOf: CGSize(width: CGFloat(180 + (i % 2) * 80),
                                                         height: CGFloat(34 + (i % 3) * 10)))
                mist.fillColor = SKColor(white: 1, alpha: 0.10)
                mist.strokeColor = .clear
                mist.position = CGPoint(x: CGFloat(i) * (width / 4.0) + 120,
                                        y: CGFloat(320 + (i * 67) % 260))
                node.addChild(mist)
            }
        case .cretaceous:
            for i in 0..<5 {
                let smoke = SKShapeNode(circleOfRadius: CGFloat(42 + (i % 3) * 14))
                smoke.fillColor = SKColor(red: 0.28, green: 0.18, blue: 0.14, alpha: 0.18)
                smoke.strokeColor = .clear
                smoke.position = CGPoint(x: CGFloat(i) * (width / 5.0) + 90,
                                         y: CGFloat(380 + (i * 61) % 240))
                node.addChild(smoke)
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
