import SpriteKit

enum Constants {
    // Scene size (iPhone landscape base, aspect-fill scales for iPad)
    static let sceneSize = CGSize(width: 1334, height: 750)

    // Physics
    static let gravity: CGFloat = -16.0
    static let playerMoveSpeed: CGFloat = 400.0
    static let playerJumpImpulse: CGFloat = 920.0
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

/// Computes the exact visible & safe-area bounds in scene coordinates for any iPhone/iPad aspect ratio and orientation.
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

    static func compute(for view: SKView?, sceneSize: CGSize) -> ViewportLayout {
        guard let view = view, view.bounds.width > 0, view.bounds.height > 0 else {
            return ViewportLayout(
                visibleWidth: sceneSize.width,
                visibleHeight: sceneSize.height,
                safeLeft: -sceneSize.width / 2 + 24,
                safeRight: sceneSize.width / 2 - 24,
                safeTop: sceneSize.height / 2 - 24,
                safeBottom: -sceneSize.height / 2 + 24
            )
        }

        let vw = view.bounds.width
        let vh = view.bounds.height
        let scale = Swift.max(vw / sceneSize.width, vh / sceneSize.height)
        let visW = vw / scale
        let visH = vh / scale

        let insets = view.safeAreaInsets
        let pad: CGFloat = 16
        let left = -visW / 2 + insets.left / scale + pad
        let right = visW / 2 - insets.right / scale - pad
        let top = visH / 2 - insets.top / scale - pad
        let bottom = -visH / 2 + insets.bottom / scale + pad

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
