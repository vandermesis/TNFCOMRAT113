import SwiftUI
import SwiftData

// Owns all mutable state for the Timeline screen.
// Views read from it; no business logic leaks into the view layer.
@Observable
@MainActor
final class TimelineViewModel {
    var selectedDate: Date = .now
    var jarState: JarState = .hidden

    // Fractional hour of the current moment, e.g. 14.5 = 14:30
    var nowHour: Double {
        let comps = Calendar.current.dateComponents([.hour, .minute], from: .now)
        return DayMetrics.fractionalHour(hour: comps.hour ?? 0, minute: comps.minute ?? 0)
    }

    // SQLite-side date range used by the view's dynamic @Query predicate
    var startOfSelectedDay: Date {
        Calendar.current.startOfDay(for: selectedDate)
    }

    var endOfSelectedDay: Date {
        Calendar.current.date(byAdding: .day, value: 1, to: startOfSelectedDay) ?? startOfSelectedDay
    }

    // Maps fetched @Model objects to lightweight Sendable view-model values
    func timelineEvents(from scheduledEvents: [ScheduledEvent]) -> [TimelineEvent] {
        scheduledEvents.map { TimelineEvent(from: $0, nowHour: nowHour) }
    }

    func toggleJar() {
        withAnimation(.spring(response: 0.38, dampingFraction: 0.82)) {
            jarState = jarState == .hidden ? .peek : .hidden
        }
    }
}
