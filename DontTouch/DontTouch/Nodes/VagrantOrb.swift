import SpriteKit

final class VagrantOrb: SKNode {

    // MARK: - Sigils

    private let vesselSprite: SKSpriteNode
    private let halationGlow: SKEffectNode
    private var trailEmitter: SKEmitterNode?

    // MARK: - Provenance

    private let orbRadius: CGFloat
    private var motionVector: CGVector = .zero

    // MARK: - Genesis

    init(withMagnitude magnitude: CGFloat) {
        self.orbRadius = magnitude
        self.vesselSprite = SKSpriteNode(imageNamed: "player_dot")
        self.halationGlow = SKEffectNode()
        super.init()
        assembleConstellation()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Fabrication

    private func assembleConstellation() {
        let diameter = orbRadius * 2
        vesselSprite.size = CGSize(width: diameter, height: diameter)
        vesselSprite.zPosition = 1

        halationGlow.shouldRasterize = true
        halationGlow.filter = nil
        halationGlow.addChild(vesselSprite)
        addChild(halationGlow)

        inscribePhysicsPerimeter()
        kindleAura()

        zPosition = ArcaneConstants.vagrantDepth
    }

    private func inscribePhysicsPerimeter() {
        let corpus = SKPhysicsBody(circleOfRadius: orbRadius * 0.8)
        corpus.categoryBitMask = ArcaneConstants.vagrantCategory
        corpus.contactTestBitMask = ArcaneConstants.shardCategory
        corpus.collisionBitMask = ArcaneConstants.boundaryCategory
        corpus.isDynamic = true
        corpus.allowsRotation = false
        corpus.affectedByGravity = false
        corpus.friction = 0
        corpus.restitution = 0
        corpus.linearDamping = 5.0
        physicsBody = corpus
    }

    private func kindleAura() {
        let glowNode = SKShapeNode(circleOfRadius: orbRadius * 1.4)
        glowNode.fillColor = ArcaneConstants.accentCyan.withAlphaComponent(0.15)
        glowNode.strokeColor = .clear
        glowNode.zPosition = -1

        let pulsation = SKAction.sequence([
            SKAction.fadeAlpha(to: 0.3, duration: 0.8),
            SKAction.fadeAlpha(to: 0.1, duration: 0.8)
        ])
        glowNode.run(SKAction.repeatForever(pulsation))
        addChild(glowNode)
    }

    // MARK: - Locomotion

    func impelDrift(toward bearing: CGVector) {
        motionVector = bearing
    }

    func propagateKinetics(deltaEpoch: TimeInterval) {
        guard let corpus = physicsBody else { return }
        let speed = ArcaneConstants.vagrantDriftSpeed
        corpus.velocity = CGVector(
            dx: motionVector.dx * speed,
            dy: motionVector.dy * speed
        )
    }

    // MARK: - Dissolution

    func enactDissolution(culmination: @escaping () -> Void) {
        physicsBody?.categoryBitMask = 0
        physicsBody?.contactTestBitMask = 0

        let expansion = SKAction.scale(to: 2.0, duration: 0.3)
        let evanescence = SKAction.fadeOut(withDuration: 0.3)
        let cluster = SKAction.group([expansion, evanescence])

        run(cluster) {
            self.removeFromParent()
            culmination()
        }
    }
}
