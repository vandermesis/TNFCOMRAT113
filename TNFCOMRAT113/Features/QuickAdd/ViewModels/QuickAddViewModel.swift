import SwiftUI
import SwiftData

// Owns all mutable state for the Quick Add sheet.
// Pure placement logic lives in PlacementEngine; this VM bridges it to SwiftData writes.
@Observable
@MainActor
final class QuickAddViewModel {
    var rawText: String = ""
    var overrideDurationMin: Int?
    var previewOutcome: PlacementOutcome?
    var shouldDismiss: Bool = false
    var savedToJar: Bool = false

    // MARK: - Derived

    var draft: QuickAddDraft {
        let parsed = DurationParser.parse(rawText)
        let resolvedTitle = parsed.map { DurationParser.strippedTitle(rawText, match: $0) } ?? rawText
        let durationMin = overrideDurationMin ?? parsed?.minutes ?? Scheduling.defaultDurationMin
        let classification = TaskClassifier.classify(rawText)
        return QuickAddDraft(
            rawText: rawText,
            title: resolvedTitle.isEmpty ? rawText : resolvedTitle,
            durationMin: durationMin,
            symbolName: classification.symbolName,
            hueName: classification.hueName,
            kind: classification.kind
        )
    }

    // MARK: - Recompute (call on text / override changes)

    func recompute(
        events: [ScheduledEvent],
        blocks: [ProtectedBlock],
        date: Date,
        nowHour: Double
    ) {
        guard !rawText.trimmingCharacters(in: .whitespaces).isEmpty else {
            previewOutcome = nil
            return
        }
        let currentDraft = draft
        let request = PlacementRequest(durationMin: currentDraft.durationMin,
                                       kind: currentDraft.kind,
                                       fromHour: nowHour)
        previewOutcome = PlacementEngine.place(
            request,
            busy: makeBusy(events: events, blocks: blocks, date: date),
            focusCount: focusCount(events: events),
            focusCap: Scheduling.defaultFocusCap
        )
    }

    // MARK: - Actions

    func confirm(
        modelContext: ModelContext,
        events: [ScheduledEvent],
        blocks: [ProtectedBlock],
        date: Date,
        nowHour: Double
    ) {
        let currentDraft = draft
        guard !currentDraft.title.trimmingCharacters(in: .whitespaces).isEmpty else { return }

        // Re-run placement to guard against stale preview
        let request = PlacementRequest(durationMin: currentDraft.durationMin,
                                       kind: currentDraft.kind,
                                       fromHour: nowHour)
        let outcome = PlacementEngine.place(
            request,
            busy: makeBusy(events: events, blocks: blocks, date: date),
            focusCount: focusCount(events: events),
            focusCap: Scheduling.defaultFocusCap
        )
        previewOutcome = outcome

        switch outcome {
        case .placed(let startHour, let durationMin):
            let event = makeEvent(draft: currentDraft, startHour: startHour, durationMin: durationMin, date: date)
            modelContext.insert(event)
            shouldDismiss = true

        case .budgetExceeded:
            insertJarItem(from: currentDraft, modelContext: modelContext)
            savedToJar = true
            shouldDismiss = true

        case .noFitToday:
            break  // UI shows fallback banners; user picks an action
        }
    }

    func saveForLater(modelContext: ModelContext) {
        insertJarItem(from: draft, modelContext: modelContext)
        savedToJar = true
        shouldDismiss = true
    }

    // MARK: - Private helpers

    private func makeBusy(events: [ScheduledEvent], blocks: [ProtectedBlock], date: Date) -> [BusyInterval] {
        let weekday = Calendar.current.component(.weekday, from: date)
        let fromEvents = events.map { BusyInterval(from: $0) }
        let fromBlocks = blocks.flatMap { BusyInterval.projected($0, weekday: weekday) }
        return (fromEvents + fromBlocks).sorted { $0.start < $1.start }
    }

    private func focusCount(events: [ScheduledEvent]) -> Int {
        events.filter { $0.eventKind == .focus }.count
    }

    private func makeEvent(
        draft: QuickAddDraft,
        startHour: Double,
        durationMin: Int,
        date: Date
    ) -> ScheduledEvent {
        let hour = Int(startHour)
        let minute = Int((startHour - Double(hour)) * 60)
        var comps = Calendar.current.dateComponents([.year, .month, .day], from: date)
        comps.hour = hour; comps.minute = minute; comps.second = 0
        let startDate = Calendar.current.date(from: comps) ?? date
        return ScheduledEvent(
            title: draft.title,
            startTime: startDate,
            durationMinutes: durationMin,
            iconName: draft.symbolName,
            hueName: draft.hueName,
            kind: draft.kind
        )
    }

    private func insertJarItem(from draft: QuickAddDraft, modelContext: ModelContext) {
        let item = JarItem(
            title: draft.title,
            iconName: draft.symbolName,
            hueName: draft.hueName
        )
        modelContext.insert(item)
    }
}
