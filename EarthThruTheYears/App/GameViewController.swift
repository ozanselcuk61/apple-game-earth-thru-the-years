import UIKit
import SpriteKit

class GameViewController: UIViewController {

    override func loadView() {
        self.view = SKView()
    }

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let skView = view as? SKView else { return }
        skView.ignoresSiblingOrder = true
        skView.isMultipleTouchEnabled = true
        #if DEBUG
        skView.showsFPS = true
        skView.showsNodeCount = true
        #endif

        let scene = MainMenuScene(size: Constants.sceneSize)
        scene.scaleMode = .aspectFill
        skView.presentScene(scene)
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()
    }

    override var canBecomeFirstResponder: Bool {
        return true
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        return .landscape
    }

    override var prefersStatusBarHidden: Bool {
        return true
    }

    // MARK: - Hardware Keyboard Support (iOS Simulator & iPad Keyboard)

    override func pressesBegan(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        var handled = false
        if let gameScene = (view as? SKView)?.scene as? GameScene {
            for press in presses {
                if let key = press.key, gameScene.handleKeyDown(key.keyCode) {
                    handled = true
                }
            }
        }
        if !handled {
            super.pressesBegan(presses, with: event)
        }
    }

    override func pressesEnded(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        var handled = false
        if let gameScene = (view as? SKView)?.scene as? GameScene {
            for press in presses {
                if let key = press.key, gameScene.handleKeyUp(key.keyCode) {
                    handled = true
                }
            }
        }
        if !handled {
            super.pressesEnded(presses, with: event)
        }
    }

    override func pressesCancelled(_ presses: Set<UIPress>, with event: UIPressesEvent?) {
        if let gameScene = (view as? SKView)?.scene as? GameScene {
            gameScene.resetKeyboardInput()
        }
        super.pressesCancelled(presses, with: event)
    }
}
