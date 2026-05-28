import Foundation

// Pure view-model value type derived from ScheduledEvent.
// Converts Date-based model fields to fractional-hour floats used by layout math.
struct TimelineEvent: Identifiable, Sendable {
    let id:          UUID
    let title:       String
    let startHour:   Double  // e.g. 9.5 = 09:30
    let endHour:     Double
    let durationHours: Double
    let icon:        String  // SF Symbol name
    let hueName:     EventHueName
    let kind:        EventKind
    let isPast:      Bool
    let isNow:       Bool

    init(from event: ScheduledEvent, nowHour: Double) {
        let cal = Calendar.current
        let sc  = cal.dateComponents([.hour, .minute], from: event.startTime)
        let ec  = cal.dateComponents([.hour, .minute], from: event.endTime)

        self.id           = event.id
        self.title        = event.title
        self.startHour    = DayMetrics.fractionalHour(hour: sc.hour ?? 0, minute: sc.minute ?? 0)
        self.endHour      = DayMetrics.fractionalHour(hour: ec.hour ?? 0, minute: ec.minute ?? 0)
        self.durationHours = event.durationHours
        self.icon         = event.iconName ?? "circle.fill"
        self.hueName      = event.hueName
        self.kind         = event.eventKind
        self.isPast       = endHour <= nowHour
        self.isNow        = startHour <= nowHour && nowHour < endHour
    }
}

// A free-time gap between scheduled events.
struct TimeGap: Sendable {
    let startHour: Double
    let endHour:   Double
    var durationHours: Double { endHour - startHour }
    var durationMinutes: Int  { Int(durationHours * 60) }
}

// Compute free-time gaps in a sorted event list.
func computeGaps(
    events: [TimelineEvent],
    dayStart: Double = Scheduling.dayStart,
    dayEnd: Double = Scheduling.dayEnd
) -> [TimeGap] {
    var gaps: [TimeGap] = []
    var cursor = dayStart
    for e in events.sorted(by: { $0.startHour < $1.startHour }) {
        if e.startHour - cursor > 0.25 {
            gaps.append(TimeGap(startHour: cursor, endHour: e.startHour))
        }
        cursor = max(cursor, e.endHour)
    }
    if dayEnd - cursor > 0.25 {
        gaps.append(TimeGap(startHour: cursor, endHour: dayEnd))
    }
    return gaps
}
