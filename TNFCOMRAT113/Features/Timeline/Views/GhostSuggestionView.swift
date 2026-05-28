import SwiftUI

// Faint dashed suggestion tile in a future free-time gap.
// Reads as "what could land here" without demanding a decision.
// Positioned behind event tiles (lower z-index in the ZStack).
struct GhostSuggestionView: View {
    let gap:     TimeGap
    let metrics: DayMetrics
    let tileTop: CGFloat
    let tileHeight: CGFloat

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var hue:      EventHue { suggestion.hue.colors }
    private var iconSize: CGFloat  { min(20, tileHeight * 0.5) }

    var body: some View {
        guard tileHeight >= metrics.minimumSecondaryTileHeight else { return AnyView(EmptyView()) }
        return AnyView(content)
    }

    private var content: some View {
        HStack(spacing: 10) {
            Image(systemName: suggestion.icon)
                .font(.system(size: iconSize - 2, weight: .semibold))
                .foregroundStyle(hue.ink)

            VStack(alignment: .leading, spacing: 3) {
                Text("\(gap.durationMinutes)m FREE")
                    .font(T.font(size: 11, weight: .heavy))
                    .foregroundStyle(hue.ink)
                    .kerning(0.6)

                if tileHeight >= 40 {
                    Text("try · \(suggestion.label)")
                        .font(T.font(size: 11, weight: .bold))
                        .foregroundStyle(T.ink2)
                        .accessibilityIdentifier("tnf-secondary")
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 12)
        .frame(width: metrics.tileWidth - 4, height: tileHeight)
        .background {
            RoundedRectangle(cornerRadius: 12)
                .stroke(hue.mid.opacity(0.42), style: StrokeStyle(lineWidth: 1.2, dash: [6, 5]))
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(
                            LinearGradient(
                                colors: [
                                    hue.soft.opacity(0.10),
                                    hue.soft.opacity(tileHeight > 120 ? 0.20 : 0.28),
                                    hue.soft.opacity(0.08)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                )
        }
        .opacity(0.78)
        .position(
            x: metrics.tileLeft + 2 + (metrics.tileWidth - 4) / 2,
            y: tileTop + tileHeight / 2
        )
        .accessibilityHidden(true)
    }

    // Candidate suggestion picked by gap duration — mirrors the prototype logic
    private var suggestion: (icon: String, label: String, hue: EventHueName) {
        let mins = gap.durationMinutes
        switch mins {
        case 60...:  return ("figure.walk",         "Long walk",  .sage)
        case 40..<60: return ("book.fill",           "Read 20m",   .plum)
        case 25..<40: return ("leaf.fill",           "Breathing",  .mint)
        default:      return ("cup.and.saucer.fill", "Coffee",     .coral)
        }
    }
}
