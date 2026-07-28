//
//  GameViewController.swift
//  Outrage_Odyssey_Project
//
//  Created by Jeremias Rodriguez on 7/16/26.
//

import UIKit
import SpriteKit

class GameViewController: UIViewController {

    private var didPresentScene = false

    override func loadView() {
        view = GameSceneHost.makeConfiguredSKView()
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()

        guard !didPresentScene,
              let skView = view as? SKView,
              skView.bounds.width > 0,
              skView.bounds.height > 0 else {
            return
        }

        didPresentScene = true
        GameSceneHost.presentMenu(in: skView, size: skView.bounds.size)
    }

    override var supportedInterfaceOrientations: UIInterfaceOrientationMask {
        .portrait
    }

    override var prefersStatusBarHidden: Bool {
        true
    }
}
