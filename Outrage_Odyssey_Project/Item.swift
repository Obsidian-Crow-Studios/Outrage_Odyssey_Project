//
//  Item.swift
//  Outrage_Odyssey_Project
//

import SpriteKit

class Item: SKSpriteNode {
    var value: Int
    var itemName: String

    init(value: Int, name: String = "Loot") {
        self.value = value
        self.itemName = name
        super.init(texture: nil, color: .systemYellow, size: CGSize(width: 36, height: 36))
        self.name = "item"

        let label = SKLabelNode(text: "$\(value)")
        label.fontSize = 12
        label.fontName = "Helvetica-Bold"
        label.fontColor = .black
        label.verticalAlignmentMode = .center
        label.horizontalAlignmentMode = .center
        label.zPosition = 1
        addChild(label)

        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.categoryBitMask = PhysicsCategory.item.rawValue
        physicsBody?.collisionBitMask = PhysicsCategory.ground.rawValue
        physicsBody?.contactTestBitMask = PhysicsCategory.player.rawValue | PhysicsCategory.thief.rawValue
        physicsBody?.isDynamic = true
        physicsBody?.restitution = 0.35
        physicsBody?.allowsRotation = true
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
