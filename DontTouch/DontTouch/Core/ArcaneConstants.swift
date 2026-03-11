import SpriteKit

enum ArcaneConstants {

    // MARK: - Viewport Metrics

    static let referenceWidth: CGFloat = 375.0
    static let referenceHeight: CGFloat = 812.0

    // MARK: - Vagrant Orb (Player)

    static let vagrantRadius: CGFloat = 16.0
    static let vagrantDriftSpeed: CGFloat = 280.0

    // MARK: - Ephemeral Shard (Obstacle)

    static let shardBaseMagnitude: CGFloat = 80.0
    static let shardTrackerMagnitude: CGFloat = 50.0
    static let shardFloaterMagnitude: CGFloat = 60.0
    static let shardSpinnerMagnitude: CGFloat = 100.0
    static let shardSpawnRadius: CGFloat = 12.0
    static let shardGenesisCount: Int = 5
    static let shardCeiling: Int = 30
    static let shardAccretionInterval: TimeInterval = 5.0

    // MARK: - Zephyr Stick (Joystick)

    static let zephyrBaseRadius: CGFloat = 60.0
    static let zephyrKnobRadius: CGFloat = 25.0
    static let zephyrOpacity: CGFloat = 0.45

    // MARK: - Crescendo (Difficulty)

    static let crescendoMildEpoch: TimeInterval = 10.0
    static let crescendoIntenseEpoch: TimeInterval = 30.0
    static let crescendoSpeedMultiplier: CGFloat = 1.8

    // MARK: - Physics Categories

    static let vagrantCategory: UInt32 = 0x1 << 0
    static let shardCategory: UInt32 = 0x1 << 1
    static let boundaryCategory: UInt32 = 0x1 << 2

    // MARK: - Z Ordering

    static let canvasDepth: CGFloat = -1
    static let shardDepth: CGFloat = 5
    static let vagrantDepth: CGFloat = 10
    static let zephyrDepth: CGFloat = 50
    static let overlayDepth: CGFloat = 100
    static let dialogueDepth: CGFloat = 200

    // MARK: - Palette

    static let canvasGradientTop = UIColor(red: 0.06, green: 0.06, blue: 0.15, alpha: 1.0)
    static let canvasGradientBottom = UIColor(red: 0.12, green: 0.10, blue: 0.28, alpha: 1.0)

    static let accentCyan = UIColor(red: 0.30, green: 0.85, blue: 0.95, alpha: 1.0)
    static let accentMagenta = UIColor(red: 0.90, green: 0.30, blue: 0.65, alpha: 1.0)
    static let accentAmber = UIColor(red: 1.00, green: 0.75, blue: 0.20, alpha: 1.0)
    static let accentLime = UIColor(red: 0.45, green: 0.95, blue: 0.45, alpha: 1.0)
    static let accentViolet = UIColor(red: 0.60, green: 0.40, blue: 1.00, alpha: 1.0)

    static let luminousWhite = UIColor(red: 0.97, green: 0.97, blue: 1.00, alpha: 1.0)

    // MARK: - Scoring

    static let tallyMultiplier: Int = 10

    // MARK: - Storage Keys

    static let apexTallyKey = "com.donttouch.apexTally"

    // MARK: - Adaptive Scaling

    static func scaleFactor(forScene sceneSize: CGSize) -> CGFloat {
        let widthRatio = sceneSize.width / referenceWidth
        let heightRatio = sceneSize.height / referenceHeight
        return min(widthRatio, heightRatio)
    }
}
