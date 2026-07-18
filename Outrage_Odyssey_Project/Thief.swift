import SpriteKit

class Thief: SKSpriteNode {
    init() {
        super.init(texture: nil, color: .gray, size: CGSize(width: 50, height: 100))
        physicsBody = SKPhysicsBody(rectangleOf: size)
        physicsBody?.categoryBitMask = PhysicsCategory.thief.rawValue
        physicsBody?.collisionBitMask = PhysicsCategory.player.rawValue
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}