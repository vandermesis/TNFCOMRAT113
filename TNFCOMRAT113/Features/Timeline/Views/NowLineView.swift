import SwiftUI

// The live "NOW" indicator: a dashed amber line across the timeline + NowDot on the spine.
// Wrapped in a TimelineView(.periodic(every: 60)) in the parent so only this
// sub-view re-renders each minute; the rest of the Day Stack stays static.
struct NowLineView: View {
    let nowHour: Double
    let metrics: DayMetrics

    private var lineY: CGFloat { metrics.y(for: nowHour) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Dashed amber line from just left of the spine to the right edge
            Path { p in
                p.move(to:    CGPoint(x: metrics.railX + 4, y: lineY))
                p.addLine(to: CGPoint(x: metrics.tileRight, y: lineY))
            }
            .stroke(
                T.amber,
                style: StrokeStyle(lineWidth: 2, dash: [6, 4])
            )

            // NowDot centered on the spine at the same y
            NowDotView(dotDiameter: 14, ringDiameter: 26)
                .position(x: metrics.railX, y: lineY)
        }
        .frame(width: metrics.size.width, height: metrics.size.height)
        .allowsHitTesting(false)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
    }

    private var accessibilityLabel: String {
        let h = Int(nowHour)
        let m = Int((nowHour - Double(h)) * 60)
        return String(format: "Current time: %02d:%02d", h, m)
    }
}

// Convenience wrapper that reads the current time from a periodic TimelineView context.
struct LiveNowLineView: View {
    let metrics: DayMetrics

    var body: some View {
        TimelineView(.periodic(from: .now, by: 60)) { ctx in
            let comps = Calendar.current.dateComponents([.hour, .minute], from: ctx.date)
            let nowHour = DayMetrics.fractionalHour(
                hour:   comps.hour   ?? 0,
                minute: comps.minute ?? 0
            )
            NowLineView(nowHour: nowHour, metrics: metrics)
        }
    }
}
