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
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        becomeFirstResponder()
        notifySceneLayout()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        guard let skView = view as? SKView, skView.bounds.width > 0, skView.bounds.height > 0 else { return }

        if skView.scene == nil {
            let scene = MainMenuScene(size: Constants.sceneSize)
            scene.scaleMode = .aspectFill
            skView.presentScene(scene)
        } else {
            notifySceneLayout()
        }
    }

    override func viewSafeAreaInsetsDidChange() {
        super.viewSafeAreaInsetsDidChange()
        notifySceneLayout()
    }

    private func notifySceneLayout() {
        guard let skView = view as? SKView,
              skView.bounds.width > 0, skView.bounds.height > 0,
              let currentScene = skView.scene else { return }

        if currentScene is GameScene {
            let targetSize = ViewportLayout.sceneSize(for: skView)
            if currentScene.size != targetSize {
                currentScene.size = targetSize
            }
            currentScene.scaleMode = .aspectFit
        } else {
            if currentScene.size != Constants.sceneSize {
                currentScene.size = Constants.sceneSize
            }
            currentScene.scaleMode = .aspectFill
        }

        if let responsive = currentScene as? ResponsiveScene {
            responsive.updateLayout(for: skView)
        }
    }

    override var canBecomeFirstResponder: Bool {
        return true
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        if UIDevice.current.userInterfaceIdiom == .pad {
            return .all
        }
        return .allButUpsideDown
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
