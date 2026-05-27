import Foundation

// The result of a placement attempt.
enum PlacementOutcome: Sendable, Equatable {
    /// A slot was found; place the event here.
    case placed(startHour: Double, durationMin: Int)
    /// The user's daily Focus cap is full; redirect to Save for Later.
    case budgetExceeded(focusCap: Int)
    /// No gap fits the requested duration today.
    case noFitToday(largestGapHours: Double)
}
