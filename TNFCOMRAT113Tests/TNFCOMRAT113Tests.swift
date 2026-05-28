//
//  TNFCOMRAT113Tests.swift
//  TNFCOMRAT113Tests
//
//  Created by Marek Skrzelowski on 27/05/2026.
//

import Testing
@testable import TNFCOMRAT113

@MainActor
struct TNFCOMRAT113Tests {

    @Test func example() async throws {
        // Write your test here and use APIs like `#expect(...)` to check expected conditions.
        // Swift Testing Documentation
        // https://developer.apple.com/documentation/testing
    }

    @Test func hourMinuteLabelUsesFixedWidthTime() {
        #expect(DayMetrics.hourMinuteLabel(for: 0) == "00:00")
        #expect(DayMetrics.hourMinuteLabel(for: 9.5) == "09:30")
        #expect(DayMetrics.hourMinuteLabel(for: 23.75) == "23:45")
    }

}
