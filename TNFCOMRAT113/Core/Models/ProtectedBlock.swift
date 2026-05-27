import Foundation
import SwiftData

enum ProtectedBlockType: String, Codable, Sendable {
    case sleep, breakfast, lunch, dinner, recovery, custom
}

// Recurring template — projected onto a specific date at render time.
// Never stores concrete daily instances (would be unbounded).
// CloudKit-compatible: all optionals/defaults, weekdayMask shipped now to avoid
// a later model migration (UI for configuring weekdays arrives in F5).
@Model
final class ProtectedBlock {
    var id:               UUID   = UUID()
    var typeRaw:          String = ProtectedBlockType.recovery.rawValue
    var title:            String = ""
    var startMinuteOfDay: Int    = 0    // 0–1439 (minutes from midnight)
    var durationMinutes:  Int    = 60
    var weekdayMask:      Int    = 0b1111111  // all 7 days; bit 0 = Sunday
    var isEnabled:        Bool   = true
    var createdAt:        Date   = Date.now

    init(
        type:             ProtectedBlockType,
        title:            String,
        startMinuteOfDay: Int,
        durationMinutes:  Int,
        weekdayMask:      Int = 0b1111111
    ) {
        self.typeRaw          = type.rawValue
        self.title            = title
        self.startMinuteOfDay = startMinuteOfDay
        self.durationMinutes  = durationMinutes
        self.weekdayMask      = weekdayMask
    }

    var blockType: ProtectedBlockType { ProtectedBlockType(rawValue: typeRaw) ?? .custom }

    // Start time as fractional hours (e.g. 22.0 for 22:00)
    var startHour: Double { Double(startMinuteOfDay) / 60.0 }

    // End time as fractional hours (may exceed 24.0 for midnight-spanning blocks)
    var endHour: Double { startHour + Double(durationMinutes) / 60.0 }

    // Whether this template applies on a given weekday (1=Sunday … 7=Saturday, matching Calendar)
    func applies(onWeekday weekday: Int) -> Bool {
        let bit = (weekday - 1) % 7
        return (weekdayMask >> bit) & 1 == 1
    }

    var iconName: String {
        switch blockType {
        case .sleep:     return "moon.fill"
        case .breakfast: return "fork.knife"
        case .lunch:     return "fork.knife"
        case .dinner:    return "fork.knife"
        case .recovery:  return "waveform"
        case .custom:    return "shield"
        }
    }
}
