#if DEBUG
import SwiftData
import Foundation

// In-memory ModelContainer pre-loaded with the prototype's seed data for previews.
enum DebugSeedData {
    static let container: ModelContainer = {
        let schema = Schema([ScheduledEvent.self, ProtectedBlock.self, JarItem.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: true)
        let mc     = try! ModelContainer(for: schema, configurations: [config])
        let ctx    = mc.mainContext

        // Insert today's events, protected blocks, jar items
        for e in todayEvents      { ctx.insert(e) }
        for blk in protectedBlocks { ctx.insert(blk) }
        for jar in jarItems        { ctx.insert(jar) }

        return mc
    }()

    // Helper: build a Date for today at hh:mm
    private static func today(h: Int, m: Int) -> Date {
        let cal = Calendar.current
        var c   = cal.dateComponents([.year, .month, .day], from: .now)
        c.hour  = h; c.minute = m; c.second = 0
        return cal.date(from: c) ?? .now
    }

    private static var todayEvents: [ScheduledEvent] { [
        ScheduledEvent(title: "Morning routine",  startTime: today(h:  7, m: 30), durationMinutes: 45,
                       iconName: "shield",              hueName: .sage,  kind: .protected_),
        ScheduledEvent(title: "Draft proposal",   startTime: today(h:  9, m:  0), durationMinutes: 90,
                       iconName: "target",              hueName: .sky,   kind: .focus),
        ScheduledEvent(title: "Client call",      startTime: today(h: 10, m: 45), durationMinutes: 45,
                       iconName: "video.fill",          hueName: .lilac, kind: .focus),
        ScheduledEvent(title: "Lunch",            startTime: today(h: 12, m:  0), durationMinutes: 60,
                       iconName: "fork.knife",          hueName: .amber, kind: .protected_),
        ScheduledEvent(title: "Reset break",      startTime: today(h: 13, m: 15), durationMinutes: 30,
                       iconName: "waveform",            hueName: .mint,  kind: .protected_),
        ScheduledEvent(title: "Deep work",        startTime: today(h: 14, m:  0), durationMinutes: 90,
                       iconName: "target",              hueName: .ochre, kind: .focus),
        ScheduledEvent(title: "Coffee w/ Sam",    startTime: today(h: 16, m:  0), durationMinutes: 45,
                       iconName: "cup.and.saucer.fill", hueName: .coral, kind: .social),
        ScheduledEvent(title: "Walk",             startTime: today(h: 18, m: 30), durationMinutes: 60,
                       iconName: "figure.walk",         hueName: .sage,  kind: .recovery),
        ScheduledEvent(title: "Wind down",        startTime: today(h: 22, m:  0), durationMinutes: 60,
                       iconName: "moon.fill",           hueName: .plum,  kind: .protected_),
    ] }

    private static var protectedBlocks: [ProtectedBlock] { [
        // Sleep: 23:00 → 07:00 (midnight-spanning, 8h). Projects [22:00–23:00] + [06:00–07:00].
        ProtectedBlock(type: .sleep,    title: "Sleep",    startMinuteOfDay: 23 * 60, durationMinutes: 8 * 60),
        // Recovery: 13:00 → 13:30
        ProtectedBlock(type: .recovery, title: "Wind-down buffer", startMinuteOfDay: 13 * 60, durationMinutes: 30),
    ] }

    private static var jarItems: [JarItem] { [
        JarItem(title: "Plan trip",     iconName: "mountain.2.fill",     hueName: .sky,   effort: 0.60, energy: 0.80),
        JarItem(title: "Pricing page",  iconName: "pencil",              hueName: .sky,   effort: 0.70, energy: 0.55),
        JarItem(title: "Learn guitar",  iconName: "music.note",          hueName: .plum,  effort: 0.40, energy: 0.90),
        JarItem(title: "Call dentist",  iconName: "phone.fill",          hueName: .amber, effort: 0.25, energy: 0.30),
        JarItem(title: "Email Jay",     iconName: "note.text",           hueName: .amber, effort: 0.20, energy: 0.40),
        JarItem(title: "Order coffee",  iconName: "cup.and.saucer.fill", hueName: .coral, effort: 0.10, energy: 0.50),
        JarItem(title: "Breathing 5m", iconName: "leaf.fill",           hueName: .mint,  effort: 0.10, energy: 0.70),
        JarItem(title: "No screens",    iconName: "moon.fill",           hueName: .mint,  effort: 0.05, energy: 0.80),
        JarItem(title: "Long walk",     iconName: "figure.walk",         hueName: .sage,  effort: 0.45, energy: 0.75),
        JarItem(title: "Sketch",        iconName: "sparkles",            hueName: .lilac, effort: 0.30, energy: 0.85),
        JarItem(title: "Read 20m",      iconName: "book.fill",           hueName: .plum,  effort: 0.25, energy: 0.70),
        JarItem(title: "Coffee w/ Sam", iconName: "cup.and.saucer.fill", hueName: .coral, effort: 0.20, energy: 0.90),
    ] }
}
#endif
