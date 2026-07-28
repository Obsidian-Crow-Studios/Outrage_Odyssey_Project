//
//  Thief.swift
//  Outrage_Odyssey_Project
//

import SpriteKit

class Thief: SKSpriteNode {
    var stolenItem: Item?
    private var targetItem: Item?

    init() {
        super.init(texture: nil, color: .darkGray, size: CGSize(width: 50, height: 100))
        name = "thief"

        let label = SKLabelNode(text: "Thief")
        label.fontSize = 11
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        label.position = CGPoint(x: 0, y: 0)
        addChild(label)

        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.categoryBitMask = PhysicsCategory.thief.rawValue
        physicsBody?.collisionBitMask = PhysicsCategory.ground.rawValue
        physicsBody?.contactTestBitMask = PhysicsCategory.player.rawValue | PhysicsCategory.item.rawValue
        physicsBody?.allowsRotation = false
        physicsBody?.restitution = 0
        physicsBody?.friction = 0.2
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    func chase(item: Item) {
        targetItem = item
        removeAction(forKey: "flee")
    }

    func updateAI(deltaTime: TimeInterval) {
        if let stolen = stolenItem {
            // Flee off the right edge
            position.x += CGFloat(220 * deltaTime)
            stolen.position = CGPoint(x: position.x, y: position.y + 40)
            return
        }

        guard let target = targetItem, target.parent != nil else { return }
        let dx = target.position.x - position.x
        let dy = target.position.y - position.y
        let dist = hypot(dx, dy)
        guard dist > 1 else { return }
        let speed: CGFloat = 180
        position.x += (dx / dist) * speed * CGFloat(deltaTime)
        position.y += (dy / dist) * speed * CGFloat(deltaTime)
    }

    func grab(_ item: Item) {
        guard stolenItem == nil else { return }
        item.removeFromParent()
        stolenItem = item
        item.physicsBody = nil
        addChild(item)
        item.position = CGPoint(x: 0, y: 40)
        targetItem = nil
    }
}
