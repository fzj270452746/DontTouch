import SpriteKit

final class CrescendoEngine {

    private(set) var velocityCoefficient: CGFloat = 1.0
    private(set) var pursuerProbability: CGFloat = 0.0

    func recalibrate(forEpoch elapsed: TimeInterval) {
        if elapsed < ArcaneConstants.crescendoMildEpoch {
            // Mild epoch: slow, no pursuers
            velocityCoefficient = 1.0
            pursuerProbability = 0.0
        } else if elapsed < ArcaneConstants.crescendoIntenseEpoch {
            // Moderate epoch: increasing speed, some pursuers
            let progression = CGFloat((elapsed - ArcaneConstants.crescendoMildEpoch) /
                                      (ArcaneConstants.crescendoIntenseEpoch - ArcaneConstants.crescendoMildEpoch))
            velocityCoefficient = 1.0 + progression * 0.5
            pursuerProbability = progression * 0.3
        } else {
            // Intense epoch: high speed, complex trajectories
            let beyondIntense = CGFloat(elapsed - ArcaneConstants.crescendoIntenseEpoch)
            velocityCoefficient = min(1.5 + beyondIntense * 0.01, ArcaneConstants.crescendoSpeedMultiplier)
            pursuerProbability = min(0.3 + beyondIntense * 0.005, 0.5)
        }
    }

    func determineShardTaxonomy() -> ShardTaxonomy {
        let roll = CGFloat.random(in: 0...1)

        if roll < pursuerProbability {
            return .pursuer
        }

        let remaining = 1.0 - pursuerProbability
        let drifterThreshold = pursuerProbability + remaining * 0.3
        let spinnerThreshold = drifterThreshold + remaining * 0.2

        if roll < drifterThreshold {
            return .drifter
        } else if roll < spinnerThreshold {
            return .spinner
        } else {
            return .mundane
        }
    }
}
