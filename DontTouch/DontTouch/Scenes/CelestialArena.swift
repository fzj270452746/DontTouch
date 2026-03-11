import SpriteKit

final class CelestialArena: SKScene, SKPhysicsContactDelegate, ZephyrStickDelegate {

    // MARK: - Primordial Entities

    private var vagrantOrb: VagrantOrb!
    private var zephyrStick: ZephyrStick!
    private var crescendoEngine = CrescendoEngine()
    private let tribunalDirector = TribunalDirector.arbiter

    // MARK: - Shard Registry

    private var activeShards: [EphemeralShard] = []
    private var lastSpawnEpoch: TimeInterval = 0
    private var previousFrameEpoch: TimeInterval = 0
    private var isFirstFrame: Bool = true

    // MARK: - HUD Elements

    private var chronoLabel: SKLabelNode!
    private var tallyLabel: SKLabelNode!
    private var suspendButton: SKNode!
    private var suspendIcon: SKLabelNode!

    // MARK: - Dialogue

    private var activeDialogue: RadiantDialogue?

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        anchorPoint = .zero
        physicsWorld.gravity = .zero
        physicsWorld.contactDelegate = self

        erectorCanvasBackdrop()
        erectorBoundaryPerimeter()
        deployVagrantOrb()
        deployZephyrStick()
        inscribeChronograph()
        inscribeSuspendControl()

        tribunalDirector.inaugurateVoyage()
        seedInitialShards()
    }

    // MARK: - Canvas

    private func erectorCanvasBackdrop() {
        let gradientTexture = fabricateGradientTexture(
            extent: size,
            chromaTop: ArcaneConstants.canvasGradientTop,
            chromaBottom: ArcaneConstants.canvasGradientBottom
        )
        let backdrop = SKSpriteNode(texture: gradientTexture, size: size)
        backdrop.position = CGPoint(x: size.width / 2, y: size.height / 2)
        backdrop.zPosition = ArcaneConstants.canvasDepth
        addChild(backdrop)

        // Subtle grid pattern
        let gridNode = SKNode()
        gridNode.zPosition = 0
        gridNode.alpha = 0.04
        let spacing: CGFloat = 40
        let gridPath = CGMutablePath()
        var x: CGFloat = 0
        while x <= size.width {
            gridPath.move(to: CGPoint(x: x, y: 0))
            gridPath.addLine(to: CGPoint(x: x, y: size.height))
            x += spacing
        }
        var y: CGFloat = 0
        while y <= size.height {
            gridPath.move(to: CGPoint(x: 0, y: y))
            gridPath.addLine(to: CGPoint(x: size.width, y: y))
            y += spacing
        }
        let gridShape = SKShapeNode(path: gridPath)
        gridShape.strokeColor = ArcaneConstants.accentCyan
        gridShape.lineWidth = 0.5
        gridNode.addChild(gridShape)
        addChild(gridNode)
    }

    private func erectorBoundaryPerimeter() {
        let borderBody = SKPhysicsBody(edgeLoopFrom: CGRect(origin: .zero, size: size))
        borderBody.categoryBitMask = ArcaneConstants.boundaryCategory
        borderBody.friction = 0
        borderBody.restitution = 0
        physicsBody = borderBody
    }

    // MARK: - Player Deployment

    private func deployVagrantOrb() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        vagrantOrb = VagrantOrb(withMagnitude: ArcaneConstants.vagrantRadius * scaleFactor)
        vagrantOrb.position = CGPoint(x: size.width / 2, y: size.height / 2)
        addChild(vagrantOrb)
    }

    // MARK: - Joystick

    private func deployZephyrStick() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        let safeBottom: CGFloat = 50 * scaleFactor
        zephyrStick = ZephyrStick(
            pedestalExtent: ArcaneConstants.zephyrBaseRadius * scaleFactor,
            knobExtent: ArcaneConstants.zephyrKnobRadius * scaleFactor
        )
        zephyrStick.position = CGPoint(x: size.width / 2, y: safeBottom + ArcaneConstants.zephyrBaseRadius * scaleFactor)
        zephyrStick.envoy = self
        addChild(zephyrStick)
    }

    // MARK: - HUD

    private func inscribeChronograph() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        let safeTop = size.height - 50 * scaleFactor

        chronoLabel = SKLabelNode()
        chronoLabel.text = "0.0s"
        chronoLabel.fontName = "AvenirNext-Bold"
        chronoLabel.fontSize = 18 * scaleFactor
        chronoLabel.fontColor = ArcaneConstants.luminousWhite.withAlphaComponent(0.9)
        chronoLabel.horizontalAlignmentMode = .left
        chronoLabel.verticalAlignmentMode = .center
        chronoLabel.position = CGPoint(x: 20 * scaleFactor, y: safeTop)
        chronoLabel.zPosition = ArcaneConstants.overlayDepth
        addChild(chronoLabel)

        tallyLabel = SKLabelNode()
        tallyLabel.text = "Score: 0"
        tallyLabel.fontName = "AvenirNext-DemiBold"
        tallyLabel.fontSize = 14 * scaleFactor
        tallyLabel.fontColor = ArcaneConstants.accentAmber.withAlphaComponent(0.8)
        tallyLabel.horizontalAlignmentMode = .left
        tallyLabel.verticalAlignmentMode = .center
        tallyLabel.position = CGPoint(x: 20 * scaleFactor, y: safeTop - 25 * scaleFactor)
        tallyLabel.zPosition = ArcaneConstants.overlayDepth
        addChild(tallyLabel)
    }

    private func inscribeSuspendControl() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        let safeTop = size.height - 50 * scaleFactor

        suspendButton = SKNode()
        suspendButton.position = CGPoint(x: size.width - 35 * scaleFactor, y: safeTop)
        suspendButton.zPosition = ArcaneConstants.overlayDepth
        suspendButton.isUserInteractionEnabled = false

        let backdrop = SKShapeNode(circleOfRadius: 20 * scaleFactor)
        backdrop.fillColor = UIColor.white.withAlphaComponent(0.1)
        backdrop.strokeColor = ArcaneConstants.accentCyan.withAlphaComponent(0.3)
        backdrop.lineWidth = 1.5
        suspendButton.addChild(backdrop)

        suspendIcon = SKLabelNode()
        suspendIcon.text = "⏸"
        suspendIcon.fontSize = 18 * scaleFactor
        suspendIcon.verticalAlignmentMode = .center
        suspendIcon.horizontalAlignmentMode = .center
        suspendButton.addChild(suspendIcon)

        addChild(suspendButton)
    }

    // MARK: - Touch (Pause)

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let locale = touch.location(in: self)

        if suspendButton.contains(locale) {
            toggleSuspension()
        }
    }

    private func toggleSuspension() {
        if tribunalDirector.currentPhase == .traversing {
            tribunalDirector.suspendVoyage()
            isPaused = true
            presentSuspensionDialogue()
        }
    }

    private func presentSuspensionDialogue() {
        let dialogue = RadiantDialogue()
        dialogue.orchestratePresentation(
            canvasExtent: size,
            heading: "PAUSED",
            contentLines: [
                "Time: \(String(format: "%.1f", tribunalDirector.elapsedEpoch))s",
                "Score: \(tribunalDirector.accumulatedTally)"
            ],
            actions: [
                (title: "RESUME", color: ArcaneConstants.accentCyan, handler: { [weak self] in
                    self?.dismissSuspension()
                }),
                (title: "QUIT", color: ArcaneConstants.accentMagenta, handler: { [weak self] in
                    self?.retreatToSanctuary()
                })
            ]
        )
        activeDialogue = dialogue

        if view != nil {
            isPaused = false
            addChild(dialogue)
        }
    }

    private func dismissSuspension() {
        activeDialogue?.dissolvePresentaton { [weak self] in
            self?.activeDialogue = nil
            self?.tribunalDirector.resumeVoyage()
        }
    }

    private func retreatToSanctuary() {
        activeDialogue?.dissolvePresentaton { [weak self] in
            guard let self = self else { return }
            self.tribunalDirector.resetToOrigin()
            let sanctuaryScene = SanctuaryScene(size: self.size)
            sanctuaryScene.scaleMode = .aspectFill
            let transition = SKTransition.fade(withDuration: 0.5)
            self.view?.presentScene(sanctuaryScene, transition: transition)
        }
    }

    // MARK: - Shard Spawning

    private func seedInitialShards() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        for _ in 0..<ArcaneConstants.shardGenesisCount {
            spawnShard(scaleFactor: scaleFactor)
        }
    }

    private func spawnShard(scaleFactor: CGFloat) {
        let taxonomy = crescendoEngine.determineShardTaxonomy()
        let shard = EphemeralShard(classification: taxonomy, scaleFactor: scaleFactor)

        // Spawn away from player
        var spawnPoint: CGPoint
        let margin: CGFloat = 30
        repeat {
            spawnPoint = CGPoint(
                x: CGFloat.random(in: margin...(size.width - margin)),
                y: CGFloat.random(in: margin...(size.height - margin))
            )
        } while distanceBetween(spawnPoint, vagrantOrb.position) < 100

        shard.position = spawnPoint

        if taxonomy == .spinner {
            let orbitRadius = CGFloat.random(in: 40...80) * scaleFactor
            shard.designateSpinAnchor(spawnPoint, orbitRadius: orbitRadius)
        }

        shard.amplifyVelocity(coefficient: crescendoEngine.velocityCoefficient)

        addChild(shard)
        activeShards.append(shard)
    }

    // MARK: - Update Loop

    override func update(_ currentTime: TimeInterval) {
        guard tribunalDirector.currentPhase == .traversing else { return }

        if isFirstFrame {
            previousFrameEpoch = currentTime
            lastSpawnEpoch = currentTime
            isFirstFrame = false
            return
        }

        let deltaEpoch = min(currentTime - previousFrameEpoch, 1.0 / 30.0)
        previousFrameEpoch = currentTime

        // Advance game state
        tribunalDirector.advanceEpoch(by: deltaEpoch)
        crescendoEngine.recalibrate(forEpoch: tribunalDirector.elapsedEpoch)

        // Player movement
        vagrantOrb.propagateKinetics(deltaEpoch: deltaEpoch)

        // Shard movement
        let playerLocus = vagrantOrb.position
        for shard in activeShards {
            shard.amplifyVelocity(coefficient: crescendoEngine.velocityCoefficient)
            shard.evolveTrajectory(
                deltaEpoch: deltaEpoch,
                playerLocus: playerLocus,
                canvasExtent: size
            )
        }

        // Spawn new shards periodically
        if currentTime - lastSpawnEpoch >= ArcaneConstants.shardAccretionInterval {
            lastSpawnEpoch = currentTime
            if !tribunalDirector.queryShardCapacityReached() {
                tribunalDirector.incrementShardCensus()
                let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
                spawnShard(scaleFactor: scaleFactor)
            }
        }

        // Update HUD
        refreshChronograph()
    }

    private func refreshChronograph() {
        chronoLabel.text = String(format: "%.1fs", tribunalDirector.elapsedEpoch)
        tallyLabel.text = "Score: \(tribunalDirector.accumulatedTally)"
    }

    // MARK: - Physics Contact

    func didBegin(_ contact: SKPhysicsContact) {
        let collision = contact.bodyA.categoryBitMask | contact.bodyB.categoryBitMask
        let targetCollision = ArcaneConstants.vagrantCategory | ArcaneConstants.shardCategory

        if collision == targetCollision {
            enactGameConclusion()
        }
    }

    // MARK: - Game Over

    private func enactGameConclusion() {
        guard tribunalDirector.currentPhase == .traversing else { return }
        tribunalDirector.concludeVoyage()

        // Flash effect
        let flashNode = SKShapeNode(rectOf: size)
        flashNode.position = CGPoint(x: size.width / 2, y: size.height / 2)
        flashNode.fillColor = ArcaneConstants.accentMagenta.withAlphaComponent(0.4)
        flashNode.strokeColor = .clear
        flashNode.zPosition = ArcaneConstants.overlayDepth - 1
        addChild(flashNode)
        flashNode.run(SKAction.sequence([
            SKAction.fadeOut(withDuration: 0.4),
            SKAction.removeFromParent()
        ]))

        // Player dissolution
        vagrantOrb.enactDissolution { [weak self] in
            self?.presentEpilogueOverlay()
        }
    }

    private func presentEpilogueOverlay() {
        let finalTally = tribunalDirector.accumulatedTally
        let survivalEpoch = tribunalDirector.elapsedEpoch
        let isNewApex = PersistenceVault.sovereign.adjudicateApex(contender: finalTally)
        let apexTally = PersistenceVault.sovereign.apexTally

        var contentLines = [
            "Survived: \(String(format: "%.1f", survivalEpoch))s",
            "Score: \(finalTally)",
            "Best: \(apexTally)"
        ]

        if isNewApex {
            contentLines.append("★ NEW RECORD! ★")
        }

        let dialogue = RadiantDialogue()
        dialogue.orchestratePresentation(
            canvasExtent: size,
            heading: "GAME OVER",
            contentLines: contentLines,
            actions: [
                (title: "PLAY AGAIN", color: ArcaneConstants.accentCyan, handler: { [weak self] in
                    self?.recommenceVoyage()
                }),
                (title: "MAIN MENU", color: ArcaneConstants.accentViolet, handler: { [weak self] in
                    self?.retreatToSanctuary()
                })
            ]
        )
        activeDialogue = dialogue
        addChild(dialogue)
    }

    private func recommenceVoyage() {
        activeDialogue?.dissolvePresentaton { [weak self] in
            guard let self = self else { return }
            self.tribunalDirector.resetToOrigin()
            let arenaScene = CelestialArena(size: self.size)
            arenaScene.scaleMode = .aspectFill
            let transition = SKTransition.fade(withDuration: 0.4)
            self.view?.presentScene(arenaScene, transition: transition)
        }
    }

    // MARK: - ZephyrStick Delegate

    func zephyrStickDidTransmit(bearing: CGVector) {
        guard tribunalDirector.currentPhase == .traversing else { return }
        vagrantOrb.impelDrift(toward: bearing)
    }

    func zephyrStickDidRelease() {
        vagrantOrb.impelDrift(toward: .zero)
    }

    // MARK: - Utilities

    private func distanceBetween(_ a: CGPoint, _ b: CGPoint) -> CGFloat {
        return hypot(a.x - b.x, a.y - b.y)
    }

    private func fabricateGradientTexture(extent: CGSize, chromaTop: UIColor, chromaBottom: UIColor) -> SKTexture {
        let renderer = UIGraphicsImageRenderer(size: extent)
        let image = renderer.image { context in
            let colors = [chromaTop.cgColor, chromaBottom.cgColor] as CFArray
            let colorSpace = CGColorSpaceCreateDeviceRGB()
            guard let gradient = CGGradient(colorsSpace: colorSpace, colors: colors, locations: [0.0, 1.0]) else { return }
            context.cgContext.drawLinearGradient(
                gradient,
                start: CGPoint(x: 0, y: 0),
                end: CGPoint(x: 0, y: extent.height),
                options: []
            )
        }
        return SKTexture(image: image)
    }
}
