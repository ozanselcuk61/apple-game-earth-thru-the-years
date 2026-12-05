import SpriteKit

class MarketScene: SKScene, ResponsiveScene {

    private var menuRoot: SKNode?

    private struct MarketItem {
        let id: String
        let name: String
        let description: String
        let price: Int
        let icon: String
        let imageName: String?
        let uses: Int
    }

    private let items: [MarketItem] = [
        MarketItem(id: "extra_life_pack", name: "Can Paketi", description: "+3 ekstra can (anında)", price: 50, icon: "♥", imageName: "heart", uses: 1),
        MarketItem(id: "gold_magnet", name: "Altın Mıknatısı", description: "2 bölüm otomatik topla", price: 100, icon: "🧲", imageName: "coin", uses: 2),
        MarketItem(id: "shield_start", name: "Başlangıç Kalkanı", description: "2 bölüm kalkanla başla", price: 75, icon: "🛡", imageName: "powerup_shield", uses: 2),
        MarketItem(id: "double_coins", name: "Çift Altın", description: "2 bölüm 2x altın", price: 150, icon: "💰", imageName: "coin", uses: 2),
        MarketItem(id: "robot_attack", name: "Robot Saldırısı", description: "2 bölüm lazer saldırısı", price: 200, icon: "⚡", imageName: "robot", uses: 2),
        MarketItem(id: "extra_jump", name: "Çift Zıplama", description: "2 bölüm havada zıpla", price: 120, icon: "🦘", imageName: "powerup_speed", uses: 2),
    ]

    override func didMove(to view: SKView) {
        backgroundColor = ColorPalette.menuBackground
        setupUI()
    }

    func updateLayout(for view: SKView) {
        if let root = menuRoot {
            applyResponsiveMenuScale(to: root, designSize: CGSize(width: 1250, height: 680), in: view)
        }
    }

    private func setupUI() {
        addChild(NodeFactory.makeMenuBackdrop(era: .triassic, sceneSize: size))

        // Title
        let title = NodeFactory.makeTitleLabel(text: "Market", fontSize: 38, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height - 68)
        title.zPosition = 10
        addChild(title)

        // Gold pill
        let goldPill = SKShapeNode(rectOf: CGSize(width: 220, height: 42), cornerRadius: 21)
        goldPill.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.78)
        goldPill.strokeColor = ColorPalette.goldColor.withAlphaComponent(0.75)
        goldPill.lineWidth = 1.5
        goldPill.position = CGPoint(x: size.width / 2, y: size.height - 116)
        goldPill.zPosition = 10
        addChild(goldPill)

        let coinIcon = SKSpriteNode(texture: NodeFactory.hdTexture(named: "coin"))
        coinIcon.size = CGSize(width: 28, height: 28)
        coinIcon.position = CGPoint(x: size.width / 2 - 78, y: size.height - 116)
        coinIcon.zPosition = 11
        addChild(coinIcon)

        let goldLabel = SKLabelNode(text: "Altın: \(GameManager.shared.totalGold)")
        goldLabel.fontName = Constants.fontName
        goldLabel.fontSize = 19
        goldLabel.fontColor = ColorPalette.goldColor
        goldLabel.verticalAlignmentMode = .center
        goldLabel.position = CGPoint(x: size.width / 2 + 12, y: size.height - 116)
        goldLabel.name = "goldDisplay"
        goldLabel.zPosition = 11
        addChild(goldLabel)

        // Items grid (2 columns, 3 rows)
        let startX = size.width / 2 - 220
        let startY = size.height - 205
        let colWidth: CGFloat = 440
        let rowHeight: CGFloat = 104

        for (index, item) in items.enumerated() {
            let col = index % 2
            let row = index / 2
            let x = startX + CGFloat(col) * colWidth
            let y = startY - CGFloat(row) * rowHeight

            let remainingUses = GameManager.shared.marketUsesRemaining[item.id] ?? 0
            let isPurchased = remainingUses > 0 && item.id != "extra_life_pack"
            let canAfford = GameManager.shared.totalGold >= item.price

            let card = SKNode()
            card.position = CGPoint(x: x, y: y)
            card.name = "item_\(item.id)"
            card.zPosition = 5

            let accent: SKColor = isPurchased ? SKColor(red: 0.3, green: 0.92, blue: 0.5, alpha: 1.0)
                : (canAfford ? ColorPalette.goldColor : ColorPalette.lockedColor)
            let bg = NodeFactory.makeGlassCard(size: CGSize(width: 410, height: 88), accentColor: accent, cornerRadius: 18)
            bg.name = "item_\(item.id)"
            card.addChild(bg)

            // HD icon inside circular badge
            let badge = SKShapeNode(circleOfRadius: 28)
            badge.fillColor = SKColor(white: 1.0, alpha: 0.08)
            badge.strokeColor = accent.withAlphaComponent(0.45)
            badge.lineWidth = 1.5
            badge.position = CGPoint(x: -162, y: 0)
            badge.name = "item_\(item.id)"
            card.addChild(badge)

            if let imgName = item.imageName {
                let iconSprite = SKSpriteNode(texture: NodeFactory.hdTexture(named: imgName))
                iconSprite.size = CGSize(width: 42, height: 42)
                iconSprite.position = CGPoint(x: -162, y: 0)
                iconSprite.name = "item_\(item.id)"
                card.addChild(iconSprite)
            } else {
                let icon = SKLabelNode(text: item.icon)
                icon.fontSize = 28
                icon.verticalAlignmentMode = .center
                icon.position = CGPoint(x: -162, y: 0)
                card.addChild(icon)
            }

            // Name & description
            let nameLabel = SKLabelNode(text: item.name)
            nameLabel.fontName = Constants.fontName
            nameLabel.fontSize = 18
            nameLabel.fontColor = .white
            nameLabel.horizontalAlignmentMode = .left
            nameLabel.position = CGPoint(x: -120, y: 8)
            nameLabel.name = "item_\(item.id)"
            card.addChild(nameLabel)

            let descLabel = SKLabelNode(text: item.description)
            descLabel.fontName = Constants.fontNameRegular
            descLabel.fontSize = 13
            descLabel.fontColor = SKColor(white: 0.80, alpha: 0.9)
            descLabel.horizontalAlignmentMode = .left
            descLabel.position = CGPoint(x: -120, y: -15)
            descLabel.name = "item_\(item.id)"
            card.addChild(descLabel)

            // Price pill / remaining uses
            if isPurchased {
                let usesLabel = SKLabelNode(text: "✓ \(remainingUses) kalan")
                usesLabel.fontName = Constants.fontName
                usesLabel.fontSize = 14
                usesLabel.fontColor = SKColor(red: 0.38, green: 1.0, blue: 0.55, alpha: 1.0)
                usesLabel.position = CGPoint(x: 138, y: 8)
                card.addChild(usesLabel)

                let moreLabel = SKLabelNode(text: "+\(item.uses): \(item.price) 🪙")
                moreLabel.fontName = Constants.fontNameRegular
                moreLabel.fontSize = 12
                moreLabel.fontColor = canAfford ? ColorPalette.goldColor : ColorPalette.lockedColor
                moreLabel.position = CGPoint(x: 138, y: -14)
                card.addChild(moreLabel)
            } else {
                let pricePill = SKShapeNode(rectOf: CGSize(width: 92, height: 34), cornerRadius: 17)
                pricePill.fillColor = canAfford
                    ? SKColor(red: 0.85, green: 0.58, blue: 0.08, alpha: 0.9)
                    : SKColor(white: 0.25, alpha: 0.6)
                pricePill.strokeColor = canAfford ? ColorPalette.goldColor : ColorPalette.lockedColor
                pricePill.lineWidth = 1.5
                pricePill.position = CGPoint(x: 142, y: 0)
                pricePill.name = "item_\(item.id)"
                card.addChild(pricePill)

                let priceLabel = SKLabelNode(text: "\(item.price) 🪙")
                priceLabel.fontName = Constants.fontName
                priceLabel.fontSize = 14
                priceLabel.fontColor = canAfford ? .white : SKColor(white: 0.65, alpha: 1)
                priceLabel.verticalAlignmentMode = .center
                priceLabel.position = CGPoint(x: 142, y: 0)
                priceLabel.name = "item_\(item.id)"
                card.addChild(priceLabel)
            }

            addChild(card)
        }

        // Back button
        let backButton = NodeFactory.makeButton(text: "Geri", size: CGSize(width: 150, height: 48), style: .secondary)
        backButton.position = CGPoint(x: 130, y: 88)
        backButton.name = "backButton"
        backButton.zPosition = 10
        addChild(backButton)

        menuRoot = setupResponsiveMenuRoot(designSize: CGSize(width: 1250, height: 680))
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            let name = node.name ?? node.parent?.name ?? ""

            for item in items {
                if name == "item_\(item.id)" {
                    purchaseItem(item)
                    return
                }
            }

            if name == "backButton" || name.hasPrefix("Geri") {
                AudioManager.shared.playButtonSound(on: self)
                let scene = MainMenuScene(size: size)
                transitionTo(scene)
                return
            }
        }
    }

    private func purchaseItem(_ item: MarketItem) {
        guard GameManager.shared.totalGold >= item.price else {
            AudioManager.shared.playHurtSound(on: self)
            showMessage("Yeterli altın yok!")
            return
        }

        AudioManager.shared.playPowerUpSound(on: self)
        GameManager.shared.totalGold -= item.price

        if item.id == "extra_life_pack" {
            GameManager.shared.lives += 3
        } else {
            let currentUses = GameManager.shared.marketUsesRemaining[item.id] ?? 0
            GameManager.shared.marketUsesRemaining[item.id] = currentUses + item.uses
            GameManager.shared.marketPurchases.insert(item.id)
        }

        GameManager.shared.saveProgress()

        removeAllChildren()
        setupUI()
        if item.id == "extra_life_pack" {
            showMessage("\(item.name) alındı! +3 can!")
        } else {
            let uses = GameManager.shared.marketUsesRemaining[item.id] ?? 0
            showMessage("\(item.name) alındı! (\(uses) kullanım)")
        }
    }

    private func showMessage(_ text: String) {
        let toast = SKNode()
        toast.position = CGPoint(x: size.width / 2, y: 120)
        toast.zPosition = Constants.ZPosition.overlay

        let bg = SKShapeNode(rectOf: CGSize(width: 340, height: 46), cornerRadius: 23)
        bg.fillColor = SKColor(red: 0.05, green: 0.12, blue: 0.16, alpha: 0.92)
        bg.strokeColor = ColorPalette.goldColor
        bg.lineWidth = 2
        toast.addChild(bg)

        let label = SKLabelNode(text: text)
        label.fontName = Constants.fontName
        label.fontSize = 18
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        toast.addChild(label)

        addChild(toast)

        toast.run(SKAction.sequence([
            SKAction.wait(forDuration: 1.5),
            SKAction.fadeOut(withDuration: 0.4),
            SKAction.removeFromParent()
        ]))
    }
}
