//
//  GameSceneHost.swift
//  Outrage_Odyssey_Project
//

import SpriteKit
import UIKit

final class GameSKView: SKView {
    override var canBecomeFocused: Bool {
        false
    }
}

enum GameSceneHost {
    static func makeConfiguredSKView() -> SKView {
        let view = GameSKView()
        view.ignoresSiblingOrder = true
        #if DEBUG
        view.showsFPS = true
        view.showsNodeCount = true
        #endif
        return view
    }

    static func presentMenu(in skView: SKView, size: CGSize) {
        let scene = MenuScene(size: size)
        scene.scaleMode = .aspectFill
        skView.presentScene(scene)
    }
}
