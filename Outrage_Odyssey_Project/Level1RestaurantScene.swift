import SpriteKit

class Level1RestaurantScene: LevelScene {
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        backgroundColor = .orange // diner vibe
        
        // Spawn NPCs
        let waiter = NPC(type: "waiter")
        waiter.position = CGPoint(x: size.width * 0.6, y: size.height * 0.3)
        addChild(waiter)
        
        // Spawn items
        let fries = Item(value: 10)
        fries.position = CGPoint(x: size.width * 0.7, y: size.height * 0.4)
        addChild(fries)
        
        // More NPCs/items in other levels
    }
    
    // Add venue-specific: e.g., more tables to destroy in Outburst
}