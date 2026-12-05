import SpriteKit

enum Constants {
    // Scene size (iPhone landscape base, aspect-fill scales for iPad)
    static let sceneSize = CGSize(width: 1334, height: 750)

    // Physics
    static let gravity: CGFloat = -16.0
    static let playerMoveSpeed: CGFloat = 400.0
    static let playerJumpImpulse: CGFloat = 980.0
    static let maxPlayerVelocityY: CGFloat = 1200.0

    // Gameplay
    static let startingLives = 3
    static let goldForExtraLife = 100
    static let invincibilityDuration: TimeInterval = 2.0

    // Camera
    static let cameraLerpFactor: CGFloat = 0.1

    // Tile sizes
    static let tileSize: CGFloat = 50.0
    static let groundHeight: CGFloat = 120.0

    // Coin
    static let coinSize: CGFloat = 30.0
    static let coinValue = 1

    // Z-positions (layering)
    enum ZPosition {
        static let background: CGFloat = -100
        static let backgroundLayer1: CGFloat = -90
        static let backgroundLayer2: CGFloat = -80
        static let backgroundLayer3: CGFloat = -70
        static let ground: CGFloat = 0
        static let decoration: CGFloat = 5
        static let coin: CGFloat = 10
        static let powerUp: CGFloat = 10
        static let enemy: CGFloat = 15
        static let player: CGFloat = 20
        static let robot: CGFloat = 19
        static let foreground: CGFloat = 50
        static let hud: CGFloat = 100
        static let overlay: CGFloat = 200
    }

    // Font
    static let fontName = "AvenirNext-Bold"
    static let fontNameRegular = "AvenirNext-Regular"
}

/// Computes exact scene dimensions and safe-area bounds so nothing is ever cropped on any iPhone/iPad or orientation.
@MainActor
struct ViewportLayout {
    let visibleWidth: CGFloat
    let visibleHeight: CGFloat
    let safeLeft: CGFloat
    let safeRight: CGFloat
    let safeTop: CGFloat
    let safeBottom: CGFloat

    var safeWidth: CGFloat { Swift.max(100, safeRight - safeLeft) }
    var safeHeight: CGFloat { Swift.max(100, safeTop - safeBottom) }
    var safeCenterX: CGFloat { (safeLeft + safeRight) / 2 }
    var safeCenterY: CGFloat { (safeTop + safeBottom) / 2 }

    /// Returns a logical scene size matching the view's exact aspect ratio (zero cropping with .aspectFit).
    static func sceneSize(for view: SKView?) -> CGSize {
        guard let view = view, view.bounds.width > 0, view.bounds.height > 0 else {
            return Constants.sceneSize
        }
        let aspect = view.bounds.width / view.bounds.height
        if aspect >= 1.0 {
            return CGSize(width: 750.0 * aspect, height: 750.0)
        } else {
            return CGSize(width: 700.0, height: 700.0 / aspect)
        }
    }

    static func compute(for view: SKView?, sceneSize: CGSize, scaleMode: SKSceneScaleMode = .aspectFit) -> ViewportLayout {
        guard let view = view, view.bounds.width > 0, view.bounds.height > 0 else {
            return ViewportLayout(
                visibleWidth: sceneSize.width,
                visibleHeight: sceneSize.height,
                safeLeft: -sceneSize.width / 2 + 20,
                safeRight: sceneSize.width / 2 - 20,
                safeTop: sceneSize.height / 2 - 20,
                safeBottom: -sceneSize.height / 2 + 20
            )
        }

        let vw = view.bounds.width
        let vh = view.bounds.height
        let scale: CGFloat
        if scaleMode == .aspectFill {
            scale = Swift.max(vw / sceneSize.width, vh / sceneSize.height)
        } else {
            scale = Swift.min(vw / sceneSize.width, vh / sceneSize.height)
        }

        let insets = view.safeAreaInsets
        let pad: CGFloat = 20

        // Map UIKit safe-area edges into camera-centered scene coordinates and clamp inside scene bounds
        let rawLeft = (insets.left - vw / 2) / scale
        let rawRight = (vw / 2 - insets.right) / scale
        let rawTop = (vh / 2 - insets.top) / scale
        let rawBottom = (insets.bottom - vh / 2) / scale

        let halfW = sceneSize.width / 2
        let halfH = sceneSize.height / 2

        let visW = Swift.min(sceneSize.width, vw / scale)
        let visH = Swift.min(sceneSize.height, vh / scale)

        let left = Swift.max(-halfW, rawLeft) + pad
        let right = Swift.min(halfW, rawRight) - pad
        let top = Swift.min(halfH, rawTop) - pad
        let bottom = Swift.max(-halfH, rawBottom) + pad

        return ViewportLayout(
            visibleWidth: visW,
            visibleHeight: visH,
            safeLeft: left,
            safeRight: right,
            safeTop: top,
            safeBottom: bottom
        )
    }
}

@MainActor
protocol ResponsiveScene: AnyObject {
    func updateLayout(for view: SKView)
}
