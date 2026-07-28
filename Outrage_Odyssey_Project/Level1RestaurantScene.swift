//
//  Level1RestaurantScene.swift
//  Outrage_Odyssey_Project
//

import SpriteKit

class Level1RestaurantScene: LevelScene {
    override func didMove(to view: SKView) {
        super.didMove(to: view)
        backgroundColor = UIColor(red: 0.85, green: 0.45, blue: 0.2, alpha: 1)

        let title = SKLabelNode(text: "Diner — Level 1")
        title.name = "levelBanner"
        title.fontSize = 18
        title.fontColor = .white
        title.position = CGPoint(x: size.width / 2, y: size.height - hudTopInset - 90)
        title.zPosition = 40
        addChild(title)
        title.run(.sequence([
            .wait(forDuration: 5),
            .fadeOut(withDuration: 0.4),
            .removeFromParent()
        ]))

        // Tables / props for Outburst chaos
        for i in 0..<4 {
            let table = SKSpriteNode(color: .brown, size: CGSize(width: 70, height: 40))
            table.name = "prop"
            table.position = CGPoint(x: size.width * 0.35 + CGFloat(i) * 90, y: 90)
            table.zPosition = 2
            addChild(table)
        }

        // Staff
        let waiter = NPC(kind: .waiter)
        waiter.position = CGPoint(x: size.width * 0.55, y: size.height * 0.28)
        addChild(waiter)

        let waiter2 = NPC(kind: .waiter)
        waiter2.position = CGPoint(x: size.width * 0.75, y: size.height * 0.28)
        addChild(waiter2)

        let manager = NPC(kind: .manager)
        manager.position = CGPoint(x: size.width * 0.4, y: size.height * 0.28)
        manager.maxInteractions = 3
        addChild(manager)

        // Starter loot on counters
        let fries = Item(value: 15, name: "Fries")
        fries.position = CGPoint(x: size.width * 0.65, y: size.height * 0.38)
        addChild(fries)

        let drink = Item(value: 25, name: "Drink")
        drink.position = CGPoint(x: size.width * 0.8, y: size.height * 0.38)
        addChild(drink)

        let purse = Item(value: 40, name: "Tip Jar")
        purse.position = CGPoint(x: size.width * 0.3, y: size.height * 0.38)
        addChild(purse)

        flashBanner("Tap staff · swipe to move · slight incoming", color: .white)
    }
}
