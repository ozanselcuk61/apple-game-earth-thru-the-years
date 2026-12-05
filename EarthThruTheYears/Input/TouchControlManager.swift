import SpriteKit

class TouchControlManager: SKNode {

    private(set) var inputState = InputState()

    private let leftGroup = SKNode()
    private let rightGroup = SKNode()

    private let leftButton: SKShapeNode
    private let rightButton: SKShapeNode
    private let jumpButton: SKShapeNode

    private let dirButtonRadius: CGFloat = 46
    private let dirSpacing: CGFloat = 112
    private let jumpRadius: CGFloat = 54

    private var moveTouch: UITouch?
    private var jumpTouch: UITouch?

    override init() {
        leftButton = SKShapeNode(circleOfRadius: 46)
        rightButton = SKShapeNode(circleOfRadius: 46)
        jumpButton = SKShapeNode(circleOfRadius: 54)
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        zPosition = Constants.ZPosition.hud

        // Left & Right tactile directional buttons with crisp vector chevrons (no system emojis)
        styleDirectionButton(leftButton, pointingRight: false)
        leftButton.position = CGPoint(x: 0, y: 0)
        leftGroup.addChild(leftButton)

        styleDirectionButton(rightButton, pointingRight: true)
        rightButton.position = CGPoint(x: dirSpacing, y: 0)
        leftGroup.addChild(rightButton)

        addChild(leftGroup)

        // Tactile circular Jump button with crisp vector upward arrow
        styleJumpButton()
        rightGroup.addChild(jumpButton)
        addChild(rightGroup)

        // Default layout before first viewport pass
        updateLayout(ViewportLayout.compute(for: nil, sceneSize: Constants.sceneSize))
    }

    private func styleDirectionButton(_ button: SKShapeNode, pointingRight: Bool) {
        // Outer drop shadow ring
        let shadow = SKShapeNode(circleOfRadius: dirButtonRadius + 2)
        shadow.fillColor = SKColor(white: 0, alpha: 0.35)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -3)
        shadow.zPosition = -2
        button.addChild(shadow)

        // Frosted dark glass body
        button.fillColor = SKColor(red: 0.06, green: 0.11, blue: 0.16, alpha: 0.62)
        button.strokeColor = SKColor(white: 1.0, alpha: 0.45)
        button.lineWidth = 2.5

        // Subtle inner specular arc highlight
        let innerRing = SKShapeNode(circleOfRadius: dirButtonRadius - 6)
        innerRing.fillColor = SKColor(white: 1.0, alpha: 0.06)
        innerRing.strokeColor = SKColor(white: 1.0, alpha: 0.14)
        innerRing.lineWidth = 1.0
        button.addChild(innerRing)

        // Crisp custom vector chevron arrow (CGPath)
        let arrowPath = CGMutablePath()
        let dir: CGFloat = pointingRight ? 1.0 : -1.0
        arrowPath.move(to: CGPoint(x: -7 * dir, y: 15))
        arrowPath.addLine(to: CGPoint(x: 9 * dir, y: 0))
        arrowPath.addLine(to: CGPoint(x: -7 * dir, y: -15))

        let chevron = SKShapeNode(path: arrowPath)
        chevron.strokeColor = .white
        chevron.lineWidth = 5.0
        chevron.lineCap = .round
        chevron.lineJoin = .round
        chevron.fillColor = .clear
        chevron.name = "arrow"
        button.addChild(chevron)
    }

    private func styleJumpButton() {
        let shadow = SKShapeNode(circleOfRadius: jumpRadius + 2)
        shadow.fillColor = SKColor(white: 0, alpha: 0.38)
        shadow.strokeColor = .clear
        shadow.position = CGPoint(x: 0, y: -3)
        shadow.zPosition = -2
        jumpButton.addChild(shadow)

        jumpButton.fillColor = SKColor(red: 0.10, green: 0.62, blue: 0.42, alpha: 0.72)
        jumpButton.strokeColor = SKColor(red: 0.55, green: 0.98, blue: 0.80, alpha: 0.9)
        jumpButton.lineWidth = 3.0

        let innerRing = SKShapeNode(circleOfRadius: jumpRadius - 7)
        innerRing.fillColor = SKColor(white: 1.0, alpha: 0.08)
        innerRing.strokeColor = SKColor(white: 1.0, alpha: 0.18)
        innerRing.lineWidth = 1.0
        jumpButton.addChild(innerRing)

        // Crisp custom vector upward arrow (CGPath)
        let upPath = CGMutablePath()
        upPath.move(to: CGPoint(x: -14, y: 4))
        upPath.addLine(to: CGPoint(x: 0, y: 19))
        upPath.addLine(to: CGPoint(x: 14, y: 4))

        let upChevron = SKShapeNode(path: upPath)
        upChevron.strokeColor = .white
        upChevron.lineWidth = 5.0
        upChevron.lineCap = .round
        upChevron.lineJoin = .round
        upChevron.fillColor = .clear
        jumpButton.addChild(upChevron)

        let jumpLabel = SKLabelNode(text: "ZIPLA")
        jumpLabel.fontName = Constants.fontName
        jumpLabel.fontSize = 15
        jumpLabel.fontColor = .white
        jumpLabel.verticalAlignmentMode = .center
        jumpLabel.position = CGPoint(x: 0, y: -16)
        jumpButton.addChild(jumpLabel)
    }

    // MARK: - Responsive Safe-Area Positioning

    private var splitX: CGFloat = 0

    func updateLayout(_ layout: ViewportLayout) {
        splitX = layout.safeCenterX
        let ctrlScale = (layout.safeWidth / 760.0).clamped(to: 0.62...1.0)
        leftGroup.setScale(ctrlScale)
        rightGroup.setScale(ctrlScale)

        let marginX: CGFloat = 16 * ctrlScale
        let bottomY = layout.safeBottom + 64 * ctrlScale

        leftGroup.position = CGPoint(x: layout.safeLeft + dirButtonRadius * ctrlScale + marginX,
                                     y: bottomY)
        rightGroup.position = CGPoint(x: layout.safeRight - jumpRadius * ctrlScale - marginX,
                                      y: bottomY + 6 * ctrlScale)
    }

    // MARK: - Touch Handling (supports sliding thumb cleanly between Left & Right)

    func handleTouchBegan(_ touch: UITouch, in node: SKNode) {
        let location = touch.location(in: self)

        if location.x < splitX && moveTouch == nil {
            moveTouch = touch
            updateDirectionFromTouch(touch)
        } else if location.x >= splitX && jumpTouch == nil {
            jumpTouch = touch
            inputState.jumpPressed = true
            inputState.jumpJustPressed = true
            setJumpVisual(pressed: true)
        }
    }

    func handleTouchMoved(_ touch: UITouch, in node: SKNode) {
        if touch === moveTouch {
            updateDirectionFromTouch(touch)
        }
    }

    func handleTouchEnded(_ touch: UITouch) {
        if touch === moveTouch {
            moveTouch = nil
            inputState.horizontalDirection = 0
            setDirectionVisuals(direction: 0)
        }
        if touch === jumpTouch {
            jumpTouch = nil
            inputState.jumpPressed = false
            setJumpVisual(pressed: false)
        }
    }

    func resetTouches() {
        moveTouch = nil
        jumpTouch = nil
        inputState.reset()
        setDirectionVisuals(direction: 0)
        setJumpVisual(pressed: false)
    }

    private func updateDirectionFromTouch(_ touch: UITouch) {
        let local = touch.location(in: leftGroup)
        let midpoint = dirSpacing / 2.0

        if local.x < midpoint - 6 {
            inputState.horizontalDirection = -1.0
            setDirectionVisuals(direction: -1)
        } else if local.x > midpoint + 6 {
            inputState.horizontalDirection = 1.0
            setDirectionVisuals(direction: 1)
        } else {
            // Very narrow deadzone right between the two buttons
            let dir: CGFloat = local.x < midpoint ? -1.0 : 1.0
            inputState.horizontalDirection = dir
            setDirectionVisuals(direction: dir)
        }
    }

    private func setDirectionVisuals(direction: CGFloat) {
        let normalFill = SKColor(red: 0.06, green: 0.11, blue: 0.16, alpha: 0.62)
        let activeFill = SKColor(red: 0.16, green: 0.56, blue: 0.85, alpha: 0.82)
        let normalStroke = SKColor(white: 1.0, alpha: 0.45)
        let activeStroke = ColorPalette.goldColor

        let leftActive = direction < -0.1
        let rightActive = direction > 0.1

        leftButton.fillColor = leftActive ? activeFill : normalFill
        leftButton.strokeColor = leftActive ? activeStroke : normalStroke
        leftButton.setScale(leftActive ? 0.90 : 1.0)

        rightButton.fillColor = rightActive ? activeFill : normalFill
        rightButton.strokeColor = rightActive ? activeStroke : normalStroke
        rightButton.setScale(rightActive ? 0.90 : 1.0)
    }

    private func setJumpVisual(pressed: Bool) {
        jumpButton.fillColor = pressed
            ? SKColor(red: 0.22, green: 0.86, blue: 0.58, alpha: 0.92)
            : SKColor(red: 0.10, green: 0.62, blue: 0.42, alpha: 0.72)
        jumpButton.setScale(pressed ? 0.90 : 1.0)
    }

    func postUpdate() {
        inputState.jumpJustPressed = false
    }
}
