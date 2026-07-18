import SpriteKit

class Player: SKSpriteNode {
    init() {
        let body = SKShapeNode(circleOfRadius: 40)
        body.fillColor = UIColor(red: 198/255, green: 134/255, blue: 66/255, alpha: 1) // lighter tan
        body.strokeColor = .black
        
        super.init(texture: nil, color: .clear, size: CGSize(width: 80, height: 160))
        addChild(body)
        
        // Hair placeholder
        let hair = SKShapeNode(rectOf: CGSize(width: 60, height: 80))
        hair.fillColor = .purple // burgundy-ish
        hair.position = CGPoint(x: 0, y: 60)
        addChild(hair)
        
        physicsBody = SKPhysicsBody(circleOfRadius: 40)
        physicsBody?.categoryBitMask = PhysicsCategory.player.rawValue
        physicsBody?.collisionBitMask = PhysicsCategory.ground.rawValue | PhysicsCategory.npc.rawValue
        physicsBody?.contactTestBitMask = PhysicsCategory.item.rawValue | PhysicsCategory.thief.rawValue
        physicsBody?.allowsRotation = false
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}