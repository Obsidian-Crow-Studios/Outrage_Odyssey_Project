//
//  ContentView.swift
//  Outrage_Odyssey_Project
//
//  SwiftUI wrapper for Xcode Canvas previews of the SpriteKit game.
//

import SwiftUI
import SpriteKit

struct ContentView: View {
    var body: some View {
        GeometryReader { geometry in
            SpriteKitGameView(sceneSize: geometry.size)
        }
        .ignoresSafeArea()
    }
}

private struct SpriteKitGameView: UIViewRepresentable {
    let sceneSize: CGSize

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> SKView {
        GameSceneHost.makeConfiguredSKView()
    }

    func updateUIView(_ uiView: SKView, context: Context) {
        let size = resolvedSize(for: uiView)
        guard !context.coordinator.didPresent,
              size.width > 0,
              size.height > 0 else {
            return
        }

        context.coordinator.didPresent = true
        GameSceneHost.presentMenu(in: uiView, size: size)
    }

    private func resolvedSize(for uiView: SKView) -> CGSize {
        if sceneSize.width > 0, sceneSize.height > 0 {
            return sceneSize
        }
        return uiView.bounds.size
    }

    final class Coordinator {
        var didPresent = false
    }
}

#Preview("Menu Scene") {
    ContentView()
}

