import SwiftUI
import SwiftData

@main
struct TNFCOMRAT113App: App {
    let sharedModelContainer: ModelContainer = {
        let schema = Schema([ScheduledEvent.self, ProtectedBlock.self, JarItem.self])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        guard let container = try? ModelContainer(for: schema, configurations: [config]) else {
            fatalError("Could not create ModelContainer")
        }
        return container
    }()

    var body: some Scene {
        WindowGroup {
            TimelineScreen()
                .onAppear { seedIfNeeded() }
        }
        .modelContainer(sharedModelContainer)
    }

    // Insert spec events on first launch so event tiles are visible during development.
    private func seedIfNeeded() {
        #if DEBUG
        let ctx = sharedModelContainer.mainContext
        let count = (try? ctx.fetchCount(FetchDescriptor<ScheduledEvent>())) ?? 0
        guard count == 0 else { return }
        for event in DebugSeedData.specEvents { ctx.insert(event) }
        #endif
    }
}
