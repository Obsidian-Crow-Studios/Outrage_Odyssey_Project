//
//  PhysicsCategory.swift
//  Outrage_Odyssey_Project
//
//  Created by Jeremias Rodriguez on 7/16/26.
//


import SpriteKit

enum PhysicsCategory: UInt32 {
    case none = 0
    case player = 1
    case item = 2
    case thief = 4
    case npc = 8
    case ground = 16
}

class LevelScene: SKScene, SKPhysicsContactDelegate {
    var player: Player!
    var offenseMeter: SKShapeNode!
    var healthBar: SKShapeNode!
    var scoreLabel: SKLabelNode!
    var objectivesLabel: SKLabelNode!
    
    var offense: CGFloat = 0 { didSet { updateMeter() } }
    var health: CGFloat = 100 { didSet { updateHealth(); if health <= 0 { gameOver() } } }
    var score: Int = 0 { didSet { scoreLabel.text = "Score: \(score)" } }
    var heldItems: [Item] = [] // max 3
    
    var currentDialogueNPC: NPC?
    
    override func didMove(to view: SKView) {
        physicsWorld.contactDelegate = self
        physicsWorld.gravity = CGVector(dx: 0, dy: -9.8)
        backgroundColor = .gray
        
        // HUD
        setupHUD()
        
        // Player
        player = Player()
        player.position = CGPoint(x: size.width * 0.2, y: size.height * 0.3)
        addChild(player)
        
        // Ground
        let ground = SKSpriteNode(color: .brown, size: CGSize(width: size.width * 2, height: 50))
        ground.position = CGPoint(x: size.width/2, y: 25)
        ground.physicsBody = SKPhysicsBody(rectangleOf: ground.size)
        ground.physicsBody?.isDynamic = false
        ground.physicsBody?.categoryBitMask = PhysicsCategory.ground.rawValue
        addChild(ground)
        
        // Venue-specific setup in subclasses
    }
    
    func setupHUD() {
        // Offense Meter (flame bar)
        offenseMeter = SKShapeNode(rectOf: CGSize(width: 200, height: 20), cornerRadius: 10)
        offenseMeter.fillColor = .red
        offenseMeter.strokeColor = .orange
        offenseMeter.position = CGPoint(x: size.width - 120, y: size.height - 40)
        addChild(offenseMeter)
        
        let offenseLabel = SKLabelNode(text: "Offense")
        offenseLabel.fontSize = 20
        offenseLabel.position = CGPoint(x: size.width - 120, y: size.height - 70)
        addChild(offenseLabel)
        
        // Health
        healthBar = SKShapeNode(rectOf: CGSize(width: 200, height: 20), cornerRadius: 10)
        healthBar.fillColor = .green
        healthBar.position = CGPoint(x: 120, y: size.height - 40)
        addChild(healthBar)
        
        // Score & Objectives
        scoreLabel = SKLabelNode(text: "Score: 0")
        scoreLabel.position = CGPoint(x: size.width/2, y: size.height - 30)
        addChild(scoreLabel)
        
        objectivesLabel = SKLabelNode(text: "Objectives: Tap NPCs to start")
        objectivesLabel.position = CGPoint(x: size.width/2, y: size.height - 80)
        addChild(objectivesLabel)
    }
    
    func updateMeter() {
        let width = offense / 100 * 200
        offenseMeter.path = UIBezierPath(rect: CGRect(x: -100, y: -10, width: width, height: 20)).cgPath
        if offense >= 100 {
            outburstMode()
        }
    }
    
    func updateHealth() {
        let width = health / 100 * 200
        healthBar.fillColor = health > 50 ? .green : .red
        healthBar.path = UIBezierPath(rect: CGRect(x: -100, y: -10, width: width, height: 20)).cgPath
    }
    
    func outburstMode() {
        // 15 sec invincible chaos
        player.run(SKAction.sequence([
            SKAction.run { self.player.alpha = 0.5; self.player.physicsBody?.collisionBitMask = 0 },
            SKAction.wait(forDuration: 15),
            SKAction.run { self.player.alpha = 1; self.player.physicsBody?.collisionBitMask = PhysicsCategory.ground.rawValue | PhysicsCategory.npc.rawValue }
        ]))
        offense = 0
        // Auto-steal nearby items, destroy props, etc. (expand in subclass)
        score += 500
    }
    
    func gameOver() {
        let label = SKLabelNode(text: "Game Over - Restart?")
        label.fontSize = 50
        label.position = CGPoint(x: size.width/2, y: size.height/2)
        addChild(label)
        // Add restart touch logic
    }
    
    // Dialogue trigger example (call from tap on NPC)
    func showDialogue(for npc: NPC) {
        currentDialogueNPC = npc
        // Simple 3-button overlay (use SKSpriteNode buttons)
        let bg = SKShapeNode(rectOf: CGSize(width: size.width * 0.8, height: size.height * 0.5))
        bg.fillColor = .black.withAlphaComponent(0.7)
        bg.position = CGPoint(x: size.width/2, y: size.height/2)
        bg.zPosition = 10
        addChild(bg)
        
        let options = ["Neutral: Ask nicely", "Escalate: Call it out", "Extreme: Demand manager!"]
        for (i, text) in options.enumerated() {
            let btn = SKLabelNode(text: text)
            btn.fontSize = 30
            btn.position = CGPoint(x: size.width/2, y: size.height/2 - CGFloat(i * 80) + 80)
            btn.name = "dialogue_\(i)"
            btn.zPosition = 11
            addChild(btn)
        }
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = nodes(at: location)
        
        for node in nodes {
            if let item = node as? Item, heldItems.count < 3 {
                // Steal logic
                item.removeFromParent()
                heldItems.append(item)
                score += item.value
                // Show icon above player
            } else if let thief = node as? Thief {
                // Chase logic (simplified: move player toward)
                player.run(SKAction.move(to: thief.position, duration: 0.5))
            } else if let name = node.name, name.hasPrefix("dialogue_") {
                let index = Int(name.split(separator: "_")[1])!
                handleDialogueChoice(index)
                // Remove dialogue nodes
                children.filter { $0.zPosition == 10 || $0.zPosition == 11 }.forEach { $0.removeFromParent() }
            }
        }
    }
    
    func handleDialogueChoice(_ index: Int) {
        guard let npc = currentDialogueNPC else { return }
        switch index {
        case 0: // Neutral
            offense += 10
            score += 50
        case 1: // Escalate
            offense += 25
            // Drop item nearby
            let dropped = Item(value: 20)
            dropped.position = npc.position
            addChild(dropped)
        case 2: // Extreme
            offense += 40
            score += 200
            // 30% chance security alert (spawn chaser or -health)
            if Double.random(in: 0...1) < 0.3 { health -= 20 }
            // Chance for power-up
        default: break
        }
        npc.removeFromParent() // NPC "bailed"
    }
    
    // Contact for drops, etc.
    func didBegin(_ contact: SKPhysicsContact) {
        // Example: Player hits thief → recover item
        // Expand as needed
    }
}