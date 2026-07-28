//
//  NPC.swift
//  Outrage_Odyssey_Project
//

import SpriteKit

enum NPCKind: String {
    case waiter
    case manager
    case security
    case patron
}

class NPC: SKSpriteNode {
    let kind: NPCKind
    var interactCount = 0
    var isFrozen = false
    var maxInteractions = 2

    var type: String { kind.rawValue }

    init(kind: NPCKind) {
        self.kind = kind
        let color: UIColor
        switch kind {
        case .waiter: color = .systemBlue
        case .manager: color = .systemIndigo
        case .security: color = .systemRed
        case .patron: color = .systemTeal
        }

        super.init(texture: nil, color: color, size: CGSize(width: 60, height: 120))
        name = "npc"

        let label = SKLabelNode(text: kind.rawValue.capitalized)
        label.fontSize = 12
        label.fontColor = .white
        label.verticalAlignmentMode = .center
        addChild(label)

        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = kind == .security
        physicsBody?.affectedByGravity = kind == .security
        physicsBody?.allowsRotation = false
        physicsBody?.categoryBitMask = kind == .security
            ? PhysicsCategory.security.rawValue
            : PhysicsCategory.npc.rawValue
        physicsBody?.collisionBitMask = PhysicsCategory.ground.rawValue
        physicsBody?.contactTestBitMask = PhysicsCategory.player.rawValue
    }

    convenience init(type: String) {
        self.init(kind: NPCKind(rawValue: type) ?? .patron)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var canTalk: Bool {
        kind != .security && interactCount < maxInteractions && !isFrozen
    }
}
