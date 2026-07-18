import SpriteKit

class MenuScene: SKScene {
    override func didMove(to view: SKView) {
        backgroundColor = .black
        
        let title = SKLabelNode(text: "Outrage Odyssey")
        title.fontSize = 60
        title.fontColor = .orange
        title.position = CGPoint(x: size.width/2, y: size.height * 0.7)
        addChild(title)
        
        let start = SKLabelNode(text: "Start Game")
        start.fontSize = 40
        start.fontColor = .white
        start.position = CGPoint(x: size.width/2, y: size.height * 0.4)
        start.name = "start"
        addChild(start)
    }
    
    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let location = touch.location(in: self)
        let nodes = nodes(at: location)
        
        if nodes.contains(where: { $0.name == "start" }) {
            let level1 = Level1RestaurantScene(size: size)
            view?.presentScene(level1, transition: .fade(withDuration: 1.0))
        }
    }
}