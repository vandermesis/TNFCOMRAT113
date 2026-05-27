import Foundation
import SwiftData

// Bridges SwiftData @Model objects to the pure BusyInterval value type.
// This is the only file in Core/Scheduling that imports SwiftData.
extension BusyInterval {

    /// Build a BusyInterval from a ScheduledEvent.
    init(from event: ScheduledEvent) {
        let start = BusyInterval.fractionalHour(from: event.startTime)
        let end   = BusyInterval.fractionalHour(from: event.endTime)
        self.init(start: start, end: end, isProtected: false, title: event.title)
    }

    /// Project a ProtectedBlock template onto a calendar date.
    /// Returns zero, one, or two intervals (a midnight-spanning block can
    /// contribute to both the evening and the following morning on the same day).
    static func projected(_ block: ProtectedBlock, weekday: Int) -> [BusyInterval] {
        guard block.isEnabled, block.applies(onWeekday: weekday) else { return [] }

        let rawStart = block.startHour
        let rawEnd   = block.endHour   // may exceed 24 for midnight-spanning blocks
        let dayStart = Scheduling.dayStart
        let dayEnd   = Scheduling.dayEnd
        var result: [BusyInterval] = []

        // Evening / same-day portion: clamp to [dayStart, dayEnd]
        let eveningStart = max(rawStart, dayStart)
        let eveningEnd   = min(rawEnd,   dayEnd)
        if eveningEnd > eveningStart {
            result.append(BusyInterval(start: eveningStart, end: eveningEnd,
                                       isProtected: true, title: block.title))
        }

        // Morning carry-over: the tail of a midnight-spanning block
        // e.g. sleep 23:00+8h → rawEnd=31 → morning portion [6, 7]
        if rawEnd > 24 {
            let morningEnd = min(rawEnd - 24, dayEnd)
            if morningEnd > dayStart {
                result.append(BusyInterval(start: dayStart, end: morningEnd,
                                           isProtected: true, title: block.title))
            }
        }

        return result
    }

    // MARK: - Private helper

    private static func fractionalHour(from date: Date) -> Double {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: date)
        return Double(comps.hour ?? 0) + Double(comps.minute ?? 0) / 60.0
    }
}
