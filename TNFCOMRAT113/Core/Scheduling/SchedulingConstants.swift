import Foundation

// Centralised constants for the placement engine.
// UI-facing defaults (focusCap) are here until F7 makes them user-configurable.
enum Scheduling {
    static let defaultDurationMin = 30
    static let transitionBufferMin = 10    // applied on both sides of every busy interval
    static let defaultFocusCap = 4         // max Focus events per day
    static let dayStart: Double = 0        // 00:00
    static let dayEnd:   Double = 24       // exclusive 24:00, displayed as through 23:59
}
