import Foundation

// Derived from raw capture text: parsed title, resolved icon/hue/kind, resolved duration.
// Sendable value type — safe to pass across actors.
struct QuickAddDraft: Sendable {
    let rawText: String
    let title: String        // raw text with duration token stripped
    let durationMin: Int
    let symbolName: String   // SF Symbol name
    let hueName: EventHueName
    let kind: EventKind
}
