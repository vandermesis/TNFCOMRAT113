import Foundation

// Extracts a duration hint from a free-text task string.
// Returns nil when no duration token is found; callers use Scheduling.defaultDurationMin.
enum DurationParser {

    struct Match: Sendable, Equatable {
        let minutes: Int
        let range: Range<String.Index>  // range in the *original* input for stripping
    }

    // Returns the first duration token found, or nil.
    // Patterns are tried most-specific first to avoid partial matches.
    static func parse(_ input: String) -> Match? {
        // Word forms
        if let match = wordMatch(in: input, pattern: #"\bquick\b"#, minutes: 15) { return match }
        if let match = wordMatch(in: input, pattern: #"\ba\s+bit\b"#, minutes: 15) { return match }
        if let match = wordMatch(in: input, pattern: #"\bhalf\s+an?\s+hour\b"#, minutes: 30) { return match }

        // "1h30m" / "1hr 30min" — both units explicit
        let hmExplicit = #"\b(\d+)\s*h(?:r|rs|ours?)?\s*(\d+)\s*m(?:in|ins|inutes?)?\b"#
        if let (range, captures) = captureMatch(in: input, pattern: hmExplicit, count: 2) {
            let hrs = Int(captures[0]) ?? 0
            let min = Int(captures[1]) ?? 0
            return Match(minutes: hrs * 60 + min, range: range)
        }

        // "1h30" — hours then bare number (no "m" unit)
        let hmBare = #"\b(\d+)\s*h\s*(\d+)\b"#
        if let (range, captures) = captureMatch(in: input, pattern: hmBare, count: 2) {
            let hrs = Int(captures[0]) ?? 0
            let min = Int(captures[1]) ?? 0
            return Match(minutes: hrs * 60 + min, range: range)
        }

        // "1.5h" / "2 hours" — decimal or integer hours
        let hoursOnly = #"\b(\d+(?:\.\d+)?)\s*h(?:r|rs|ours?)?\b"#
        if let (range, captures) = captureMatch(in: input, pattern: hoursOnly, count: 1) {
            let val = Double(captures[0]) ?? 0
            return Match(minutes: Int((val * 60).rounded()), range: range)
        }

        // "30m" / "45 min" / "20 minutes"
        let minutesOnly = #"\b(\d+)\s*m(?:in|ins|inutes?)?\b"#
        if let (range, captures) = captureMatch(in: input, pattern: minutesOnly, count: 1) {
            let val = Int(captures[0]) ?? 0
            return Match(minutes: val, range: range)
        }

        return nil
    }

    // Returns `input` with the matched duration token removed and whitespace trimmed.
    static func strippedTitle(_ input: String, match: Match) -> String {
        var result = input
        result.removeSubrange(match.range)
        return result
            .trimmingCharacters(in: .whitespaces)
            .replacingOccurrences(of: "  ", with: " ")
    }

    // MARK: - Private helpers

    private static func wordMatch(in text: String, pattern: String, minutes: Int) -> Match? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let nsMatch = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let range = Range(nsMatch.range, in: text)
        else { return nil }
        return Match(minutes: minutes, range: range)
    }

    private static func captureMatch(
        in text: String,
        pattern: String,
        count: Int
    ) -> (Range<String.Index>, [Substring])? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive),
              let nsMatch = regex.firstMatch(in: text, range: NSRange(text.startIndex..., in: text)),
              let fullRange = Range(nsMatch.range, in: text)
        else { return nil }

        var captures: [Substring] = []
        for idx in 1...count {
            guard let captureRange = Range(nsMatch.range(at: idx), in: text) else { return nil }
            captures.append(text[captureRange])
        }
        return (fullRange, captures)
    }
}
