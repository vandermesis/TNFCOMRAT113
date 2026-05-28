import Testing
@testable import TNFCOMRAT113

@MainActor
struct PlacementEngineTests {

    private var buf: Double { Double(Scheduling.transitionBufferMin) / 60.0 }

    // MARK: - Happy path

    @Test func placeAtNowWhenDayIsEmpty() {
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .focus, fromHour: 10.0),
            busy: [],
            focusCount: 0,
            focusCap: Scheduling.defaultFocusCap
        )
        #expect(result == .placed(startHour: 10.0, durationMin: 30))
    }

    @Test func placeAfterBlockedNow() {
        // Event at 10:00–11:00 blocks nowHour; engine should place after buffer
        let busy = [BusyInterval(start: 10.0, end: 11.0, isProtected: false, title: "Meeting")]
        let expectedStart = 11.0 + buf
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .focus, fromHour: 10.0),
            busy: busy,
            focusCount: 0,
            focusCap: Scheduling.defaultFocusCap
        )
        #expect(result == .placed(startHour: expectedStart, durationMin: 30))
    }

    @Test func placeAfterProtectedBlock() {
        let busy = [BusyInterval(start: 13.0, end: 14.0, isProtected: true, title: "Lunch")]
        let expectedStart = 14.0 + buf
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .recovery, fromHour: 13.0),
            busy: busy,
            focusCount: 0,
            focusCap: Scheduling.defaultFocusCap
        )
        #expect(result == .placed(startHour: expectedStart, durationMin: 30))
    }

    @Test func placesInGapBetweenEvents() {
        // Two events with a 1h gap in between
        let busy = [
            BusyInterval(start: 9.0, end: 10.0, isProtected: false, title: "A"),
            BusyInterval(start: 12.0, end: 13.0, isProtected: false, title: "B"),
        ]
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .focus, fromHour: 10.0),
            busy: busy,
            focusCount: 0,
            focusCap: Scheduling.defaultFocusCap
        )
        // Gap is [10+buf, 12-buf] = [10.167, 11.833]. fromHour=10 is before effective start.
        // effectiveStart = max(10+buf, 10) = 10.167. Duration 0.5h fits → placed at 10.167.
        #expect(result == .placed(startHour: 10.0 + buf, durationMin: 30))
    }

    // MARK: - Budget

    @Test func budgetExceededBlocksFocusEvents() {
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .focus, fromHour: 10.0),
            busy: [],
            focusCount: Scheduling.defaultFocusCap,
            focusCap: Scheduling.defaultFocusCap
        )
        #expect(result == .budgetExceeded(focusCap: Scheduling.defaultFocusCap))
    }

    @Test func budgetDoesNotBlockNonFocusEvents() {
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .passive, fromHour: 10.0),
            busy: [],
            focusCount: Scheduling.defaultFocusCap,
            focusCap: Scheduling.defaultFocusCap
        )
        #expect(result == .placed(startHour: 10.0, durationMin: 30))
    }

    // MARK: - No fit

    @Test func noFitWhenDayFullyBooked() {
        let busy = [BusyInterval(start: Scheduling.dayStart, end: Scheduling.dayEnd,
                                 isProtected: false, title: "Marathon")]
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .focus, fromHour: Scheduling.dayStart),
            busy: busy,
            focusCount: 0,
            focusCap: Scheduling.defaultFocusCap
        )
        if case .noFitToday = result { /* pass */ } else {
            Issue.record("Expected .noFitToday, got \(result)")
        }
    }

    @Test func placesBeforeMidnightWhenEnoughTimeRemains() {
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .focus, fromHour: 23.5),
            busy: [],
            focusCount: 0,
            focusCap: Scheduling.defaultFocusCap
        )
        #expect(result == .placed(startHour: 23.5, durationMin: 30))
    }

    @Test func noFitWhenNowIsAtDayEnd() {
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .focus, fromHour: Scheduling.dayEnd),
            busy: [],
            focusCount: 0,
            focusCap: Scheduling.defaultFocusCap
        )
        if case .noFitToday = result { /* pass */ } else {
            Issue.record("Expected .noFitToday, got \(result)")
        }
    }

    // MARK: - Midnight-spanning buffer clamp

    @Test func bufferClampsToDay() {
        // Event right at dayEnd — padded interval should not exceed dayEnd
        let busy = [BusyInterval(start: 23.5, end: Scheduling.dayEnd,
                                 isProtected: false, title: "Late event")]
        // With buf=10min, padded = [23.33, 24.17] → clamped = [23.33, 24.0]
        // Free gap = [0.0, 23.33]. fromHour=8, dur=0.5 → placed at 8.0
        let result = PlacementEngine.place(
            PlacementRequest(durationMin: 30, kind: .focus, fromHour: 8.0),
            busy: busy,
            focusCount: 0,
            focusCap: Scheduling.defaultFocusCap
        )
        #expect(result == .placed(startHour: 8.0, durationMin: 30))
    }
}
