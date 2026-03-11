import SpriteKit

final class LuminousButton: SKNode {

    private let backdropNode: SKShapeNode
    private let captionLabel: SKLabelNode
    private let shimmerNode: SKShapeNode
    private var activationClosure: (() -> Void)?
    private let buttonExtent: CGSize

    // MARK: - Genesis

    init(inscription: String,
         extent: CGSize = CGSize(width: 220, height: 56),
         chromaStart: UIColor = ArcaneConstants.accentCyan,
         chromaEnd: UIColor = ArcaneConstants.accentViolet) {

        self.buttonExtent = extent

        backdropNode = SKShapeNode(rectOf: extent, cornerRadius: extent.height / 2)
        captionLabel = SKLabelNode()
        shimmerNode = SKShapeNode(rectOf: CGSize(width: extent.width - 4, height: extent.height - 4),
                                  cornerRadius: (extent.height - 4) / 2)

        super.init()

        composeVisage(inscription: inscription, chromaStart: chromaStart, chromaEnd: chromaEnd)
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Fabrication

    private func composeVisage(inscription: String, chromaStart: UIColor, chromaEnd: UIColor) {
        backdropNode.fillColor = chromaStart
        backdropNode.strokeColor = chromaStart.withAlphaComponent(0.6)
        backdropNode.lineWidth = 2
        backdropNode.zPosition = 1

        let glowEffect = SKEffectNode()
        glowEffect.shouldRasterize = true
        glowEffect.zPosition = 0
        let glowShape = SKShapeNode(rectOf: CGSize(width: buttonExtent.width + 8,
                                                    height: buttonExtent.height + 8),
                                     cornerRadius: (buttonExtent.height + 8) / 2)
        glowShape.fillColor = chromaStart.withAlphaComponent(0.2)
        glowShape.strokeColor = .clear
        glowEffect.addChild(glowShape)
        addChild(glowEffect)

        addChild(backdropNode)

        shimmerNode.fillColor = UIColor.white.withAlphaComponent(0.08)
        shimmerNode.strokeColor = .clear
        shimmerNode.zPosition = 2
        shimmerNode.position = CGPoint(x: 0, y: 1)
        addChild(shimmerNode)

        captionLabel.text = inscription
        captionLabel.fontName = "AvenirNext-Bold"
        captionLabel.fontSize = 18
        captionLabel.fontColor = ArcaneConstants.luminousWhite
        captionLabel.verticalAlignmentMode = .center
        captionLabel.horizontalAlignmentMode = .center
        captionLabel.zPosition = 3
        addChild(captionLabel)

        isUserInteractionEnabled = true

        let subtlePulse = SKAction.sequence([
            SKAction.run { [weak self] in
                self?.backdropNode.fillColor = chromaStart.withAlphaComponent(0.85)
            },
            SKAction.wait(forDuration: 1.5),
            SKAction.run { [weak self] in
                self?.backdropNode.fillColor = chromaStart
            },
            SKAction.wait(forDuration: 1.5)
        ])
        run(SKAction.repeatForever(subtlePulse))
    }

    // MARK: - Activation Binding

    func bindActivation(_ closure: @escaping () -> Void) {
        activationClosure = closure
    }

    // MARK: - Touch Handling

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        let contract = SKAction.scale(to: 0.92, duration: 0.1)
        run(contract)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first else { return }
        let locale = touch.location(in: self)
        let halfW = buttonExtent.width / 2
        let halfH = buttonExtent.height / 2

        let expansion = SKAction.scale(to: 1.0, duration: 0.1)
        run(expansion)

        if locale.x >= -halfW && locale.x <= halfW && locale.y >= -halfH && locale.y <= halfH {
            activationClosure?()
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        let expansion = SKAction.scale(to: 1.0, duration: 0.1)
        run(expansion)
    }
}
