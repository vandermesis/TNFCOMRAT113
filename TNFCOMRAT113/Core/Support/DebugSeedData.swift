#if DEBUG
import SwiftData
import Foundation

// In-memory ModelContainer pre-loaded with seed data for previews.
enum DebugSeedData {
    static let container: ModelContainer = {
        let schema = Schema([ScheduledEvent.self, ProtectedBlock.self, JarItem.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        guard let newContainer = try? ModelContainer(for: schema, configurations: [config]) else {
            fatalError("Could not create debug ModelContainer")
        }
        let ctx = newContainer.mainContext
        for event in todayEvents { ctx.insert(event) }
        for block in protectedBlocks { ctx.insert(block) }
        for item in jarItems { ctx.insert(item) }
        return newContainer
    }()

    // Spec-matching events (Sleep / Breakfast / Dinner) — seeded into the live app in DEBUG.
    static var specEvents: [ScheduledEvent] {[
        ScheduledEvent(
            title: "Sleep", startTime: today(hour: 6, minute: 0), durationMinutes: 210,
            iconName: "moon.fill", hueName: .lilac, kind: .protected_
        ),
        ScheduledEvent(
            title: "Breakfast", startTime: today(hour: 10, minute: 30), durationMinutes: 45,
            iconName: "cup.and.saucer.fill", hueName: .coral, kind: .protected_
        ),
        ScheduledEvent(
            title: "Dinner", startTime: today(hour: 16, minute: 0), durationMinutes: 60,
            iconName: "fork.knife", hueName: .coral, kind: .protected_
        )
    ]}

    // Build a Date for today at HH:MM.
    static func today(hour: Int, minute: Int) -> Date {
        let cal = Calendar.current
        var comps = cal.dateComponents([.year, .month, .day], from: .now)
        comps.hour = hour
        comps.minute = minute
        comps.second = 0
        return cal.date(from: comps) ?? .now
    }

    private static var todayEvents: [ScheduledEvent] {[
        ScheduledEvent(title: "Morning routine", startTime: today(hour: 7, minute: 30),
                       durationMinutes: 45, iconName: "shield", hueName: .sage, kind: .protected_),
        ScheduledEvent(title: "Draft proposal", startTime: today(hour: 9, minute: 0),
                       durationMinutes: 90, iconName: "target", hueName: .sky, kind: .focus),
        ScheduledEvent(title: "Client call", startTime: today(hour: 10, minute: 45),
                       durationMinutes: 45, iconName: "video.fill", hueName: .lilac, kind: .focus),
        ScheduledEvent(title: "Lunch", startTime: today(hour: 12, minute: 0),
                       durationMinutes: 60, iconName: "fork.knife", hueName: .amber, kind: .protected_),
        ScheduledEvent(title: "Reset break", startTime: today(hour: 13, minute: 15),
                       durationMinutes: 30, iconName: "waveform", hueName: .mint, kind: .protected_),
        ScheduledEvent(title: "Deep work", startTime: today(hour: 14, minute: 0),
                       durationMinutes: 90, iconName: "target", hueName: .ochre, kind: .focus),
        ScheduledEvent(title: "Coffee w/ Sam", startTime: today(hour: 16, minute: 0),
                       durationMinutes: 45, iconName: "cup.and.saucer.fill", hueName: .coral, kind: .social),
        ScheduledEvent(title: "Walk", startTime: today(hour: 18, minute: 30),
                       durationMinutes: 60, iconName: "figure.walk", hueName: .sage, kind: .recovery),
        ScheduledEvent(title: "Wind down", startTime: today(hour: 22, minute: 0),
                       durationMinutes: 60, iconName: "moon.fill", hueName: .plum, kind: .protected_)
    ]}

    private static var protectedBlocks: [ProtectedBlock] {[
        ProtectedBlock(type: .sleep, title: "Sleep",
                       startMinuteOfDay: 23 * 60, durationMinutes: 8 * 60),
        ProtectedBlock(type: .recovery, title: "Wind-down buffer",
                       startMinuteOfDay: 13 * 60, durationMinutes: 30)
    ]}

    private static var jarItems: [JarItem] {[
        JarItem(title: "Plan trip", iconName: "mountain.2.fill", hueName: .sky, effort: 0.60, energy: 0.80),
        JarItem(title: "Pricing page", iconName: "pencil", hueName: .sky, effort: 0.70, energy: 0.55),
        JarItem(title: "Learn guitar", iconName: "music.note", hueName: .plum, effort: 0.40, energy: 0.90),
        JarItem(title: "Call dentist", iconName: "phone.fill", hueName: .amber, effort: 0.25, energy: 0.30),
        JarItem(title: "Email Jay", iconName: "note.text", hueName: .amber, effort: 0.20, energy: 0.40),
        JarItem(title: "Order coffee", iconName: "cup.and.saucer.fill", hueName: .coral, effort: 0.10, energy: 0.50),
        JarItem(title: "Breathing 5m", iconName: "leaf.fill", hueName: .mint, effort: 0.10, energy: 0.70),
        JarItem(title: "No screens", iconName: "moon.fill", hueName: .mint, effort: 0.05, energy: 0.80),
        JarItem(title: "Long walk", iconName: "figure.walk", hueName: .sage, effort: 0.45, energy: 0.75),
        JarItem(title: "Sketch", iconName: "sparkles", hueName: .lilac, effort: 0.30, energy: 0.85),
        JarItem(title: "Read 20m", iconName: "book.fill", hueName: .plum, effort: 0.25, energy: 0.70),
        JarItem(title: "Coffee w/ Sam", iconName: "cup.and.saucer.fill", hueName: .coral, effort: 0.20, energy: 0.90)
    ]}
}
#endif
