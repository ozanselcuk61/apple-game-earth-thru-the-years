import SpriteKit

class MarketScene: SKScene, ResponsiveScene {

    private enum MarketTab: Int {
        case upgrades = 0
        case boosters = 1
        case perks = 2
    }

    private struct BoosterItem {
        let id: String
        let name: String
        let description: String
        let price: Int
        let imageName: String
        let uses: Int
    }

    private var selectedTab: MarketTab = .upgrades
    private var menuRoot: SKNode?

    private let boosters: [BoosterItem] = [
        BoosterItem(id: "extra_life_pack", name: "Can Paketi", description: "+3 ekstra can (anında)", price: 50, imageName: "heart", uses: 1),
        BoosterItem(id: "gold_magnet", name: "Altın Mıknatısı", description: "2 bölüm güçlü çekim (300pt)", price: 100, imageName: "coin", uses: 2),
        BoosterItem(id: "shield_start", name: "Başlangıç Kalkanı", description: "2 bölüm kalkanla başla", price: 75, imageName: "powerup_shield", uses: 2),
        BoosterItem(id: "double_coins", name: "Çift Altın", description: "2 bölüm 2x altın kazan", price: 150, imageName: "coin", uses: 2),
        BoosterItem(id: "robot_attack", name: "Robot Saldırısı", description: "2 bölüm hızlı lazer (1.1sn)", price: 200, imageName: "robot", uses: 2),
        BoosterItem(id: "extra_jump", name: "Çift Zıplama", description: "2 bölüm havada ekstra zıpla", price: 120, imageName: "powerup_speed", uses: 2)
    ]

    override func didMove(to view: SKView) {
        backgroundColor = ColorPalette.menuBackground
        setupUI()
    }

    func updateLayout(for view: SKView) {
        if let root = menuRoot {
            applyResponsiveMenuScale(to: root, designSize: CGSize(width: 1250, height: 690), in: view)
        }
    }

    private func setupUI() {
        addChild(NodeFactory.makeMenuBackdrop(era: .triassic, sceneSize: size))

        // Header title
        let title = NodeFactory.makeTitleLabel(text: "Market", fontSize: 36, color: ColorPalette.goldColor)
        title.position = CGPoint(x: size.width / 2, y: size.height - 56)
        title.zPosition = 10
        addChild(title)

        // Currency pills (top right: Gold + Amber)
        addCurrencyPills()

        // 3 Tab bar pills
        addTabBar()

        // Tab content grid
        switch selectedTab {
        case .upgrades:
            buildUpgradesTab()
        case .boosters:
            buildBoostersTab()
        case .perks:
            buildPerksTab()
        }

        // Back button (bottom left)
        let backButton = NodeFactory.makeButton(text: "Geri", size: CGSize(width: 150, height: 46), style: .secondary)
        backButton.position = CGPoint(x: 135, y: 74)
        backButton.name = "backButton"
        backButton.zPosition = 10
        addChild(backButton)

        menuRoot = setupResponsiveMenuRoot(designSize: CGSize(width: 1250, height: 690))
    }

    private func addCurrencyPills() {
        let y = size.height - 56

        // Gold pill
        let goldPill = SKShapeNode(rectOf: CGSize(width: 138, height: 38), cornerRadius: 19)
        goldPill.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.82)
        goldPill.strokeColor = ColorPalette.goldColor.withAlphaComponent(0.75)
        goldPill.lineWidth = 1.5
        goldPill.position = CGPoint(x: size.width - 230, y: y)
        goldPill.zPosition = 10
        addChild(goldPill)

        let coinIcon = SKSpriteNode(texture: NodeFactory.hdTexture(named: "coin"))
        coinIcon.size = CGSize(width: 24, height: 24)
        coinIcon.position = CGPoint(x: size.width - 276, y: y)
        coinIcon.zPosition = 11
        addChild(coinIcon)

        let goldLabel = SKLabelNode(text: "\(GameManager.shared.totalGold)")
        goldLabel.fontName = Constants.fontName
        goldLabel.fontSize = 17
        goldLabel.fontColor = ColorPalette.goldColor
        goldLabel.horizontalAlignmentMode = .left
        goldLabel.verticalAlignmentMode = .center
        goldLabel.position = CGPoint(x: size.width - 256, y: y)
        goldLabel.zPosition = 11
        addChild(goldLabel)

        // Amber pill
        let amberPill = SKShapeNode(rectOf: CGSize(width: 102, height: 38), cornerRadius: 19)
        amberPill.fillColor = SKColor(red: 0.05, green: 0.10, blue: 0.14, alpha: 0.82)
        amberPill.strokeColor = ColorPalette.amberColor.withAlphaComponent(0.8)
        amberPill.lineWidth = 1.5
        amberPill.position = CGPoint(x: size.width - 100, y: y)
        amberPill.zPosition = 10
        addChild(amberPill)

        let amberIcon = SKSpriteNode(texture: NodeFactory.hdTexture(named: "amber_gem"))
        amberIcon.size = CGSize(width: 20, height: 26)
        amberIcon.position = CGPoint(x: size.width - 130, y: y)
        amberIcon.zPosition = 11
        addChild(amberIcon)

        let amberLabel = SKLabelNode(text: "\(GameManager.shared.totalAmber)")
        amberLabel.fontName = Constants.fontName
        amberLabel.fontSize = 17
        amberLabel.fontColor = ColorPalette.amberColor
        amberLabel.horizontalAlignmentMode = .left
        amberLabel.verticalAlignmentMode = .center
        amberLabel.position = CGPoint(x: size.width - 114, y: y)
        amberLabel.zPosition = 11
        addChild(amberLabel)
    }

    private func addTabBar() {
        let tabs: [(MarketTab, String, String)] = [
            (.upgrades, "⬆ Yükseltmeler", "tab_upgrades"),
            (.boosters, "⚡ Güçlendirmeler", "tab_boosters"),
            (.perks, "🧭 Kaşifler", "tab_perks")
        ]

        let tabY = size.height - 114
        let spacing: CGFloat = 228
        let startX = size.width / 2 - spacing

        for (index, (tab, title, name)) in tabs.enumerated() {
            let isSelected = tab == selectedTab
            let pill = SKShapeNode(rectOf: CGSize(width: 210, height: 42), cornerRadius: 21)
            pill.fillColor = isSelected
                ? SKColor(red: 0.85, green: 0.56, blue: 0.08, alpha: 0.95)
                : SKColor(red: 0.06, green: 0.11, blue: 0.16, alpha: 0.78)
            pill.strokeColor = isSelected ? ColorPalette.goldColor : SKColor(white: 1.0, alpha: 0.25)
            pill.lineWidth = isSelected ? 2.2 : 1.3
            pill.position = CGPoint(x: startX + CGFloat(index) * spacing, y: tabY)
            pill.name = name
            pill.zPosition = 10
            addChild(pill)

            let label = SKLabelNode(text: title)
            label.fontName = Constants.fontName
            label.fontSize = 16
            label.fontColor = isSelected ? .white : SKColor(white: 0.85, alpha: 0.9)
            label.verticalAlignmentMode = .center
            label.name = name
            pill.addChild(label)
        }
    }

    // MARK: - Tab 1: Permanent Upgrades

    private func buildUpgradesTab() {
        let upgrades = PermanentUpgrade.allCases
        let startX = size.width / 2 - 235
        let startY = size.height - 204
        let colWidth: CGFloat = 470
        let rowHeight: CGFloat = 108

        for (index, upgrade) in upgrades.enumerated() {
            let col = index % 2
            let row = index / 2
            let x = startX + CGFloat(col) * colWidth
            let y = startY - CGFloat(row) * rowHeight

            let currentLevel = GameManager.shared.upgradeLevel(upgrade)
            let isMax = currentLevel >= upgrade.maxLevel
            let nextLevel = Swift.min(upgrade.maxLevel, currentLevel + 1)
            let cost = upgrade.cost(forNextLevel: nextLevel)
            let canAfford = !isMax && GameManager.shared.totalGold >= cost.gold && GameManager.shared.totalAmber >= cost.amber

            let nodeName = "upgrade_\(upgrade.rawValue)"
            let card = SKNode()
            card.position = CGPoint(x: x, y: y)
            card.name = nodeName
            card.zPosition = 5

            let accent: SKColor = isMax
                ? SKColor(red: 0.30, green: 0.92, blue: 0.50, alpha: 1.0)
                : (canAfford ? ColorPalette.goldColor : ColorPalette.lockedColor)
            let bg = NodeFactory.makeGlassCard(size: CGSize(width: 444, height: 92), accentColor: accent, cornerRadius: 18)
            bg.name = nodeName
            card.addChild(bg)

            // Icon badge
            addIconBadge(imageName: upgrade.imageName, accent: accent, name: nodeName, to: card, x: -178)

            // Title + Level pips
            let nameLabel = SKLabelNode(text: "\(upgrade.name)  (\(currentLevel)/\(upgrade.maxLevel))")
            nameLabel.fontName = Constants.fontName
            nameLabel.fontSize = 17
            nameLabel.fontColor = .white
            nameLabel.horizontalAlignmentMode = .left
            nameLabel.position = CGPoint(x: -136, y: 16)
            nameLabel.name = nodeName
            card.addChild(nameLabel)

            // Level progress dots
            for pip in 0..<upgrade.maxLevel {
                let dot = SKShapeNode(circleOfRadius: 5)
                dot.fillColor = pip < currentLevel ? ColorPalette.goldColor : SKColor(white: 1.0, alpha: 0.2)
                dot.strokeColor = pip < currentLevel ? .white : .clear
                dot.lineWidth = 1
                dot.position = CGPoint(x: -130 + CGFloat(pip) * 16, y: -2)
                dot.name = nodeName
                card.addChild(dot)
            }

            let descText = isMax ? "Maksimum seviye aktif!" : upgrade.description(forNextLevel: nextLevel)
            let descLabel = SKLabelNode(text: descText)
            descLabel.fontName = Constants.fontNameRegular
            descLabel.fontSize = 12
            descLabel.fontColor = SKColor(white: 0.84, alpha: 0.92)
            descLabel.horizontalAlignmentMode = .left
            descLabel.position = CGPoint(x: -136, y: -24)
            descLabel.name = nodeName
            card.addChild(descLabel)

            // Action / Price pill
            if isMax {
                let maxPill = SKShapeNode(rectOf: CGSize(width: 92, height: 34), cornerRadius: 17)
                maxPill.fillColor = SKColor(red: 0.14, green: 0.62, blue: 0.34, alpha: 0.9)
                maxPill.strokeColor = SKColor(red: 0.45, green: 0.95, blue: 0.62, alpha: 0.9)
                maxPill.lineWidth = 1.5
                maxPill.position = CGPoint(x: 158, y: 0)
                card.addChild(maxPill)

                let maxLabel = SKLabelNode(text: "MAX ✓")
                maxLabel.fontName = Constants.fontName
                maxLabel.fontSize = 14
                maxLabel.fontColor = .white
                maxLabel.verticalAlignmentMode = .center
                maxLabel.position = CGPoint(x: 158, y: 0)
                card.addChild(maxLabel)
            } else {
                addDualPricePill(gold: cost.gold, amber: cost.amber, canAfford: canAfford, name: nodeName, to: card, x: 156)
            }

            addChild(card)
        }
    }

    // MARK: - Tab 2: Consumable Boosters

    private func buildBoostersTab() {
        let startX = size.width / 2 - 235
        let startY = size.height - 204
        let colWidth: CGFloat = 470
        let rowHeight: CGFloat = 108

        for (index, item) in boosters.enumerated() {
            let col = index % 2
            let row = index / 2
            let x = startX + CGFloat(col) * colWidth
            let y = startY - CGFloat(row) * rowHeight

            let remainingUses = GameManager.shared.marketUsesRemaining[item.id] ?? 0
            let isPurchased = remainingUses > 0 && item.id != "extra_life_pack"
            let canAfford = GameManager.shared.totalGold >= item.price

            let nodeName = "booster_\(item.id)"
            let card = SKNode()
            card.position = CGPoint(x: x, y: y)
            card.name = nodeName
            card.zPosition = 5

            let accent: SKColor = isPurchased
                ? SKColor(red: 0.30, green: 0.92, blue: 0.50, alpha: 1.0)
                : (canAfford ? ColorPalette.goldColor : ColorPalette.lockedColor)
            let bg = NodeFactory.makeGlassCard(size: CGSize(width: 444, height: 92), accentColor: accent, cornerRadius: 18)
            bg.name = nodeName
            card.addChild(bg)

            addIconBadge(imageName: item.imageName, accent: accent, name: nodeName, to: card, x: -178)

            let nameLabel = SKLabelNode(text: item.name)
            nameLabel.fontName = Constants.fontName
            nameLabel.fontSize = 18
            nameLabel.fontColor = .white
            nameLabel.horizontalAlignmentMode = .left
            nameLabel.position = CGPoint(x: -136, y: 10)
            nameLabel.name = nodeName
            card.addChild(nameLabel)

            let descLabel = SKLabelNode(text: item.description)
            descLabel.fontName = Constants.fontNameRegular
            descLabel.fontSize = 13
            descLabel.fontColor = SKColor(white: 0.82, alpha: 0.92)
            descLabel.horizontalAlignmentMode = .left
            descLabel.position = CGPoint(x: -136, y: -14)
            descLabel.name = nodeName
            card.addChild(descLabel)

            if isPurchased {
                let usesLabel = SKLabelNode(text: "✓ \(remainingUses) kalan")
                usesLabel.fontName = Constants.fontName
                usesLabel.fontSize = 14
                usesLabel.fontColor = SKColor(red: 0.38, green: 1.0, blue: 0.55, alpha: 1.0)
                usesLabel.position = CGPoint(x: 152, y: 10)
                usesLabel.name = nodeName
                card.addChild(usesLabel)

                let moreLabel = SKLabelNode(text: "+\(item.uses): \(item.price) 🪙")
                moreLabel.fontName = Constants.fontNameRegular
                moreLabel.fontSize = 12
                moreLabel.fontColor = canAfford ? ColorPalette.goldColor : ColorPalette.lockedColor
                moreLabel.position = CGPoint(x: 152, y: -14)
                moreLabel.name = nodeName
                card.addChild(moreLabel)
            } else {
                let pricePill = SKShapeNode(rectOf: CGSize(width: 96, height: 36), cornerRadius: 18)
                pricePill.fillColor = canAfford
                    ? SKColor(red: 0.85, green: 0.58, blue: 0.08, alpha: 0.92)
                    : SKColor(white: 0.25, alpha: 0.6)
                pricePill.strokeColor = canAfford ? ColorPalette.goldColor : ColorPalette.lockedColor
                pricePill.lineWidth = 1.5
                pricePill.position = CGPoint(x: 156, y: 0)
                pricePill.name = nodeName
                card.addChild(pricePill)

                let priceLabel = SKLabelNode(text: "\(item.price) 🪙")
                priceLabel.fontName = Constants.fontName
                priceLabel.fontSize = 15
                priceLabel.fontColor = canAfford ? .white : SKColor(white: 0.65, alpha: 1)
                priceLabel.verticalAlignmentMode = .center
                priceLabel.position = CGPoint(x: 156, y: 0)
                priceLabel.name = nodeName
                card.addChild(priceLabel)
            }

            addChild(card)
        }
    }

    // MARK: - Tab 3: Special Explorer Perks

    private func buildPerksTab() {
        let perks = ExplorerPerk.allCases
        let startX = size.width / 2 - 235
        let startY = size.height - 235
        let colWidth: CGFloat = 470
        let rowHeight: CGFloat = 148

        for (index, perk) in perks.enumerated() {
            let col = index % 2
            let row = index / 2
            let x = startX + CGFloat(col) * colWidth
            let y = startY - CGFloat(row) * rowHeight

            let unlocked = GameManager.shared.isPerkUnlocked(perk)
            let isActive = GameManager.shared.activePerk == perk
            let cost = perk.cost
            let canAfford = unlocked || (GameManager.shared.totalGold >= cost.gold && GameManager.shared.totalAmber >= cost.amber)

            let nodeName = "perk_\(perk.rawValue)"
            let card = SKNode()
            card.position = CGPoint(x: x, y: y)
            card.name = nodeName
            card.zPosition = 5

            let accent: SKColor = isActive
                ? SKColor(red: 0.30, green: 0.95, blue: 0.55, alpha: 1.0)
                : (unlocked ? ColorPalette.robotAccent : (canAfford ? ColorPalette.amberColor : ColorPalette.lockedColor))
            let bg = NodeFactory.makeGlassCard(size: CGSize(width: 444, height: 122), accentColor: accent, cornerRadius: 20)
            bg.name = nodeName
            card.addChild(bg)

            addIconBadge(imageName: perk.imageName, accent: accent, name: nodeName, to: card, x: -174)

            let nameLabel = SKLabelNode(text: perk.name)
            nameLabel.fontName = Constants.fontName
            nameLabel.fontSize = 19
            nameLabel.fontColor = .white
            nameLabel.horizontalAlignmentMode = .left
            nameLabel.position = CGPoint(x: -130, y: 16)
            nameLabel.name = nodeName
            card.addChild(nameLabel)

            let descLabel = SKLabelNode(text: perk.description)
            descLabel.fontName = Constants.fontNameRegular
            descLabel.fontSize = 13
            descLabel.fontColor = SKColor(white: 0.85, alpha: 0.95)
            descLabel.horizontalAlignmentMode = .left
            descLabel.position = CGPoint(x: -130, y: -12)
            descLabel.name = nodeName
            card.addChild(descLabel)

            if isActive {
                let badge = SKShapeNode(rectOf: CGSize(width: 98, height: 36), cornerRadius: 18)
                badge.fillColor = SKColor(red: 0.14, green: 0.65, blue: 0.36, alpha: 0.95)
                badge.strokeColor = SKColor(red: 0.45, green: 0.95, blue: 0.62, alpha: 0.95)
                badge.lineWidth = 1.6
                badge.position = CGPoint(x: 156, y: 0)
                badge.name = nodeName
                card.addChild(badge)

                let lbl = SKLabelNode(text: "SEÇİLİ ✓")
                lbl.fontName = Constants.fontName
                lbl.fontSize = 13
                lbl.fontColor = .white
                lbl.verticalAlignmentMode = .center
                lbl.position = CGPoint(x: 156, y: 0)
                lbl.name = nodeName
                card.addChild(lbl)
            } else if unlocked {
                let badge = SKShapeNode(rectOf: CGSize(width: 98, height: 36), cornerRadius: 18)
                badge.fillColor = SKColor(red: 0.14, green: 0.42, blue: 0.66, alpha: 0.92)
                badge.strokeColor = ColorPalette.robotAccent
                badge.lineWidth = 1.5
                badge.position = CGPoint(x: 156, y: 0)
                badge.name = nodeName
                card.addChild(badge)

                let lbl = SKLabelNode(text: "SEÇ")
                lbl.fontName = Constants.fontName
                lbl.fontSize = 14
                lbl.fontColor = .white
                lbl.verticalAlignmentMode = .center
                lbl.position = CGPoint(x: 156, y: 0)
                lbl.name = nodeName
                card.addChild(lbl)
            } else {
                addDualPricePill(gold: cost.gold, amber: cost.amber, canAfford: canAfford, name: nodeName, to: card, x: 156)
            }

            addChild(card)
        }
    }

    // MARK: - Card Helpers

    private func addIconBadge(imageName: String, accent: SKColor, name: String, to card: SKNode, x: CGFloat) {
        let badge = SKShapeNode(circleOfRadius: 28)
        badge.fillColor = SKColor(white: 1.0, alpha: 0.08)
        badge.strokeColor = accent.withAlphaComponent(0.55)
        badge.lineWidth = 1.6
        badge.position = CGPoint(x: x, y: 0)
        badge.name = name
        card.addChild(badge)

        let iconSprite = SKSpriteNode(texture: NodeFactory.hdTexture(named: imageName))
        iconSprite.size = CGSize(width: 40, height: 40)
        iconSprite.position = CGPoint(x: x, y: 0)
        iconSprite.name = name
        card.addChild(iconSprite)
    }

    private func addDualPricePill(gold: Int, amber: Int, canAfford: Bool, name: String, to card: SKNode, x: CGFloat) {
        let pill = SKShapeNode(rectOf: CGSize(width: 102, height: 50), cornerRadius: 14)
        pill.fillColor = canAfford
            ? SKColor(red: 0.84, green: 0.52, blue: 0.08, alpha: 0.92)
            : SKColor(white: 0.22, alpha: 0.65)
        pill.strokeColor = canAfford ? ColorPalette.goldColor : ColorPalette.lockedColor
        pill.lineWidth = 1.5
        pill.position = CGPoint(x: x, y: 0)
        pill.name = name
        card.addChild(pill)

        let goldLbl = SKLabelNode(text: "\(gold) 🪙")
        goldLbl.fontName = Constants.fontName
        goldLbl.fontSize = 13
        goldLbl.fontColor = canAfford ? .white : SKColor(white: 0.68, alpha: 1)
        goldLbl.verticalAlignmentMode = .center
        goldLbl.position = CGPoint(x: x, y: 10)
        goldLbl.name = name
        card.addChild(goldLbl)

        let amberLbl = SKLabelNode(text: "\(amber) 🔶")
        amberLbl.fontName = Constants.fontName
        amberLbl.fontSize = 13
        amberLbl.fontColor = canAfford ? SKColor(red: 1.0, green: 0.92, blue: 0.75, alpha: 1) : SKColor(white: 0.62, alpha: 1)
        amberLbl.verticalAlignmentMode = .center
        amberLbl.position = CGPoint(x: x, y: -11)
        amberLbl.name = name
        card.addChild(amberLbl)
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let touchedNodes = nodes(at: location)

        for node in touchedNodes {
            let name = node.name ?? node.parent?.name ?? ""

            if name == "tab_upgrades" {
                switchTab(.upgrades)
                return
            }
            if name == "tab_boosters" {
                switchTab(.boosters)
                return
            }
            if name == "tab_perks" {
                switchTab(.perks)
                return
            }

            if name.hasPrefix("upgrade_") {
                let raw = String(name.dropFirst("upgrade_".count))
                if let upg = PermanentUpgrade(rawValue: raw) {
                    handleUpgradeTap(upg)
                    return
                }
            }

            if name.hasPrefix("booster_") {
                let id = String(name.dropFirst("booster_".count))
                if let item = boosters.first(where: { $0.id == id }) {
                    purchaseBooster(item)
                    return
                }
            }

            if name.hasPrefix("perk_") {
                let raw = String(name.dropFirst("perk_".count))
                if let perk = ExplorerPerk(rawValue: raw) {
                    handlePerkTap(perk)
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

    private func switchTab(_ tab: MarketTab) {
        guard tab != selectedTab else { return }
        AudioManager.shared.playButtonSound(on: self)
        selectedTab = tab
        refreshUI()
    }

    private func handleUpgradeTap(_ upgrade: PermanentUpgrade) {
        let current = GameManager.shared.upgradeLevel(upgrade)
        if current >= upgrade.maxLevel {
            showMessage("\(upgrade.name) zaten MAX seviyede!")
            return
        }
        if GameManager.shared.purchaseUpgrade(upgrade) {
            AudioManager.shared.playChestSound(on: self)
            refreshUI()
            showMessage("\(upgrade.name) Seviye \(current + 1) oldu!")
        } else {
            AudioManager.shared.playHurtSound(on: self)
            showMessage("Yeterli Altın veya Kehribar yok!")
        }
    }

    private func purchaseBooster(_ item: BoosterItem) {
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
        refreshUI()

        if item.id == "extra_life_pack" {
            showMessage("\(item.name) alındı! +3 can!")
        } else {
            let uses = GameManager.shared.marketUsesRemaining[item.id] ?? 0
            showMessage("\(item.name) alındı! (\(uses) kullanım)")
        }
    }

    private func handlePerkTap(_ perk: ExplorerPerk) {
        let wasUnlocked = GameManager.shared.isPerkUnlocked(perk)
        if GameManager.shared.purchaseOrSelectPerk(perk) {
            if wasUnlocked {
                AudioManager.shared.playButtonSound(on: self)
                refreshUI()
                showMessage("\(perk.name) seçildi!")
            } else {
                AudioManager.shared.playChestSound(on: self)
                refreshUI()
                showMessage("\(perk.name) açıldı ve seçildi!")
            }
        } else {
            AudioManager.shared.playHurtSound(on: self)
            showMessage("Yeterli Altın veya Kehribar yok!")
        }
    }

    private func refreshUI() {
        removeAllChildren()
        setupUI()
    }

    private func showMessage(_ text: String) {
        childNode(withName: "marketToast")?.removeFromParent()
        menuRoot?.childNode(withName: "marketToast")?.removeFromParent()

        let toast = SKNode()
        toast.name = "marketToast"
        toast.zPosition = Constants.ZPosition.overlay

        let bg = SKShapeNode(rectOf: CGSize(width: 390, height: 44), cornerRadius: 22)
        bg.fillColor = SKColor(red: 0.05, green: 0.12, blue: 0.16, alpha: 0.94)
        bg.strokeColor = ColorPalette.goldColor
        bg.lineWidth = 2
        toast.addChild(bg)

        let label = SKLabelNode(text: text)
        label.fontName = Constants.fontName
        label.fontSize = 16
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        toast.addChild(label)

        if let root = menuRoot {
            toast.position = CGPoint(x: 0, y: -296)
            root.addChild(toast)
        } else {
            toast.position = CGPoint(x: size.width / 2, y: 74)
            addChild(toast)
        }

        toast.run(SKAction.sequence([
            SKAction.wait(forDuration: 1.6),
            SKAction.fadeOut(withDuration: 0.35),
            SKAction.removeFromParent()
        ]))
    }
}
