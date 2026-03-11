import Foundation

enum VoyagePhase {
    case dormant
    case traversing
    case suspended
    case concluded
}

final class TribunalDirector {

    static let arbiter = TribunalDirector()

    private(set) var currentPhase: VoyagePhase = .dormant
    private(set) var elapsedEpoch: TimeInterval = 0
    private(set) var accumulatedTally: Int = 0
    private(set) var activeShardCount: Int = 0

    var phaseTransitionHandler: ((VoyagePhase) -> Void)?

    private init() {}

    // MARK: - Phase Transitions

    func inaugurateVoyage() {
        elapsedEpoch = 0
        accumulatedTally = 0
        activeShardCount = ArcaneConstants.shardGenesisCount
        transitionPhase(to: .traversing)
    }

    func suspendVoyage() {
        guard currentPhase == .traversing else { return }
        transitionPhase(to: .suspended)
    }

    func resumeVoyage() {
        guard currentPhase == .suspended else { return }
        transitionPhase(to: .traversing)
    }

    func concludeVoyage() {
        transitionPhase(to: .concluded)
    }

    func resetToOrigin() {
        elapsedEpoch = 0
        accumulatedTally = 0
        activeShardCount = 0
        transitionPhase(to: .dormant)
    }

    // MARK: - Epoch Progression

    func advanceEpoch(by delta: TimeInterval) {
        guard currentPhase == .traversing else { return }
        elapsedEpoch += delta
        accumulatedTally = Int(elapsedEpoch) * ArcaneConstants.tallyMultiplier
    }

    // MARK: - Shard Census

    func incrementShardCensus() {
        guard activeShardCount < ArcaneConstants.shardCeiling else { return }
        activeShardCount += 1
    }

    func queryShardCapacityReached() -> Bool {
        return activeShardCount >= ArcaneConstants.shardCeiling
    }

    // MARK: - Internal

    private func transitionPhase(to destination: VoyagePhase) {
        currentPhase = destination
        phaseTransitionHandler?(destination)
    }
}
