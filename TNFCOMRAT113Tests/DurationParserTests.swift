import Testing
@testable import TNFCOMRAT113

@MainActor
struct DurationParserTests {

    @Test func parseMinutesShortForm() {
        let match = DurationParser.parse("call mom 30min")
        #expect(match?.minutes == 30)
        #expect(DurationParser.strippedTitle("call mom 30min", match: match!) == "call mom")
    }

    @Test func parseCombinedHourMinute() {
        #expect(DurationParser.parse("1h30 deep work")?.minutes == 90)
    }

    @Test func parseCombinedExplicitUnits() {
        #expect(DurationParser.parse("2h30m strategy")?.minutes == 150)
    }

    @Test func parseDecimalHours() {
        #expect(DurationParser.parse("1.5h focus block")?.minutes == 90)
    }

    @Test func parseIntegerHours() {
        #expect(DurationParser.parse("2h gym")?.minutes == 120)
    }

    @Test func parseQuickWordForm() {
        #expect(DurationParser.parse("quick email")?.minutes == 15)
    }

    @Test func parseABitWordForm() {
        #expect(DurationParser.parse("a bit of reading")?.minutes == 15)
    }

    @Test func parseHalfAnHour() {
        #expect(DurationParser.parse("half an hour walk")?.minutes == 30)
    }

    @Test func returnsNilForNoToken() {
        #expect(DurationParser.parse("lunch") == nil)
        #expect(DurationParser.parse("call Sam") == nil)
    }

    @Test func strippedTitleTrimsWhitespace() {
        let match = DurationParser.parse("email Jay 45min")
        let stripped = DurationParser.strippedTitle("email Jay 45min", match: match!)
        #expect(stripped == "email Jay")
    }

    @Test func parseCaseInsensitive() {
        #expect(DurationParser.parse("QUICK standup")?.minutes == 15)
        #expect(DurationParser.parse("Draft proposal 1H")?.minutes == 60)
    }
}
