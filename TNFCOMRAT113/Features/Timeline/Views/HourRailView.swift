import SwiftUI

// Hour column: vertical spine + hour-dots + numeric labels.
// Every-hour rail (the locked design direction): even hours in ink2, odd in ink3.
struct HourRailView: View {
    let metrics: DayMetrics

    private var hours: [Int] { Array(Int(metrics.dayStart)...Int(metrics.dayEnd)) }

    var body: some View {
        ZStack(alignment: .topLeading) {
            // Vertical spine
            Rectangle()
                .fill(T.hairline)
                .frame(width: 2)
                .frame(height: metrics.size.height)
                .position(x: metrics.railX, y: metrics.size.height / 2)

            // Hour dots + labels
            ForEach(hours, id: \.self) { h in
                let y = metrics.y(for: Double(h))
                let isEven = h % 2 == 0

                // Dot
                Circle()
                    .fill(T.paper)
                    .overlay(
                        Circle().stroke(isEven ? T.ink3 : T.hairline, lineWidth: 2)
                    )
                    .frame(width: 8, height: 8)
                    .position(x: metrics.railX, y: y)

                // Label
                Text(String(format: "%02d", h))
                    .font(T.font(size: 12, weight: .bold))
                    .foregroundStyle(isEven ? T.ink2 : T.ink3)
                    .frame(width: metrics.railX - metrics.hourLabelX - 6, alignment: .trailing)
                    .position(
                        x: metrics.hourLabelX + (metrics.railX - metrics.hourLabelX - 6) / 2,
                        y: y
                    )
                    .accessibilityLabel("\(h):00")
            }
        }
        .frame(width: metrics.size.width, height: metrics.size.height)
        .accessibilityHidden(true) // decorative; time positions spoken per event tile
    }
}
