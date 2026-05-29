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
// Also holds the ProtectedBlock query and the Quick Add sheet state.
private struct TimelineContent: View {
    @Bindable var viewModel: TimelineViewModel
    let jarItems: [JarItem]

    @Query private var events: [ScheduledEvent]
    @Query private var protectedBlocks: [ProtectedBlock]

    @Environment(\.modelContext) private var modelContext
    @State private var showQuickAdd = false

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
                nowHour: viewModel.nowHour,
                onCaptureTap: { showQuickAdd = true },
                onJarTap: viewModel.toggleJar
            )
            .ignoresSafeArea(edges: .bottom)

            GravityCloudSheet(state: $viewModel.jarState, items: jarItems)
        }
        .ignoresSafeArea(edges: .bottom)
        .sheet(isPresented: $showQuickAdd) {
            QuickAddSheet(
                events: events,
                protectedBlocks: protectedBlocks,
                date: viewModel.selectedDate,
                nowHour: viewModel.nowHour
            )
            .presentationDetents([.medium, .large])
            .presentationDragIndicator(.visible)
        }
    }
}

#if DEBUG
#Preview {
    TimelineScreen()
        .modelContainer(DebugSeedData.container)
}
#endif
