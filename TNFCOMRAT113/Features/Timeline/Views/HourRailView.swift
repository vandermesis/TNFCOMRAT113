import SwiftUI

// Hour rail: left-aligned hour labels + 3-stop circadian gradient bar.
struct HourRailView: View {
    let metrics: DayMetrics

    private let labelWidth: CGFloat = 38
    private let barWidth: CGFloat = 22

    var body: some View {
        ZStack(alignment: .topLeading) {
            railBar
            labels
        }
        .frame(width: metrics.size.width, height: metrics.size.height)
        .accessibilityHidden(true)
    }

    private var railBar: some View {
        RoundedRectangle(cornerRadius: 4)
            .fill(circadianGradient)
            .frame(width: barWidth, height: metrics.size.height)
            .position(x: metrics.railX, y: metrics.size.height / 2)
    }

    private var labels: some View {
        ForEach(metrics.hourMarks, id: \.self) { hour in
            Text(DayMetrics.hourMinuteLabel(for: Double(hour)))
                .font(T.font(size: 10, weight: .regular))
                .monospacedDigit()
                .foregroundStyle(Color(hex: "#979797"))
                .frame(width: labelWidth, alignment: .leading)
                .position(
                    x: metrics.hourLabelX + labelWidth / 2,
                    y: metrics.y(for: Double(hour))
                )
        }
    }

    private var circadianGradient: LinearGradient {
        LinearGradient(
            stops: [
                .init(color: Color(hex: "#00c0e8"), location: 0),
                .init(color: Color(hex: "#ffcc00"), location: 0.274),
                .init(color: Color(hex: "#0088ff"), location: 1)
            ],
            startPoint: .top,
            endPoint: .bottom
        )
    }
}
