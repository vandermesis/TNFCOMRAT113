import Foundation

// Classifies free-text task input into an (icon, hue, kind) triple.
// First matching keyword rule wins; falls back to a generic calendar icon.
enum TaskClassifier {

    struct Classification: Sendable, Equatable {
        let symbolName: String
        let hueName: EventHueName
        let kind: EventKind
    }

    static let fallback = Classification(symbolName: "calendar", hueName: .sky, kind: .focus)

    static func classify(_ text: String) -> Classification {
        let lower = text.lowercased()
        for rule in rules where rule.keywords.contains(where: { keywordMatches($0, in: lower) }) {
            return rule.result
        }
        return fallback
    }

    private static func keywordMatches(_ keyword: String, in text: String) -> Bool {
        let escaped = NSRegularExpression.escapedPattern(for: keyword)
        let pattern = #"(?<![A-Za-z0-9])"# + escaped + #"(?![A-Za-z0-9])"#
        let range = NSRange(text.startIndex..., in: text)
        return (try? NSRegularExpression(pattern: pattern))
            .flatMap { $0.firstMatch(in: text, range: range) } != nil
    }

    // MARK: - Keyword rules (first match wins)

    private static let rules: [(keywords: [String], result: Classification)] = [
        // Calls
        (["call", "phone", "ring"],
         Classification(symbolName: "phone.fill", hueName: .lilac, kind: .focus)),
        // Meetings / video
        (["meeting", "sync", "standup", "stand-up", "review", "video"],
         Classification(symbolName: "video.fill", hueName: .lilac, kind: .focus)),
        // Writing / email / documents
        (["email", "write", "draft", "proposal", "doc", "report", "letter"],
         Classification(symbolName: "pencil", hueName: .sky, kind: .focus)),
        // Reading / study
        (["read", "learn", "study", "research"],
         Classification(symbolName: "book.fill", hueName: .plum, kind: .focus)),
        // Meals
        (["lunch", "eat", "dinner", "breakfast", "food", "meal"],
         Classification(symbolName: "fork.knife", hueName: .amber, kind: .passive)),
        // Coffee / drinks
        (["coffee", "cafe", "tea"],
         Classification(symbolName: "cup.and.saucer.fill", hueName: .coral, kind: .passive)),
        // Movement / exercise
        (["walk", "run", "gym", "exercise", "move", "jog", "workout"],
         Classification(symbolName: "figure.walk", hueName: .sage, kind: .recovery)),
        // Rest / mindfulness
        (["breathe", "rest", "break", "relax", "nap", "meditat"],
         Classification(symbolName: "leaf.fill", hueName: .mint, kind: .recovery)),
        // Shopping / errands
        (["shop", "order", "buy", "errand", "pick up"],
         Classification(symbolName: "cart", hueName: .ochre, kind: .passive)),
    ]
}
