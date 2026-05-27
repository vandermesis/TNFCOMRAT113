import SwiftUI
import SwiftData

// Root screen — thin shell that owns the ViewModel and jar item query.
struct TimelineScreen: View {
    @State private var viewModel = TimelineViewModel()
    @Query private var jarItems: [JarItem]

    var body: some View {
        TimelineContent(viewModel: viewModel, jarItems: jarItems)
    }
}

// Inner view owns the day-scoped @Query predicate, rebuilt when selectedDate changes.
// Keeping it separate lets the predicate push date filtering down to SQLite.
private struct TimelineContent: View {
    @Bindable var viewModel: TimelineViewModel
    let jarItems: [JarItem]

    @Query private var events: [ScheduledEvent]

    init(viewModel: TimelineViewModel, jarItems: [JarItem]) {
        self.viewModel = viewModel
        self.jarItems = jarItems
        let start = viewModel.startOfSelectedDay
        let end = viewModel.endOfSelectedDay
        _events = Query(
            filter: #Predicate<ScheduledEvent> { event in
                event.startTime >= start && event.startTime < end
            },
            sort: \.startTime
        )
    }

    var body: some View {
        ZStack(alignment: .bottom) {
            DayStackView(
                events: viewModel.timelineEvents(from: events),
                date: viewModel.selectedDate,
                onJarTap: viewModel.toggleJar
            )
            .ignoresSafeArea(edges: .bottom)

            GravityCloudSheet(state: $viewModel.jarState, items: jarItems)
        }
        .ignoresSafeArea(edges: .bottom)
    }
}

#if DEBUG
#Preview {
    TimelineScreen()
        .modelContainer(DebugSeedData.container)
}
#endif
