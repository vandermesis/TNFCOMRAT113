//
//  TNFCOMRAT113App.swift
//  TNFCOMRAT113
//
//  Created by Marek Skrzelowski on 27/05/2026.
//

import SwiftUI
import SwiftData

@main
struct TNFCOMRAT113App: App {
    var sharedModelContainer: ModelContainer = {
        let schema = Schema([
            ScheduledEvent.self,
            ProtectedBlock.self,
            JarItem.self,
        ])
        let config = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
        do {
            return try ModelContainer(for: schema, configurations: [config])
        } catch {
            fatalError("Could not create ModelContainer: \(error)")
        }
    }()

    var body: some Scene {
        WindowGroup {
            TimelineScreen()
        }
        .modelContainer(sharedModelContainer)
    }
}
