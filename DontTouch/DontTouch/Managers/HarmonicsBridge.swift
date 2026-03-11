import SpriteKit
import AVFoundation

final class HarmonicsBridge {

    static let resonator = HarmonicsBridge()

    private var isMuted: Bool = false

    private init() {}

    // MARK: - Sonance Actions

    func forgeSpawnSonance() -> SKAction {
        return SKAction.playSoundFileNamed("pop.mp3", waitForCompletion: false)
    }

    func forgeCollisionSonance() -> SKAction {
        return SKAction.playSoundFileNamed("boom.mp3", waitForCompletion: false)
    }

    // MARK: - Muting

    func toggleSilence() {
        isMuted = !isMuted
    }

    var silenced: Bool { isMuted }
}
