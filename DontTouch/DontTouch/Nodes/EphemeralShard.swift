import SpriteKit

// MARK: - Shard Taxonomy

enum ShardTaxonomy: CaseIterable {
    case mundane
    case pursuer
    case drifter
    case spinner

    var assetDesignation: String {
        switch self {
        case .mundane: return "obstacle_normal"
        case .pursuer: return "obstacle_tracker"
        case .drifter: return "obstacle_float"
        case .spinner: return "obstacle_rotate"
        }
    }

    var intrinsicVelocity: CGFloat {
        switch self {
        case .mundane: return ArcaneConstants.shardBaseMagnitude
        case .pursuer: return ArcaneConstants.shardTrackerMagnitude
        case .drifter: return ArcaneConstants.shardFloaterMagnitude
        case .spinner: return ArcaneConstants.shardSpinnerMagnitude
        }
    }
}

// MARK: - Ephemeral Shard

final class EphemeralShard: SKNode {

    let taxonomy: ShardTaxonomy
    private let vesselSprite: SKSpriteNode
    private let shardRadius: CGFloat
    private var wanderAngle: CGFloat = 0
    private var spinAnchor: CGPoint?
    private var spinOrbitRadius: CGFloat = 0
    private var spinAngle: CGFloat = 0
    private var velocityCoefficient: CGFloat = 1.0

    // MARK: - Genesis

    init(classification: ShardTaxonomy, radius: CGFloat = ArcaneConstants.shardSpawnRadius, scaleFactor: CGFloat = 1.0) {
        self.taxonomy = classification
        self.shardRadius = radius * scaleFactor
        self.vesselSprite = SKSpriteNode(imageNamed: classification.assetDesignation)
        super.init()
        forgeAppearance(scaleFactor: scaleFactor)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Fabrication

    private func forgeAppearance(scaleFactor: CGFloat) {
        let diameter = shardRadius * 2
        vesselSprite.size = CGSize(width: diameter, height: diameter)
        vesselSprite.zPosition = 1
        addChild(vesselSprite)

        inscribePhysicsContour()
        wanderAngle = CGFloat.random(in: 0...(CGFloat.pi * 2))
        zPosition = ArcaneConstants.shardDepth

        let emergence = SKAction.sequence([
            SKAction.scale(to: 0.01, duration: 0),
            SKAction.scale(to: 1.0, duration: 0.3)
        ])
        run(emergence)
    }

    private func inscribePhysicsContour() {
        let corpus = SKPhysicsBody(circleOfRadius: shardRadius * 0.8)
        corpus.categoryBitMask = ArcaneConstants.shardCategory
        corpus.contactTestBitMask = ArcaneConstants.vagrantCategory
        corpus.collisionBitMask = 0
        corpus.isDynamic = false
        corpus.affectedByGravity = false
        physicsBody = corpus
    }

    // MARK: - Spinner Anchor

    func designateSpinAnchor(_ anchor: CGPoint, orbitRadius: CGFloat) {
        spinAnchor = anchor
        spinOrbitRadius = orbitRadius
        spinAngle = CGFloat.random(in: 0...(CGFloat.pi * 2))
    }

    // MARK: - Velocity Modulation

    func amplifyVelocity(coefficient: CGFloat) {
        velocityCoefficient = coefficient
    }

    // MARK: - Kinetic Evolution

    func evolveTrajectory(deltaEpoch: TimeInterval, playerLocus: CGPoint, canvasExtent: CGSize) {
        let speed = taxonomy.intrinsicVelocity * velocityCoefficient * CGFloat(deltaEpoch)

        switch taxonomy {
        case .mundane:
            evolveMundane(speed: speed)
        case .pursuer:
            evolvePursuer(speed: speed, playerLocus: playerLocus)
        case .drifter:
            evolveDrifter(speed: speed, deltaEpoch: deltaEpoch)
        case .spinner:
            evolveSpinner(speed: speed, deltaEpoch: deltaEpoch)
        }

        constrainToCanvas(extent: canvasExtent)
    }

    private func evolveMundane(speed: CGFloat) {
        let dx = cos(wanderAngle) * speed
        let dy = sin(wanderAngle) * speed
        position = CGPoint(x: position.x + dx, y: position.y + dy)
    }

    private func evolvePursuer(speed: CGFloat, playerLocus: CGPoint) {
        let delta = CGVector(
            dx: playerLocus.x - position.x,
            dy: playerLocus.y - position.y
        )
        let magnitude = sqrt(delta.dx * delta.dx + delta.dy * delta.dy)
        guard magnitude > 0 else { return }

        let normalized = CGVector(dx: delta.dx / magnitude, dy: delta.dy / magnitude)
        position = CGPoint(
            x: position.x + normalized.dx * speed,
            y: position.y + normalized.dy * speed
        )
    }

    private func evolveDrifter(speed: CGFloat, deltaEpoch: TimeInterval) {
        wanderAngle += CGFloat.random(in: -1.5...1.5) * CGFloat(deltaEpoch)
        let dx = cos(wanderAngle) * speed
        let dy = sin(wanderAngle) * speed
        position = CGPoint(x: position.x + dx, y: position.y + dy)
    }

    private func evolveSpinner(speed: CGFloat, deltaEpoch: TimeInterval) {
        guard let anchor = spinAnchor else {
            evolveMundane(speed: speed)
            return
        }
        spinAngle += 1.5 * velocityCoefficient * CGFloat(deltaEpoch)
        position = CGPoint(
            x: anchor.x + cos(spinAngle) * spinOrbitRadius,
            y: anchor.y + sin(spinAngle) * spinOrbitRadius
        )
    }

    // MARK: - Boundary Enforcement

    private func constrainToCanvas(extent: CGSize) {
        let margin = shardRadius
        var rebounded = false

        if position.x < margin {
            position.x = margin
            wanderAngle = CGFloat.pi - wanderAngle
            rebounded = true
        } else if position.x > extent.width - margin {
            position.x = extent.width - margin
            wanderAngle = CGFloat.pi - wanderAngle
            rebounded = true
        }

        if position.y < margin {
            position.y = margin
            wanderAngle = -wanderAngle
            rebounded = true
        } else if position.y > extent.height - margin {
            position.y = extent.height - margin
            wanderAngle = -wanderAngle
            rebounded = true
        }

        if rebounded {
            wanderAngle += CGFloat.random(in: -0.3...0.3)
        }
    }
}
