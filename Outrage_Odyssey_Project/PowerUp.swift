import SpriteKit

class PowerUp: SKSpriteNode {
    var type: String // "lawyer", etc.
    
    init(type: String) {
        self.type = type
        super.init(texture: nil, color: .purple, size: CGSize(width: 40, height: 40))
        // Activate on tap: e.g., freeze NPCs
    }
    
    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}