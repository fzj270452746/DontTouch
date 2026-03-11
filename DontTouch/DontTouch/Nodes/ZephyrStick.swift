import SpriteKit

protocol ZephyrStickDelegate: AnyObject {
    func zephyrStickDidTransmit(bearing: CGVector)
    func zephyrStickDidRelease()
}

final class ZephyrStick: SKNode {

    weak var envoy: ZephyrStickDelegate?

    private let pedestalNode: SKShapeNode
    private let knobNode: SKShapeNode
    private let pedestalRadius: CGFloat
    private let knobRadius: CGFloat
    private var isEngaged: Bool = false
    private var engagedTouch: UITouch?

    // MARK: - Genesis

    init(pedestalExtent: CGFloat = ArcaneConstants.zephyrBaseRadius,
         knobExtent: CGFloat = ArcaneConstants.zephyrKnobRadius) {
        self.pedestalRadius = pedestalExtent
        self.knobRadius = knobExtent

        pedestalNode = SKShapeNode(circleOfRadius: pedestalExtent)
        knobNode = SKShapeNode(circleOfRadius: knobExtent)

        super.init()

        sculptAppearance()
    }

    required init?(coder aDecoder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    // MARK: - Appearance

    private func sculptAppearance() {
        pedestalNode.fillColor = UIColor.white.withAlphaComponent(0.08)
        pedestalNode.strokeColor = ArcaneConstants.accentCyan.withAlphaComponent(0.3)
        pedestalNode.lineWidth = 2.0
        pedestalNode.zPosition = 1
        addChild(pedestalNode)

        knobNode.fillColor = UIColor.white.withAlphaComponent(0.25)
        knobNode.strokeColor = ArcaneConstants.accentCyan.withAlphaComponent(0.5)
        knobNode.lineWidth = 2.0
        knobNode.zPosition = 2
        addChild(knobNode)

        alpha = ArcaneConstants.zephyrOpacity
        zPosition = ArcaneConstants.zephyrDepth
        isUserInteractionEnabled = true
    }

    // MARK: - Touch Orchestration

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, !isEngaged else { return }
        let locale = touch.location(in: self)
        let separation = hypot(locale.x, locale.y)
        guard separation <= pedestalRadius * 1.5 else { return }

        isEngaged = true
        engagedTouch = touch
        recalibrateKnob(at: locale)
        alpha = 0.7
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, touch === engagedTouch else { return }
        let locale = touch.location(in: self)
        recalibrateKnob(at: locale)
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        guard let touch = touches.first, touch === engagedTouch else { return }
        disengageStick()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        disengageStick()
    }

    // MARK: - Knob Mechanics

    private func recalibrateKnob(at locale: CGPoint) {
        let separation = hypot(locale.x, locale.y)
        let clampedDistance = min(separation, pedestalRadius)

        let angle = atan2(locale.y, locale.x)
        let knobPosition = CGPoint(
            x: cos(angle) * clampedDistance,
            y: sin(angle) * clampedDistance
        )
        knobNode.position = knobPosition

        let normalizedMagnitude = clampedDistance / pedestalRadius
        let bearing = CGVector(
            dx: cos(angle) * normalizedMagnitude,
            dy: sin(angle) * normalizedMagnitude
        )
        envoy?.zephyrStickDidTransmit(bearing: bearing)
    }

    private func disengageStick() {
        isEngaged = false
        engagedTouch = nil
        knobNode.run(SKAction.move(to: .zero, duration: 0.15))
        alpha = ArcaneConstants.zephyrOpacity
        envoy?.zephyrStickDidRelease()
    }
}
