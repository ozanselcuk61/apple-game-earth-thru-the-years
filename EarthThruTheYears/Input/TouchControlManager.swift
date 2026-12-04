import SpriteKit

class TouchControlManager: SKNode {

    private(set) var inputState = InputState()

    private let dpadNode: SKNode
    private let dpadBg: SKShapeNode
    private let jumpButton: SKShapeNode
    private let dpadRadius: CGFloat = 78
    private let jumpRadius: CGFloat = 58

    private var dpadTouch: UITouch?
    private var jumpTouch: UITouch?
    private var dpadCenter: CGPoint = .zero

    override init() {
        dpadNode = SKNode()
        dpadBg = SKShapeNode(circleOfRadius: 78)
        jumpButton = SKShapeNode(circleOfRadius: 58)
        super.init()
        setup()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    private func setup() {
        zPosition = Constants.ZPosition.hud

        // Modern frosted-glass D-pad (left side)
        dpadBg.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.45)
        dpadBg.strokeColor = SKColor(white: 1.0, alpha: 0.32)
        dpadBg.lineWidth = 2.5
        dpadNode.addChild(dpadBg)

        let innerRing = SKShapeNode(circleOfRadius: 54)
        innerRing.fillColor = .clear
        innerRing.strokeColor = SKColor(white: 1.0, alpha: 0.14)
        innerRing.lineWidth = 1.5
        dpadNode.addChild(innerRing)

        let leftArrow = SKLabelNode(text: "◀")
        leftArrow.fontSize = 28
        leftArrow.fontColor = SKColor(white: 1, alpha: 0.72)
        leftArrow.verticalAlignmentMode = .center
        leftArrow.position = CGPoint(x: -44, y: 0)
        dpadNode.addChild(leftArrow)

        let rightArrow = SKLabelNode(text: "▶")
        rightArrow.fontSize = 28
        rightArrow.fontColor = SKColor(white: 1, alpha: 0.72)
        rightArrow.verticalAlignmentMode = .center
        rightArrow.position = CGPoint(x: 44, y: 0)
        dpadNode.addChild(rightArrow)

        let indicator = SKShapeNode(circleOfRadius: 24)
        indicator.fillColor = SKColor(white: 1.0, alpha: 0.35)
        indicator.strokeColor = SKColor(white: 1.0, alpha: 0.65)
        indicator.lineWidth = 2
        indicator.name = "indicator"
        dpadNode.addChild(indicator)

        dpadNode.position = CGPoint(x: -485, y: -185)
        dpadCenter = dpadNode.position
        addChild(dpadNode)

        // Modern glossy emerald-cyan jump button (right side)
        jumpButton.fillColor = SKColor(red: 0.14, green: 0.68, blue: 0.48, alpha: 0.55)
        jumpButton.strokeColor = SKColor(red: 0.55, green: 0.96, blue: 0.80, alpha: 0.85)
        jumpButton.lineWidth = 3

        let jumpGlow = SKShapeNode(circleOfRadius: 46)
        jumpGlow.fillColor = SKColor(white: 1.0, alpha: 0.10)
        jumpGlow.strokeColor = .clear
        jumpButton.addChild(jumpGlow)

        let jumpArrow = SKLabelNode(text: "▲")
        jumpArrow.fontSize = 22
        jumpArrow.fontColor = SKColor(white: 1, alpha: 0.92)
        jumpArrow.verticalAlignmentMode = .center
        jumpArrow.position = CGPoint(x: 0, y: 14)
        jumpButton.addChild(jumpArrow)

        let jumpLabel = SKLabelNode(text: "ZIPLA")
        jumpLabel.fontName = Constants.fontName
        jumpLabel.fontSize = 17
        jumpLabel.fontColor = SKColor(white: 1, alpha: 0.95)
        jumpLabel.verticalAlignmentMode = .center
        jumpLabel.position = CGPoint(x: 0, y: -14)
        jumpButton.addChild(jumpLabel)

        jumpButton.position = CGPoint(x: 485, y: -185)
        addChild(jumpButton)
    }

    // MARK: - Called by GameScene

    func handleTouchBegan(_ touch: UITouch, in node: SKNode) {
        let location = touch.location(in: self)

        if location.x < 0 && dpadTouch == nil {
            dpadTouch = touch
            updateDpadFromLocation(location)
        } else if location.x >= 0 && jumpTouch == nil {
            jumpTouch = touch
            inputState.jumpPressed = true
            inputState.jumpJustPressed = true
            jumpButton.fillColor = SKColor(red: 0.25, green: 0.86, blue: 0.62, alpha: 0.82)
            jumpButton.setScale(0.94)
        }
    }

    func handleTouchMoved(_ touch: UITouch, in node: SKNode) {
        if touch === dpadTouch {
            let location = touch.location(in: self)
            updateDpadFromLocation(location)
        }
    }

    func handleTouchEnded(_ touch: UITouch) {
        if touch === dpadTouch {
            dpadTouch = nil
            inputState.horizontalDirection = 0
            if let indicator = dpadNode.childNode(withName: "indicator") {
                indicator.position = .zero
            }
        }
        if touch === jumpTouch {
            jumpTouch = nil
            inputState.jumpPressed = false
            jumpButton.fillColor = SKColor(red: 0.14, green: 0.68, blue: 0.48, alpha: 0.55)
            jumpButton.setScale(1.0)
        }
    }

    func resetTouches() {
        dpadTouch = nil
        jumpTouch = nil
        inputState.reset()
        if let indicator = dpadNode.childNode(withName: "indicator") {
            indicator.position = .zero
        }
        jumpButton.fillColor = SKColor(red: 0.14, green: 0.68, blue: 0.48, alpha: 0.55)
        jumpButton.setScale(1.0)
    }

    private func updateDpadFromLocation(_ location: CGPoint) {
        let dx = location.x - dpadCenter.x
        let distance = abs(dx)

        if distance > 10 {
            inputState.horizontalDirection = (dx / dpadRadius).clamped(to: -1...1)
        } else {
            inputState.horizontalDirection = 0
        }

        if let indicator = dpadNode.childNode(withName: "indicator") {
            let clampedX = dx.clamped(to: -(dpadRadius - 22)...(dpadRadius - 22))
            indicator.position = CGPoint(x: clampedX, y: 0)
        }
    }

    func postUpdate() {
        inputState.jumpJustPressed = false
    }
}
