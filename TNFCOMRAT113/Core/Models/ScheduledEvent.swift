import Foundation
import SwiftData

// String-raw for CloudKit and SwiftData serialization stability.
enum EventKind: String, Codable, Sendable {
    case focus    // requires active cognitive effort; counts toward Daily Budget cap
    case passive  // does not count toward cap (e.g. meals, sleep, passive recovery)
    case social
    case recovery
    case protected_ = "protected"
}

// CloudKit-compatible: all stored properties have defaults; no .unique constraints.
@Model
final class ScheduledEvent {
    var id:             UUID   = UUID()
    var title:          String = ""
    var startTime:      Date   = Date.now
    var durationMinutes: Int   = 30
    var iconName:       String? = nil   // SF Symbol name (resolved from AppGlyph)
    var tintTokenRaw:   String? = nil   // EventHueName.rawValue
    var kindRaw:        String  = EventKind.focus.rawValue
    var isComplete:     Bool    = false
    var notes:          String? = nil
    var createdAt:      Date    = Date.now

    init(
        title:           String,
        startTime:       Date,
        durationMinutes: Int,
        iconName:        String?    = nil,
        hueName:         EventHueName? = nil,
        kind:            EventKind  = .focus
    ) {
        self.title           = title
        self.startTime       = startTime
        self.durationMinutes = durationMinutes
        self.iconName        = iconName
        self.tintTokenRaw    = hueName?.rawValue
        self.kindRaw         = kind.rawValue
    }

    var endTime:   Date      { startTime.addingTimeInterval(Double(durationMinutes) * 60) }
    var hueName:   EventHueName { EventHueName(rawValue: tintTokenRaw ?? "") ?? .sage }
    var eventKind: EventKind { EventKind(rawValue: kindRaw) ?? .focus }
    var durationHours: Double { Double(durationMinutes) / 60.0 }
}
