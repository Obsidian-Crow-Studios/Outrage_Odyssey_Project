//
//  LevelScene.swift
//  Outrage_Odyssey_Project
//

import SpriteKit
import QuartzCore

enum PhysicsCategory: UInt32 {
    case none = 0
    case player = 1
    case item = 2
    case thief = 4
    case npc = 8
    case ground = 16
    case security = 32
    case powerUp = 64
}

/// Heat 0–59 → "Heat". At 60+ → "Viral Heat" (chat Clout ticks while Live).
struct HeatTier {
    static let viralThreshold: CGFloat = 60
    static let max: CGFloat = 100

    static func isViral(_ heat: CGFloat) -> Bool { heat >= viralThreshold }

    static func label(for heat: CGFloat) -> String {
        isViral(heat) ? "Viral Heat" : "Heat"
    }
}

class LevelScene: SKScene, SKPhysicsContactDelegate {
    private let dialogueOverlayName = "dialogueOverlay"
    private let endOverlayName = "endOverlay"
    private let heldIconsName = "heldIcons"
    private let liveBannerName = "liveBanner"

    var player: Player!
    var heatFill: SKShapeNode!
    var heatTrack: SKShapeNode!
    var heatTierMark: SKShapeNode!
    var heatLabel: SKLabelNode!
    var healthFill: SKShapeNode!
    var cloutLabel: SKLabelNode!
    var objectivesLabel: SKLabelNode!
    var liveChatLabel: SKLabelNode!
    var heldItemsLabel: SKLabelNode!

    private var _heat: CGFloat = 0
    var heat: CGFloat {
        get { _heat }
        set {
            let clamped = min(max(newValue, 0), HeatTier.max)
            let crossedViral = !HeatTier.isViral(_heat) && HeatTier.isViral(clamped)
            _heat = clamped
            updateMeter()
            if crossedViral {
                enterViralHeat()
            }
            wasViral = HeatTier.isViral(_heat)
            player?.syncPose(heat: _heat, isLive: isLive, isOutburst: isInOutburst)
            if _heat >= HeatTier.max && !isInOutburst {
                outburstMode()
            }
        }
    }

    private var _health: CGFloat = 100
    var health: CGFloat {
        get { _health }
        set {
            _health = min(max(newValue, 0), 100)
            updateHealth()
            if _health <= 0 { gameOver() }
        }
    }

    var clout: Int = 0 {
        didSet { cloutLabel?.text = "Clout: \(clout)" }
    }

    var heldItems: [Item] = []
    var currentDialogueNPC: NPC?
    var isLive = false
    var isInOutburst = false
    var wasViral = false
    var securityFrozenUntil: TimeInterval = 0
    var levelFinished = false

    // Objectives
    var escalationsDone = 0
    var stolenValue = 0
    var outburstsDone = 0
    var recoveriesDone = 0
    var goalEscalations = 3
    var goalStealValue = 100
    var goalOutbursts = 1
    var goalRecoveries = 1

    private var lastUpdateTime: TimeInterval = 0
    private var chatTickAccumulator: TimeInterval = 0
    private var touchStart: CGPoint?

    /// Distance from scene top to first HUD row (clears notch / Dynamic Island).
    private(set) var hudTopInset: CGFloat = 60

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        physicsWorld.contactDelegate = self
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        backgroundColor = .gray

        // SKView safe area + padding so bars sit below the status island
        let safeTop = view.safeAreaInsets.top
        hudTopInset = max(safeTop, 47) + 16

        setupHUD()

        player = Player()
        player.position = CGPoint(x: size.width * 0.2, y: size.height * 0.28)
        player.zPosition = 10
        addChild(player)

        let ground = SKSpriteNode(color: .brown, size: CGSize(width: size.width * 2.5, height: 50))
        ground.position = CGPoint(x: size.width / 2, y: 25)
        ground.physicsBody = SKPhysicsBody(rectangleOf: ground.size)
        ground.physicsBody?.isDynamic = false
        ground.physicsBody?.categoryBitMask = PhysicsCategory.ground.rawValue
        ground.name = "ground"
        addChild(ground)

        refreshObjectives()
    }

    // MARK: - HUD

    func setupHUD() {
        let top = size.height - hudTopInset

        // Health
        let healthTrack = SKShapeNode(rectOf: CGSize(width: 200, height: 18), cornerRadius: 8)
        healthTrack.fillColor = UIColor.darkGray.withAlphaComponent(0.5)
        healthTrack.strokeColor = .white
        healthTrack.position = CGPoint(x: 120, y: top)
        healthTrack.zPosition = 50
        addChild(healthTrack)

        healthFill = SKShapeNode(rectOf: CGSize(width: 200, height: 18), cornerRadius: 8)
        healthFill.fillColor = .systemGreen
        healthFill.strokeColor = .clear
        healthFill.position = healthTrack.position
        healthFill.zPosition = 51
        addChild(healthFill)

        let hpLabel = SKLabelNode(text: "HP")
        hpLabel.fontSize = 14
        hpLabel.fontColor = .white
        hpLabel.position = CGPoint(x: 120, y: top - 22)
        hpLabel.zPosition = 50
        addChild(hpLabel)

        // Heat track (two-tier)
        heatTrack = SKShapeNode(rectOf: CGSize(width: 200, height: 18), cornerRadius: 8)
        heatTrack.fillColor = UIColor.darkGray.withAlphaComponent(0.5)
        heatTrack.strokeColor = .orange
        heatTrack.lineWidth = 2
        heatTrack.position = CGPoint(x: size.width - 120, y: top)
        heatTrack.zPosition = 50
        heatTrack.name = "heatMeter"
        addChild(heatTrack)

        heatFill = SKShapeNode(rectOf: CGSize(width: 0, height: 18), cornerRadius: 8)
        heatFill.fillColor = .systemOrange
        heatFill.strokeColor = .clear
        heatFill.position = heatTrack.position
        heatFill.zPosition = 51
        addChild(heatFill)

        // Tick at 60% (Viral threshold)
        let markX = heatTrack.position.x - 100 + (HeatTier.viralThreshold / HeatTier.max) * 200
        heatTierMark = SKShapeNode(rectOf: CGSize(width: 3, height: 24))
        heatTierMark.fillColor = .white
        heatTierMark.strokeColor = .clear
        heatTierMark.position = CGPoint(x: markX, y: heatTrack.position.y)
        heatTierMark.zPosition = 52
        addChild(heatTierMark)

        heatLabel = SKLabelNode(text: "Heat")
        heatLabel.fontSize = 14
        heatLabel.fontName = "Helvetica-Bold"
        heatLabel.fontColor = .systemOrange
        heatLabel.position = CGPoint(x: size.width - 120, y: top - 22)
        heatLabel.zPosition = 50
        addChild(heatLabel)

        // Clout sits under the HP bar (left column)
        cloutLabel = SKLabelNode(text: "Clout: 0")
        cloutLabel.fontSize = 20
        cloutLabel.fontName = "Helvetica-Bold"
        cloutLabel.fontColor = .white
        cloutLabel.horizontalAlignmentMode = .left
        cloutLabel.position = CGPoint(x: 24, y: top - 52)
        cloutLabel.zPosition = 50
        addChild(cloutLabel)

        // Objectives docked to the right, under Heat
        objectivesLabel = SKLabelNode(text: "")
        objectivesLabel.fontSize = 12
        objectivesLabel.fontColor = .white
        objectivesLabel.numberOfLines = 4
        objectivesLabel.preferredMaxLayoutWidth = size.width * 0.42
        objectivesLabel.verticalAlignmentMode = .top
        objectivesLabel.horizontalAlignmentMode = .right
        objectivesLabel.position = CGPoint(x: size.width - 20, y: top - 44)
        objectivesLabel.zPosition = 50
        addChild(objectivesLabel)

        // Chat sits just under the camera-style Live marker (1/3 down)
        liveChatLabel = SKLabelNode(text: "")
        liveChatLabel.fontSize = 14
        liveChatLabel.fontColor = .systemPink
        liveChatLabel.position = CGPoint(x: size.width / 2, y: size.height * (2.0 / 3.0) - 28)
        liveChatLabel.zPosition = 55
        addChild(liveChatLabel)

        heldItemsLabel = SKLabelNode(text: "Held: 0/3")
        heldItemsLabel.fontSize = 14
        heldItemsLabel.fontColor = .systemYellow
        heldItemsLabel.position = CGPoint(x: size.width / 2, y: 70)
        heldItemsLabel.zPosition = 50
        addChild(heldItemsLabel)
    }

    func updateMeter() {
        let width = max(0, (heat / HeatTier.max) * 200)
        let path = UIBezierPath(
            roundedRect: CGRect(x: -100, y: -9, width: width, height: 18),
            cornerRadius: 8
        )
        heatFill.path = path.cgPath

        let viral = HeatTier.isViral(heat)
        heatFill.fillColor = viral ? .systemPink : .systemOrange
        heatLabel.text = HeatTier.label(for: heat)
        heatLabel.fontColor = viral ? .systemPink : .systemOrange
        heatTrack.strokeColor = viral ? .systemPink : .orange
    }

    func updateHealth() {
        let width = max(0, (health / 100) * 200)
        let path = UIBezierPath(
            roundedRect: CGRect(x: -100, y: -9, width: width, height: 18),
            cornerRadius: 8
        )
        healthFill.path = path.cgPath
        healthFill.fillColor = health > 50 ? .systemGreen : .systemRed
    }

    func refreshObjectives() {
        let lines = [
            "\(escalationsDone)/\(goalEscalations) Escalate / go Live",
            "Stolen $\(stolenValue)/$\(goalStealValue)",
            "\(outburstsDone)/\(goalOutbursts) Outburst",
            "\(recoveriesDone)/\(goalRecoveries) Recover drop"
        ]
        objectivesLabel.text = lines.joined(separator: "\n")
        heldItemsLabel.text = "Held: \(heldItems.count)/3"

        if objectivesComplete && !levelFinished {
            winLevel()
        }
    }

    var objectivesComplete: Bool {
        escalationsDone >= goalEscalations
            && stolenValue >= goalStealValue
            && outburstsDone >= goalOutbursts
            && recoveriesDone >= goalRecoveries
    }

    // MARK: - Heat / Live / Clout

    func enterViralHeat() {
        flashBanner("VIRAL HEAT — chat is flooding in", color: .systemPink)
        if isLive {
            gainClout(40, reason: "Viral Live spike")
        }
    }

    /// Clout from actions. Viral Heat + Live multiplies watcher/commenter payouts.
    func gainClout(_ base: Int, reason: String? = nil) {
        var amount = base
        if HeatTier.isViral(heat) && isLive {
            amount = Int(Double(base) * 2.0)
        } else if HeatTier.isViral(heat) || isLive {
            amount = Int(Double(base) * 1.4)
        }
        clout += amount
        if let reason {
            floatText("+\(amount) Clout · \(reason)", at: player.position, color: .systemYellow)
        }
    }

    func goLive(intensity: LiveIntensity) {
        if !isLive {
            isLive = true
            showLiveBanner()
            flashBanner("Going Live…", color: .systemRed)
            player?.syncPose(heat: heat, isLive: isLive, isOutburst: isInOutburst)
        }

        switch intensity {
        case .escalate:
            gainClout(HeatTier.isViral(heat) ? 35 : 20, reason: "Live viewers")
        case .extreme:
            gainClout(HeatTier.isViral(heat) ? 70 : 40, reason: "Live comments exploding")
            spawnChatPopup("OMG she's Live at the diner 👀")
        }
    }

    enum LiveIntensity {
        case escalate
        case extreme
    }

    func showLiveBanner() {
        childNode(withName: liveBannerName)?.removeFromParent()

        // Camera-style REC marker ~1/3 down from the top of the frame
        let banner = SKLabelNode(text: "● LIVE")
        banner.name = liveBannerName
        banner.fontSize = 20
        banner.fontName = "Helvetica-Bold"
        banner.fontColor = .systemRed
        banner.horizontalAlignmentMode = .center
        banner.position = CGPoint(x: size.width / 2, y: size.height * (2.0 / 3.0))
        banner.zPosition = 55
        addChild(banner)

        banner.run(.repeatForever(.sequence([
            .fadeAlpha(to: 0.35, duration: 0.45),
            .fadeAlpha(to: 1.0, duration: 0.45)
        ])))
    }

    func endLive() {
        isLive = false
        childNode(withName: liveBannerName)?.removeFromParent()
        liveChatLabel.text = ""
    }

    func tickLiveChat(deltaTime: TimeInterval) {
        guard isLive, HeatTier.isViral(heat), !levelFinished else { return }
        chatTickAccumulator += deltaTime
        // Commenters / watchers drip Clout while Viral Heat + Live
        if chatTickAccumulator >= 1.2 {
            chatTickAccumulator = 0
            let drip = Int.random(in: 8...18)
            clout += drip
            let comments = [
                "chat: \"refill drama??\" +\(drip)",
                "chat: \"manager arc loading\" +\(drip)",
                "+\(drip) from watchers",
                "commenters spamming 🔥 +\(drip)"
            ]
            liveChatLabel.text = comments.randomElement()
            liveChatLabel.alpha = 1
            liveChatLabel.run(.sequence([.wait(forDuration: 0.9), .fadeOut(withDuration: 0.3)]))
        }
    }

    func outburstMode() {
        guard !isInOutburst else { return }
        isInOutburst = true
        outburstsDone += 1
        player.isInvincible = true
        player.alpha = 0.65
        player.syncPose(heat: heat, isLive: true, isOutburst: true)

        if !isLive { goLive(intensity: .extreme) }
        gainClout(HeatTier.isViral(heat) ? 220 : 120, reason: "Outburst peak Live")
        flashBanner("OUTBURST — peak Live moment", color: .magenta)
        magnetStealNearbyItems()
        destroyNearbyProps()

        run(.sequence([
            .wait(forDuration: 15),
            .run { [weak self] in
                guard let self else { return }
                self.isInOutburst = false
                self.player.isInvincible = false
                self.player.alpha = 1
                self.heat = 0
                self.wasViral = false
                self.player.syncPose(heat: 0, isLive: self.isLive, isOutburst: false)
                self.refreshObjectives()
            }
        ]))
        refreshObjectives()
    }

    func magnetStealNearbyItems() {
        for case let item as Item in children where heldItems.count < 3 {
            let dist = hypot(item.position.x - player.position.x, item.position.y - player.position.y)
            if dist < 220 {
                collect(item)
            }
        }
    }

    func destroyNearbyProps() {
        enumerateChildNodes(withName: "prop") { node, _ in
            let dist = hypot(node.position.x - self.player.position.x, node.position.y - self.player.position.y)
            if dist < 200 {
                self.gainClout(15, reason: "chaos clip")
                node.removeFromParent()
            }
        }
    }

    // MARK: - Dialogue

    var isDialogueActive: Bool {
        childNode(withName: dialogueOverlayName) != nil
    }

    func showDialogue(for npc: NPC) {
        guard !isDialogueActive, !levelFinished, npc.canTalk else { return }
        currentDialogueNPC = npc

        let overlay = SKNode()
        overlay.name = dialogueOverlayName
        overlay.zPosition = 100
        addChild(overlay)

        let bg = SKShapeNode(rectOf: CGSize(width: size.width * 0.88, height: size.height * 0.52), cornerRadius: 16)
        bg.fillColor = UIColor.black.withAlphaComponent(0.82)
        bg.strokeColor = .orange
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.addChild(bg)

        let title = SKLabelNode(text: "\(npc.kind.rawValue.capitalized) — slight spotted")
        title.fontSize = 22
        title.fontName = "Helvetica-Bold"
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height / 2 + 130)
        overlay.addChild(title)

        let lines = dialogueOptions(for: npc)
        for (i, text) in lines.enumerated() {
            let btn = SKLabelNode(text: text)
            btn.fontSize = 17
            btn.fontColor = .white
            btn.preferredMaxLayoutWidth = size.width * 0.75
            btn.numberOfLines = 2
            btn.position = CGPoint(x: size.width / 2, y: size.height / 2 + 50 - CGFloat(i * 70))
            btn.name = "dialogue_\(i)"
            overlay.addChild(btn)
        }
    }

    func dialogueOptions(for npc: NPC) -> [String] {
        switch npc.kind {
        case .waiter:
            return [
                "Neutral: \"Can I get that refill?\"",
                "Escalate: \"I've been waiting longer than that table.\"",
                "Extreme: \"I'm going Live. Get me the manager — now.\""
            ]
        case .manager:
            return [
                "Neutral: \"Can we fix my order?\"",
                "Escalate: \"I paid for an experience. This isn't it.\"",
                "Extreme: \"Chat's watching. Call corporate — and my lawyer.\""
            ]
        default:
            return [
                "Neutral: \"Excuse me?\"",
                "Escalate: \"Really? You're gonna do me like that?\"",
                "Extreme: \"Going Live. Everyone's about to see this.\""
            ]
        }
    }

    func dismissDialogue() {
        childNode(withName: dialogueOverlayName)?.removeFromParent()
        currentDialogueNPC = nil
    }

    func handleDialogueChoice(_ index: Int) {
        guard let npc = currentDialogueNPC else { return }
        npc.interactCount += 1

        switch index {
        case 0:
            heat += 10
            gainClout(15, reason: "polite clapback")
        case 1:
            heat += 25
            escalationsDone += 1
            goLive(intensity: .escalate)
            spawnLoot(near: npc.position, value: 20, name: "Fries")
        case 2:
            heat += 40
            escalationsDone += 1
            goLive(intensity: .extreme)
            gainClout(25, reason: "manager demand")
            if Double.random(in: 0...1) < 0.35 {
                applySecurityHit(20)
            }
            if npc.kind == .manager || Double.random(in: 0...1) < 0.4 {
                spawnPowerUp(near: npc.position, type: .lawyer)
            }
            spawnLoot(near: npc.position, value: 30, name: "Drink")
        default:
            break
        }

        if !npc.canTalk {
            floatText("left the chat", at: npc.position, color: .lightGray)
            npc.run(.sequence([.fadeOut(withDuration: 0.35), .removeFromParent()]))
        }
        refreshObjectives()
    }

    // MARK: - Items / thieves / power-ups

    func spawnLoot(near point: CGPoint, value: Int, name: String) {
        let item = Item(value: value, name: name)
        item.position = CGPoint(x: point.x + CGFloat.random(in: -30...30), y: point.y + 40)
        addChild(item)
        item.physicsBody?.applyImpulse(CGVector(dx: CGFloat.random(in: -20...20), dy: 40))
    }

    func spawnPowerUp(near point: CGPoint, type: PowerUpType) {
        let power = PowerUp(type: type)
        power.position = CGPoint(x: point.x, y: point.y + 60)
        power.zPosition = 8
        addChild(power)
        floatText("Lawyer dropped!", at: power.position, color: .systemPurple)
    }

    func collect(_ item: Item) {
        guard heldItems.count < 3, item.parent != nil else { return }
        item.removeFromParent()
        heldItems.append(item)
        stolenValue += item.value
        let bonus = HeatTier.isViral(heat) && isLive ? Int(Double(item.value) * 1.5) : item.value
        gainClout(bonus, reason: "stole \(item.itemName)")
        refreshObjectives()
    }

    func dropHeldItems() {
        guard !heldItems.isEmpty else { return }
        flashBanner("Oof — loot flew!", color: .systemOrange)
        var dropped: [Item] = []
        for item in heldItems {
            let loose = Item(value: item.value, name: item.itemName)
            loose.position = CGPoint(
                x: player.position.x + CGFloat.random(in: -80...80),
                y: player.position.y + 50
            )
            addChild(loose)
            loose.physicsBody?.applyImpulse(CGVector(dx: CGFloat.random(in: -80...80), dy: 120))
            dropped.append(loose)
        }
        heldItems.removeAll()
        refreshObjectives()
        spawnThieves(for: dropped)
    }

    func spawnThieves(for items: [Item]) {
        let count = min(2, items.count)
        for i in 0..<count {
            let thief = Thief()
            thief.position = CGPoint(x: size.width * 0.05 + CGFloat(i) * 40, y: size.height * 0.3)
            addChild(thief)
            thief.chase(item: items[i])
        }
    }

    func recoverFromThief(_ thief: Thief) {
        guard let item = thief.stolenItem else {
            // Interrupt grab — collect nearby loose item if any
            return
        }
        item.removeFromParent()
        heldItems.append(item)
        stolenValue += item.value
        recoveriesDone += 1
        let heal = min(50, 15 + item.value / 2)
        health = min(100, health + CGFloat(heal))
        gainClout(item.value * 2, reason: "snatched back on Live")
        floatText("Recovered! +\(heal) HP", at: thief.position, color: .systemGreen)
        thief.removeFromParent()
        refreshObjectives()
    }

    func activateLawyer() {
        securityFrozenUntil = CACurrentMediaTime() + 12
        flashBanner("Lawyer on the line — security frozen!", color: .systemPurple)
        gainClout(30, reason: "legal flex")
        for case let npc as NPC in children where npc.kind == .security {
            npc.isFrozen = true
            npc.alpha = 0.45
            npc.physicsBody?.velocity = .zero
        }
        run(.sequence([
            .wait(forDuration: 12),
            .run { [weak self] in
                guard let self else { return }
                for case let npc as NPC in self.children where npc.kind == .security {
                    npc.isFrozen = false
                    npc.alpha = 1
                }
            }
        ]))
    }

    func applySecurityHit(_ amount: CGFloat) {
        guard !player.isInvincible, !levelFinished else { return }
        let before = health
        health -= amount
        floatText("-\(Int(amount)) HP", at: player.position, color: .systemRed)
        // Significant hit drops loot
        if before - health >= 20 || health < 50 {
            dropHeldItems()
        }
        spawnSecurityIfNeeded()
    }

    func spawnSecurityIfNeeded() {
        let existing = children.contains { ($0 as? NPC)?.kind == .security }
        if !existing {
            let security = NPC(kind: .security)
            security.position = CGPoint(x: size.width * 0.9, y: size.height * 0.3)
            addChild(security)
        }
    }

    // MARK: - Touch

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        touchStart = location
        let hit = nodes(at: location)

        if levelFinished {
            if hit.contains(where: { $0.name == "restart" || $0.name == "menu" }) {
                if hit.contains(where: { $0.name == "menu" }) {
                    view?.presentScene(MenuScene(size: size), transition: .fade(withDuration: 0.6))
                } else {
                    view?.presentScene(Level1RestaurantScene(size: size), transition: .fade(withDuration: 0.6))
                }
            }
            return
        }

        for node in hit {
            if let name = node.name, name.hasPrefix("dialogue_"),
               let index = Int(name.split(separator: "_")[1]) {
                handleDialogueChoice(index)
                dismissDialogue()
                return
            }
        }

        guard !isDialogueActive else { return }

        // Tap Heat meter when full to force Outburst (also auto-triggers at 100)
        if hit.contains(where: { $0.name == "heatMeter" || $0 === heatFill || $0 === heatTrack }), heat >= HeatTier.max {
            outburstMode()
            return
        }

        for node in hit {
            if let power = node as? PowerUp {
                power.removeFromParent()
                if power.powerType == .lawyer { activateLawyer() }
                return
            }
            if let npc = node as? NPC, npc.canTalk {
                showDialogue(for: npc)
                return
            }
            if let item = node as? Item {
                collect(item)
                return
            }
            if let thief = node as? Thief {
                player.moveTargetX = thief.position.x
                // Instant recover if close
                if hypot(thief.position.x - player.position.x, thief.position.y - player.position.y) < 90 {
                    recoverFromThief(thief)
                }
                return
            }
        }

        // Move toward tap
        player.moveTargetX = location.x
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, !isDialogueActive, !levelFinished else { return }
        player.moveTargetX = touch.location(in: self).x
    }

    // MARK: - Update / contacts

    override func update(_ currentTime: TimeInterval) {
        if lastUpdateTime == 0 { lastUpdateTime = currentTime }
        let dt = min(currentTime - lastUpdateTime, 1.0 / 30.0)
        lastUpdateTime = currentTime

        player?.updateMovement(deltaTime: dt)
        tickLiveChat(deltaTime: dt)

        let frozen = CACurrentMediaTime() < securityFrozenUntil
        for case let thief as Thief in children {
            thief.updateAI(deltaTime: dt)
            // Grab nearby items
            if thief.stolenItem == nil {
                for case let item as Item in children {
                    if hypot(item.position.x - thief.position.x, item.position.y - thief.position.y) < 36 {
                        thief.grab(item)
                        floatText("Thief nabbed it!", at: thief.position, color: .orange)
                        break
                    }
                }
            }
            if thief.position.x > size.width + 80 {
                thief.removeFromParent()
            }
            // Recover if player close while chasing
            if hypot(thief.position.x - player.position.x, thief.position.y - player.position.y) < 55,
               thief.stolenItem != nil {
                recoverFromThief(thief)
            }
        }

        for case let npc as NPC in children where npc.kind == .security {
            guard !npc.isFrozen, !frozen, !player.isInvincible else {
                npc.physicsBody?.velocity = .zero
                continue
            }
            let dx = player.position.x - npc.position.x
            npc.physicsBody?.velocity.dx = (dx > 0 ? 1 : -1) * 120
            if abs(dx) < 50, abs(npc.position.y - player.position.y) < 80 {
                // cooldown via action key
                if npc.action(forKey: "hitCD") == nil {
                    applySecurityHit(20)
                    npc.run(.sequence([.wait(forDuration: 1.4)]), withKey: "hitCD")
                }
            }
        }
    }

    func didBegin(_ contact: SKPhysicsContact) {
        let a = contact.bodyA
        let b = contact.bodyB
        let nodes = [a.node, b.node].compactMap { $0 }

        if let item = nodes.compactMap({ $0 as? Item }).first,
           nodes.contains(where: { $0 is Player }) {
            collect(item)
        }

        if let thief = nodes.compactMap({ $0 as? Thief }).first,
           nodes.contains(where: { $0 is Player }),
           thief.stolenItem != nil {
            recoverFromThief(thief)
        }

        if let power = nodes.compactMap({ $0 as? PowerUp }).first,
           nodes.contains(where: { $0 is Player }) {
            power.removeFromParent()
            if power.powerType == .lawyer { activateLawyer() }
        }
    }

    // MARK: - Win / lose

    func winLevel() {
        guard !levelFinished else { return }
        levelFinished = true
        endLive()
        showEndOverlay(
            title: "Venue Dominated",
            subtitle: "Clout: \(clout)\nTrend Potential: High",
            showMenu: true
        )
    }

    func gameOver() {
        guard !levelFinished else { return }
        levelFinished = true
        endLive()
        showEndOverlay(
            title: "Bit Ended",
            subtitle: "Security shut it down.\nClout: \(clout)",
            showMenu: true
        )
    }

    func showEndOverlay(title: String, subtitle: String, showMenu: Bool) {
        childNode(withName: endOverlayName)?.removeFromParent()
        let overlay = SKNode()
        overlay.name = endOverlayName
        overlay.zPosition = 200
        addChild(overlay)

        let bg = SKShapeNode(rectOf: CGSize(width: size.width * 0.85, height: size.height * 0.45), cornerRadius: 18)
        bg.fillColor = UIColor.black.withAlphaComponent(0.88)
        bg.strokeColor = .orange
        bg.position = CGPoint(x: size.width / 2, y: size.height / 2)
        overlay.addChild(bg)

        let t = SKLabelNode(text: title)
        t.fontSize = 32
        t.fontName = "Helvetica-Bold"
        t.fontColor = .orange
        t.position = CGPoint(x: size.width / 2, y: size.height / 2 + 70)
        overlay.addChild(t)

        let s = SKLabelNode(text: subtitle)
        s.fontSize = 20
        s.fontColor = .white
        s.numberOfLines = 3
        s.preferredMaxLayoutWidth = size.width * 0.7
        s.position = CGPoint(x: size.width / 2, y: size.height / 2 + 10)
        overlay.addChild(s)

        let restart = SKLabelNode(text: "Tap to Retry")
        restart.name = "restart"
        restart.fontSize = 24
        restart.fontColor = .systemYellow
        restart.position = CGPoint(x: size.width / 2, y: size.height / 2 - 70)
        overlay.addChild(restart)

        if showMenu {
            let menu = SKLabelNode(text: "Menu")
            menu.name = "menu"
            menu.fontSize = 20
            menu.fontColor = .lightGray
            menu.position = CGPoint(x: size.width / 2, y: size.height / 2 - 110)
            overlay.addChild(menu)
        }
    }

    // MARK: - FX helpers

    func flashBanner(_ text: String, color: UIColor) {
        let label = SKLabelNode(text: text)
        label.fontSize = 20
        label.fontName = "Helvetica-Bold"
        label.fontColor = color
        label.position = CGPoint(x: size.width / 2, y: size.height * 0.55)
        label.zPosition = 120
        addChild(label)
        label.run(.sequence([
            .group([.moveBy(x: 0, y: 40, duration: 1.0), .fadeOut(withDuration: 1.0)]),
            .removeFromParent()
        ]))
    }

    func floatText(_ text: String, at point: CGPoint, color: UIColor) {
        let label = SKLabelNode(text: text)
        label.fontSize = 14
        label.fontColor = color
        label.position = point
        label.zPosition = 90
        addChild(label)
        label.run(.sequence([
            .group([.moveBy(x: 0, y: 50, duration: 0.8), .fadeOut(withDuration: 0.8)]),
            .removeFromParent()
        ]))
    }

    func spawnChatPopup(_ text: String) {
        liveChatLabel.text = text
        liveChatLabel.alpha = 1
        liveChatLabel.run(.sequence([.wait(forDuration: 1.5), .fadeOut(withDuration: 0.4)]))
    }
}
