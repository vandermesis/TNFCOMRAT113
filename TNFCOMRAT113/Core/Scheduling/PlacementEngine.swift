import Foundation

// Pure slot-finding engine. No SwiftData, no UI, no side effects.
// All inputs are value types; the result is deterministic for the same inputs.
enum PlacementEngine {

    /// Find the best available slot for `request` given the current busy intervals.
    /// - Parameters:
    ///   - request: What to place and where to start looking.
    ///   - busy: All blocked intervals for the day (events + projected protected blocks).
    ///   - focusCount: Number of Focus-kind events already scheduled today.
    ///   - focusCap: Maximum Focus events allowed per day.
    ///   - dayStart/dayEnd: Day boundary in fractional hours.
    ///   - bufferMin: Transition padding applied on both sides of every busy interval.
    static func place(
        _ request: PlacementRequest,
        busy: [BusyInterval],
        focusCount: Int,
        focusCap: Int,
        dayStart: Double = Scheduling.dayStart,
        dayEnd: Double = Scheduling.dayEnd,
        bufferMin: Int = Scheduling.transitionBufferMin
    ) -> PlacementOutcome {
        // Budget gate — checked before slot-finding
        if request.kind == .focus && focusCount >= focusCap {
            return .budgetExceeded(focusCap: focusCap)
        }

        let dur = Double(request.durationMin) / 60.0
        let earliest = max(request.fromHour, dayStart)

        // Trivially impossible
        if earliest + dur > dayEnd {
            return .noFitToday(largestGapHours: 0)
        }

        let bufferH = Double(bufferMin) / 60.0
        let blocked = mergedBlocked(busy: busy, buffer: bufferH, dayStart: dayStart, dayEnd: dayEnd)
        let gaps = freeGaps(blocked: blocked, dayStart: dayStart, dayEnd: dayEnd)

        // 1. Try exact placement at `earliest`
        for gap in gaps where gap.start <= earliest && earliest + dur <= gap.end {
            return .placed(startHour: earliest, durationMin: request.durationMin)
        }

        // 2. First fitting gap at or after `earliest`
        for gap in gaps {
            let effectiveStart = max(gap.start, earliest)
            guard effectiveStart < gap.end else { continue }
            if gap.end - effectiveStart >= dur {
                return .placed(startHour: effectiveStart, durationMin: request.durationMin)
            }
        }

        let largestGap = gaps.map { $0.end - $0.start }.max() ?? 0
        return .noFitToday(largestGapHours: largestGap)
    }

    // MARK: - Private helpers

    private static func mergedBlocked(
        busy: [BusyInterval],
        buffer: Double,
        dayStart: Double,
        dayEnd: Double
    ) -> [(start: Double, end: Double)] {
        let padded = busy
            .map { (start: max($0.start - buffer, dayStart), end: min($0.end + buffer, dayEnd)) }
            .filter { $0.start < $0.end }
            .sorted { $0.start < $1.start }

        var merged: [(start: Double, end: Double)] = []
        for interval in padded {
            if let last = merged.last, interval.start <= last.end {
                merged[merged.count - 1].end = max(last.end, interval.end)
            } else {
                merged.append(interval)
            }
        }
        return merged
    }

    private static func freeGaps(
        blocked: [(start: Double, end: Double)],
        dayStart: Double,
        dayEnd: Double
    ) -> [(start: Double, end: Double)] {
        var gaps: [(start: Double, end: Double)] = []
        var cursor = dayStart
        for block in blocked {
            if block.start > cursor {
                gaps.append((cursor, block.start))
            }
            cursor = max(cursor, block.end)
        }
        if cursor < dayEnd {
            gaps.append((cursor, dayEnd))
        }
        return gaps
    }
}
