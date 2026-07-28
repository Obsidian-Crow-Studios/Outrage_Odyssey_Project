//
//  Player.swift
//  Outrage_Odyssey_Project
//

import SpriteKit

enum JadaPose: String {
    case idle = "Jada_idle_handsHips"
    case idleAlt = "Jada_idle_armsCrossed"
    case point = "Jada_point"
    case angry = "Jada_angry_steam"
    case live = "Jada_crop_angry_live"
    case dress = "Jada_dress_idle"
}

class Player: SKSpriteNode {
    var isInvincible = false
    var moveTargetX: CGFloat?
    private(set) var pose: JadaPose = .idle

    init() {
        let texture = Self.texture(for: .idle) ?? SKTexture(imageNamed: "Jada")
        let aspect = texture.size().width > 0
            ? texture.size().height / texture.size().width
            : 2.4
        let width: CGFloat = 72
        super.init(texture: texture, color: .clear, size: CGSize(width: width, height: width * aspect))

        name = "player"
        physicsBody = SKPhysicsBody(rectangleOf: CGSize(width: 40, height: size.height * 0.85))
        physicsBody?.categoryBitMask = PhysicsCategory.player.rawValue
        physicsBody?.collisionBitMask = PhysicsCategory.ground.rawValue
        physicsBody?.contactTestBitMask =
            PhysicsCategory.item.rawValue
            | PhysicsCategory.thief.rawValue
            | PhysicsCategory.security.rawValue
            | PhysicsCategory.powerUp.rawValue
        physicsBody?.allowsRotation = false
        physicsBody?.restitution = 0
        physicsBody?.friction = 0.4
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static func texture(for pose: JadaPose) -> SKTexture? {
        let texture = SKTexture(imageNamed: pose.rawValue)
        return texture.size().width > 1 ? texture : nil
    }

    func setPose(_ pose: JadaPose) {
        guard pose != self.pose, let texture = Self.texture(for: pose) else { return }
        self.pose = pose
        let aspect = texture.size().height / max(texture.size().width, 1)
        size = CGSize(width: 72, height: 72 * aspect)
        self.texture = texture
    }

    /// Pick a pose from Heat / Live state.
    func syncPose(heat: CGFloat, isLive: Bool, isOutburst: Bool) {
        if isOutburst || (isLive && HeatTier.isViral(heat)) {
            setPose(.live)
        } else if HeatTier.isViral(heat) || isLive {
            setPose(.angry)
        } else if heat >= 30 {
            setPose(.point)
        } else {
            setPose(.idle)
        }
    }

    func updateMovement(deltaTime: TimeInterval) {
        guard let targetX = moveTargetX else { return }
        let dx = targetX - position.x
        if abs(dx) < 4 {
            moveTargetX = nil
            physicsBody?.velocity.dx = 0
            return
        }
        let speed: CGFloat = 280
        physicsBody?.velocity.dx = (dx > 0 ? 1 : -1) * speed
        xScale = dx < 0 ? -1 : 1
    }
}
