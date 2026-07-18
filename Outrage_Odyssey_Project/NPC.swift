import SpriteKit

class NPC: SKSpriteNode {
    var type: String // waiter, manager, etc.
    
    init(type: String) {
        self.type = type
        super.init(texture: nil, color: .blue, size: CGSize(width: 60, height: 120))
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.isDynamic = false
        physicsBody?.categoryBitMask = PhysicsCategory.npc.rawValue
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}