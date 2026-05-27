import Foundation

enum AppError: LocalizedError {
    case schedulingConflict(with: String)
    case noFitToday(neededHours: Double, largestGapHours: Double)
    case pastSlotRefusal
    case modelContainerFailure(underlying: Error)

    var errorDescription: String? {
        switch self {
        case .schedulingConflict(let name):
            return "Overlaps \(name). Drop somewhere else, or push \(name)."
        case .noFitToday(let needed, let largest):
            let n = String(format: "%.0fh", needed)
            let l = String(format: "%.0fh %.0fm", floor(largest), (largest.truncatingRemainder(dividingBy: 1)) * 60)
            return "This needs ~\(n). Today's biggest open window is \(l)."
        case .pastSlotRefusal:
            return "That's already past. Drop later in the day, or log it as done."
        case .modelContainerFailure(let error):
            return error.localizedDescription
        }
    }
}
