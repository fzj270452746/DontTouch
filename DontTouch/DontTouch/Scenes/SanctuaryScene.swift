import SpriteKit

final class SanctuaryScene: SKScene {

    // MARK: - Constellation

    private var titleLabel: SKLabelNode!
    private var subtitleLabel: SKLabelNode!
    private var commenceButton: LuminousButton!
    private var tutorialButton: LuminousButton!
    private var settingsButton: LuminousButton!
    private var apexLabel: SKLabelNode!
    private var ambientShards: [EphemeralShard] = []
    private var activeDialogue: RadiantDialogue?
    private var versionLabel: SKLabelNode!

    // MARK: - Lifecycle

    override func didMove(to view: SKView) {
        anchorPoint = .zero
        erectorCanvasBackdrop()
        inscribeTitleBanner()
        deployCommenceButton()
        deployTutorialButton()
        deploySettingsButton()
        inscribeApexTally()
        inscribeVersionWatermark()
        spawnAmbientDecor()
    }

    // MARK: - Canvas Backdrop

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
    }

    // MARK: - Title

    private func inscribeTitleBanner() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)

        titleLabel = SKLabelNode()
        titleLabel.text = "DON'T TOUCH"
        titleLabel.fontName = "AvenirNext-Heavy"
        titleLabel.fontSize = 42 * scaleFactor
        titleLabel.fontColor = ArcaneConstants.luminousWhite
        titleLabel.horizontalAlignmentMode = .center
        titleLabel.verticalAlignmentMode = .center
        titleLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.72)
        titleLabel.zPosition = 20
        addChild(titleLabel)

        // Glow effect under title
        let glowLabel = SKLabelNode()
        glowLabel.text = "DON'T TOUCH"
        glowLabel.fontName = "AvenirNext-Heavy"
        glowLabel.fontSize = 42 * scaleFactor
        glowLabel.fontColor = ArcaneConstants.accentCyan.withAlphaComponent(0.3)
        glowLabel.horizontalAlignmentMode = .center
        glowLabel.verticalAlignmentMode = .center
        glowLabel.position = CGPoint(x: 0, y: -2)
        glowLabel.zPosition = -1
        titleLabel.addChild(glowLabel)

        // Subtle breathing animation
        let breathe = SKAction.sequence([
            SKAction.scale(to: 1.03, duration: 2.0),
            SKAction.scale(to: 1.0, duration: 2.0)
        ])
        titleLabel.run(SKAction.repeatForever(breathe))

        // Subtitle
        subtitleLabel = SKLabelNode()
        subtitleLabel.text = "Survive the Chaos"
        subtitleLabel.fontName = "AvenirNext-Medium"
        subtitleLabel.fontSize = 16 * scaleFactor
        subtitleLabel.fontColor = ArcaneConstants.accentCyan.withAlphaComponent(0.7)
        subtitleLabel.horizontalAlignmentMode = .center
        subtitleLabel.verticalAlignmentMode = .center
        subtitleLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.665)
        subtitleLabel.zPosition = 20
        addChild(subtitleLabel)
    }

    // MARK: - Commence Button

    private func deployCommenceButton() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        commenceButton = LuminousButton(
            inscription: "START GAME",
            extent: CGSize(width: 240 * scaleFactor, height: 56 * scaleFactor),
            chromaStart: ArcaneConstants.accentCyan,
            chromaEnd: ArcaneConstants.accentViolet
        )
        commenceButton.position = CGPoint(x: size.width / 2, y: size.height * 0.46)
        commenceButton.zPosition = 20
        commenceButton.bindActivation { [weak self] in
            self?.transitionToCelestialArena()
        }
        addChild(commenceButton)
    }

    // MARK: - Tutorial Button

    private func deployTutorialButton() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        tutorialButton = LuminousButton(
            inscription: "HOW TO PLAY",
            extent: CGSize(width: 240 * scaleFactor, height: 48 * scaleFactor),
            chromaStart: ArcaneConstants.accentViolet,
            chromaEnd: ArcaneConstants.accentCyan
        )
        tutorialButton.position = CGPoint(x: size.width / 2, y: size.height * 0.36)
        tutorialButton.zPosition = 20
        tutorialButton.bindActivation { [weak self] in
            self?.presentTutorialDialogue()
        }
        addChild(tutorialButton)
    }

    // MARK: - Settings Button

    private func deploySettingsButton() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        settingsButton = LuminousButton(
            inscription: "SETTINGS",
            extent: CGSize(width: 240 * scaleFactor, height: 48 * scaleFactor),
            chromaStart: ArcaneConstants.accentAmber.withAlphaComponent(0.8),
            chromaEnd: ArcaneConstants.accentAmber
        )
        settingsButton.position = CGPoint(x: size.width / 2, y: size.height * 0.27)
        settingsButton.zPosition = 20
        settingsButton.bindActivation { [weak self] in
            self?.presentSettingsDialogue()
        }
        addChild(settingsButton)
    }

    // MARK: - Apex Tally

    private func inscribeApexTally() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        let apex = PersistenceVault.sovereign.apexTally

        apexLabel = SKLabelNode()
        apexLabel.fontName = "AvenirNext-DemiBold"
        apexLabel.fontSize = 15 * scaleFactor
        apexLabel.fontColor = ArcaneConstants.accentAmber.withAlphaComponent(0.8)
        apexLabel.horizontalAlignmentMode = .center
        apexLabel.verticalAlignmentMode = .center
        apexLabel.position = CGPoint(x: size.width / 2, y: size.height * 0.54)
        apexLabel.zPosition = 20

        if apex > 0 {
            apexLabel.text = "BEST SCORE: \(apex)"
        } else {
            apexLabel.text = ""
        }
        addChild(apexLabel)
    }

    // MARK: - Version Watermark

    private func inscribeVersionWatermark() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        versionLabel = SKLabelNode()
        versionLabel.text = "v1.0"
        versionLabel.fontName = "AvenirNext-Regular"
        versionLabel.fontSize = 11 * scaleFactor
        versionLabel.fontColor = ArcaneConstants.luminousWhite.withAlphaComponent(0.25)
        versionLabel.horizontalAlignmentMode = .center
        versionLabel.verticalAlignmentMode = .center
        versionLabel.position = CGPoint(x: size.width / 2, y: 30 * scaleFactor)
        versionLabel.zPosition = 20
        addChild(versionLabel)
    }

    // MARK: - Tutorial Dialogue

    private func presentTutorialDialogue() {
        guard activeDialogue == nil else { return }

        let dialogue = RadiantDialogue()
        dialogue.orchestratePresentation(
            canvasExtent: size,
            heading: "HOW TO PLAY",
            contentLines: [
                "Use the joystick to move your orb.",
                "Avoid ALL objects on screen.",
                "Touch anything = Game Over!",
                "",
                "Obstacles spawn over time.",
                "Some will chase you.",
                "Some float randomly.",
                "Some spin in circles.",
                "",
                "Survive as long as you can!",
                "Score = Seconds x 10"
            ],
            actions: [
                (title: "GOT IT", color: ArcaneConstants.accentCyan, handler: { [weak self] in
                    self?.dismissActiveDialogue()
                })
            ]
        )
        activeDialogue = dialogue
        addChild(dialogue)
    }

    // MARK: - Settings Dialogue

    private func presentSettingsDialogue() {
        guard activeDialogue == nil else { return }

        let soundStatus = HarmonicsBridge.resonator.silenced ? "OFF" : "ON"

        let dialogue = RadiantDialogue()
        dialogue.orchestratePresentation(
            canvasExtent: size,
            heading: "SETTINGS",
            contentLines: [
                "Sound Effects: \(soundStatus)",
                "",
                "Best Score: \(PersistenceVault.sovereign.apexTally)"
            ],
            actions: [
                (title: "TOGGLE SOUND", color: ArcaneConstants.accentViolet, handler: { [weak self] in
                    HarmonicsBridge.resonator.toggleSilence()
                    self?.dismissActiveDialogue()
                    // Re-open with updated state
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) {
                        self?.presentSettingsDialogue()
                    }
                }),
                (title: "RESET SCORE", color: ArcaneConstants.accentMagenta, handler: { [weak self] in
                    PersistenceVault.sovereign.apexTally = 0
                    self?.apexLabel.text = ""
                    self?.dismissActiveDialogue()
                }),
                (title: "CLOSE", color: ArcaneConstants.accentCyan, handler: { [weak self] in
                    self?.dismissActiveDialogue()
                })
            ]
        )
        activeDialogue = dialogue
        addChild(dialogue)
    }

    // MARK: - Dialogue Dismissal

    private func dismissActiveDialogue() {
        activeDialogue?.dissolvePresentaton { [weak self] in
            self?.activeDialogue = nil
        }
    }

    // MARK: - Ambient Decoration

    private func spawnAmbientDecor() {
        let scaleFactor = ArcaneConstants.scaleFactor(forScene: size)
        for _ in 0..<8 {
            let taxonomy = ShardTaxonomy.allCases.randomElement() ?? .mundane
            let shard = EphemeralShard(classification: taxonomy, radius: 8, scaleFactor: scaleFactor)
            shard.position = CGPoint(
                x: CGFloat.random(in: 40...(size.width - 40)),
                y: CGFloat.random(in: 40...(size.height - 40))
            )
            shard.alpha = 0.3
            shard.zPosition = 2
            addChild(shard)
            ambientShards.append(shard)
        }
    }

    // MARK: - Update Loop

    override func update(_ currentTime: TimeInterval) {
        for shard in ambientShards {
            shard.evolveTrajectory(
                deltaEpoch: 1.0 / 60.0,
                playerLocus: CGPoint(x: size.width / 2, y: size.height / 2),
                canvasExtent: size
            )
        }
    }

    // MARK: - Scene Transition

    private func transitionToCelestialArena() {
        let arenaScene = CelestialArena(size: size)
        arenaScene.scaleMode = .aspectFill
        let transition = SKTransition.fade(withDuration: 0.6)
        view?.presentScene(arenaScene, transition: transition)
    }

    // MARK: - Gradient Utility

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
