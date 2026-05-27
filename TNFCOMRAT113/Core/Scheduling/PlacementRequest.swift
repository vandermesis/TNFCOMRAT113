import Foundation

// Input to the placement engine.
// Pure value type — callers project their model objects to this before calling.
struct PlacementRequest: Sendable {
    let durationMin: Int
    let kind: EventKind
    let fromHour: Double  // earliest desired start (Quick Add passes nowHour)
}
