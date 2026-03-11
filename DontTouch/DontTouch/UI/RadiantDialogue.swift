import SpriteKit

final class RadiantDialogue: SKNode {

    private let veilNode: SKShapeNode
    private let panelNode: SKShapeNode
    private let headingLabel: SKLabelNode
    private var contentLabels: [SKLabelNode] = []
    private var actionButtons: [LuminousButton] = []

    // MARK: - Genesis

    override init() {
        veilNode = SKShapeNode()
        panelNode = SKShapeNode()
        headingLabel = SKLabelNode()
        super.init()
        zPosition = ArcaneConstants.dialogueDepth
        isUserInteractionEnabled = true
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Configuration

    func orchestratePresentation(
        canvasExtent: CGSize,
        heading: String,
        contentLines: [String],
        actions: [(title: String, color: UIColor, handler: () -> Void)]
    ) {
        removeAllChildren()
        contentLabels.removeAll()
        actionButtons.removeAll()

        let scaleFactor = ArcaneConstants.scaleFactor(forScene: canvasExtent)

        // Veil
        veilNode.path = CGPath(rect: CGRect(origin: .zero, size: canvasExtent), transform: nil)
        veilNode.fillColor = UIColor.black.withAlphaComponent(0.65)
        veilNode.strokeColor = .clear
        veilNode.zPosition = 1
        addChild(veilNode)

        // Panel dimensions
        let panelWidth = min(canvasExtent.width * 0.82, 340 * scaleFactor)
        let baseHeight: CGFloat = 180 * scaleFactor
        let lineHeight: CGFloat = 32 * scaleFactor
        let buttonHeight: CGFloat = 60 * scaleFactor
        let panelHeight = baseHeight + CGFloat(contentLines.count) * lineHeight + CGFloat(actions.count) * buttonHeight

        let panelRect = CGRect(
            x: (canvasExtent.width - panelWidth) / 2,
            y: (canvasExtent.height - panelHeight) / 2,
            width: panelWidth,
            height: panelHeight
        )

        let panelPath = UIBezierPath(roundedRect: CGRect(origin: .zero, size: panelRect.size), cornerRadius: 20 * scaleFactor)
        panelNode.path = panelPath.cgPath
        panelNode.fillColor = UIColor(red: 0.10, green: 0.10, blue: 0.22, alpha: 0.95)
        panelNode.strokeColor = ArcaneConstants.accentCyan.withAlphaComponent(0.3)
        panelNode.lineWidth = 1.5
        panelNode.position = panelRect.origin
        panelNode.zPosition = 2
        addChild(panelNode)

        // Border glow
        let borderGlow = SKShapeNode(path: panelPath.cgPath)
        borderGlow.fillColor = .clear
        borderGlow.strokeColor = ArcaneConstants.accentCyan.withAlphaComponent(0.15)
        borderGlow.lineWidth = 6
        borderGlow.zPosition = 1
        panelNode.addChild(borderGlow)

        // Heading
        headingLabel.text = heading
        headingLabel.fontName = "AvenirNext-Bold"
        headingLabel.fontSize = 26 * scaleFactor
        headingLabel.fontColor = ArcaneConstants.luminousWhite
        headingLabel.horizontalAlignmentMode = .center
        headingLabel.verticalAlignmentMode = .center
        headingLabel.position = CGPoint(x: panelRect.width / 2, y: panelRect.height - 45 * scaleFactor)
        headingLabel.zPosition = 3
        panelNode.addChild(headingLabel)

        // Decorative line
        let decorLine = SKShapeNode()
        let linePath = CGMutablePath()
        linePath.move(to: CGPoint(x: panelRect.width * 0.2, y: panelRect.height - 70 * scaleFactor))
        linePath.addLine(to: CGPoint(x: panelRect.width * 0.8, y: panelRect.height - 70 * scaleFactor))
        decorLine.path = linePath
        decorLine.strokeColor = ArcaneConstants.accentCyan.withAlphaComponent(0.3)
        decorLine.lineWidth = 1
        decorLine.zPosition = 3
        panelNode.addChild(decorLine)

        // Content lines
        var yOffset = panelRect.height - 95 * scaleFactor
        for line in contentLines {
            let label = SKLabelNode()
            label.text = line
            label.fontName = "AvenirNext-Medium"
            label.fontSize = 17 * scaleFactor
            label.fontColor = ArcaneConstants.luminousWhite.withAlphaComponent(0.85)
            label.horizontalAlignmentMode = .center
            label.verticalAlignmentMode = .center
            label.position = CGPoint(x: panelRect.width / 2, y: yOffset)
            label.zPosition = 3
            panelNode.addChild(label)
            contentLabels.append(label)
            yOffset -= lineHeight
        }

        // Action buttons
        yOffset -= 15 * scaleFactor
        for action in actions {
            let btnWidth = panelWidth * 0.65
            let btn = LuminousButton(
                inscription: action.title,
                extent: CGSize(width: btnWidth, height: 48 * scaleFactor),
                chromaStart: action.color,
                chromaEnd: action.color
            )
            btn.position = CGPoint(x: panelRect.width / 2, y: yOffset)
            btn.zPosition = 4
            btn.bindActivation(action.handler)
            panelNode.addChild(btn)
            actionButtons.append(btn)
            yOffset -= buttonHeight
        }

        // Entrance animation
        panelNode.setScale(0.7)
        panelNode.alpha = 0
        veilNode.alpha = 0

        let veilFade = SKAction.fadeAlpha(to: 1.0, duration: 0.2)
        veilNode.run(veilFade)

        let panelScale = SKAction.scale(to: 1.0, duration: 0.25)
        let panelFade = SKAction.fadeAlpha(to: 1.0, duration: 0.25)
        panelScale.timingMode = .easeOut
        panelNode.run(SKAction.group([panelScale, panelFade]))
    }

    // MARK: - Dismissal

    func dissolvePresentaton(culmination: (() -> Void)? = nil) {
        let panelShrink = SKAction.scale(to: 0.8, duration: 0.2)
        let panelFade = SKAction.fadeOut(withDuration: 0.2)
        let veilFade = SKAction.fadeOut(withDuration: 0.2)

        panelNode.run(SKAction.group([panelShrink, panelFade]))
        veilNode.run(veilFade) {
            self.removeFromParent()
            culmination?()
        }
    }

    // MARK: - Consume touches

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {}
    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {}
    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {}
}
