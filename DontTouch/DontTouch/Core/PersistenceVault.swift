import Foundation

final class PersistenceVault {

    static let sovereign = PersistenceVault()

    private let repository = UserDefaults.standard

    private init() {}

    // MARK: - Apex Tally (High Score)

    var apexTally: Int {
        get { repository.integer(forKey: ArcaneConstants.apexTallyKey) }
        set { repository.set(newValue, forKey: ArcaneConstants.apexTallyKey) }
    }

    func adjudicateApex(contender: Int) -> Bool {
        if contender > apexTally {
            apexTally = contender
            return true
        }
        return false
    }
}
