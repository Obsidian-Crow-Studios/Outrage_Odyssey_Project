//
//  PowerUp.swift
//  Outrage_Odyssey_Project
//

import SpriteKit

enum PowerUpType: String {
    case lawyer
}

class PowerUp: SKSpriteNode {
    let powerType: PowerUpType

    var type: String { powerType.rawValue }

    init(type: PowerUpType) {
        self.powerType = type
        super.init(texture: nil, color: .systemPurple, size: CGSize(width: 44, height: 44))
        name = "powerUp"

        let label = SKLabelNode(text: type == .lawyer ? "Lawyer" : type.rawValue)
        label.fontSize = 10
        label.fontName = "Helvetica-Bold"
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        addChild(label)

        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = false
        physicsBody?.categoryBitMask = PhysicsCategory.powerUp.rawValue
        physicsBody?.contactTestBitMask = PhysicsCategory.player.rawValue
    }

    convenience init(type: String) {
        self.init(type: PowerUpType(rawValue: type) ?? .lawyer)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
