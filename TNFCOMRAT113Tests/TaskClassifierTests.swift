import Testing
@testable import TNFCOMRAT113

@MainActor
struct TaskClassifierTests {

    @Test func classifiesCall() {
        let result = TaskClassifier.classify("call Sam")
        #expect(result.symbolName == "phone.fill")
        #expect(result.hueName == .lilac)
        #expect(result.kind == .focus)
    }

    @Test func classifiesMeeting() {
        let result = TaskClassifier.classify("team sync")
        #expect(result.symbolName == "video.fill")
        #expect(result.kind == .focus)
    }

    @Test func classifiesWriting() {
        let result = TaskClassifier.classify("draft proposal")
        #expect(result.symbolName == "pencil")
        #expect(result.hueName == .sky)
    }

    @Test func classifiesLunch() {
        let result = TaskClassifier.classify("lunch with team")
        #expect(result.symbolName == "fork.knife")
        #expect(result.kind == .passive)
    }

    @Test func classifiesCoffee() {
        let result = TaskClassifier.classify("coffee break")
        #expect(result.symbolName == "cup.and.saucer.fill")
        #expect(result.hueName == .coral)
    }

    @Test func classifiesWalk() {
        let result = TaskClassifier.classify("go for a walk")
        #expect(result.symbolName == "figure.walk")
        #expect(result.kind == .recovery)
    }

    @Test func classifiesRest() {
        let result = TaskClassifier.classify("breathe and relax")
        #expect(result.symbolName == "leaf.fill")
        #expect(result.hueName == .mint)
    }

    @Test func fallsBackToCalendar() {
        let result = TaskClassifier.classify("xyzzy frobnicator")
        #expect(result == TaskClassifier.fallback)
        #expect(result.symbolName == "calendar")
    }

    @Test func caseInsensitive() {
        let upper = TaskClassifier.classify("CALL Mom")
        let lower = TaskClassifier.classify("call mom")
        #expect(upper == lower)
    }
}
