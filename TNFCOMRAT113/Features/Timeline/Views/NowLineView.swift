import SwiftUI

// "NOW" indicator: contextual icon on the gradient bar, solid navy line, time badge at right.
struct NowLineView: View {
    let nowHour: Double
    let metrics: DayMetrics

    private var lineY: CGFloat { metrics.y(for: nowHour) }
    private let barHalf: CGFloat = 11
    private let badgeW: CGFloat = 46
    private let badgeH: CGFloat = 18
    private let lineColor = Color(hex: "#0d00aa")

    private var iconName: String {
        switch nowHour {
        case ..<5.5:  return "moon.stars.fill"
        case ..<7.5:  return "sunrise.fill"
        case ..<18.5: return "sun.max.fill"
        case ..<20.5: return "sunset.fill"
        default:      return "moon.stars.fill"
        }
    }

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Left stub from label column to bar left edge
            Path { path in
                path.move(to: CGPoint(x: metrics.hourLabelX, y: lineY))
                path.addLine(to: CGPoint(x: metrics.railX - barHalf - 2, y: lineY))
            }
            .stroke(lineColor, lineWidth: 1.5)

            // Contextual icon centered on the gradient bar
            Image(systemName: iconName)
                .font(.system(size: 11, weight: .bold))
                .foregroundStyle(.white)
                .position(x: metrics.railX, y: lineY)

            // Line from bar right edge to time badge
            Path { path in
                path.move(to: CGPoint(x: metrics.railX + barHalf + 2, y: lineY))
                path.addLine(to: CGPoint(x: metrics.tileRight - badgeW - 6, y: lineY))
            }
            .stroke(lineColor, lineWidth: 1.5)

            // Time badge pinned to right edge
            ZStack {
                RoundedRectangle(cornerRadius: 4)
                    .fill(lineColor)
                    .frame(width: badgeW, height: badgeH)
                Text(DayMetrics.hourMinuteLabel(for: nowHour))
                    .font(T.font(size: 10, weight: .semibold))
                    .monospacedDigit()
                    .foregroundStyle(.white)
            }
            .position(x: metrics.tileRight - badgeW / 2 - 4, y: lineY)
        }
        .frame(width: metrics.size.width, height: metrics.size.height)
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Current time: \(DayMetrics.hourMinuteLabel(for: nowHour))")
    }
}

// Convenience wrapper — re-reads the clock every minute via TimelineView.
struct LiveNowLineView: View {
    let metrics: DayMetrics

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { ctx in
            let comps = Calendar.current.dateComponents([.hour, .minute], from: ctx.date)
            let nowHour = DayMetrics.fractionalHour(
                hour: comps.hour ?? 0,
                minute: comps.minute ?? 0
            )
            NowLineView(nowHour: nowHour, metrics: metrics)
        }
    }
}
