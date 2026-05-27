import Foundation

// A time block the placement engine must work around.
// Pure value type — no SwiftData or UI dependencies.
struct BusyInterval: Sendable, Equatable {
    let start: Double   // fractional hour, e.g. 9.5 = 09:30
    let end: Double
    let isProtected: Bool
    let title: String
}
