import SwiftUI

// Instrument-style hour column: calibrated spine, tick marks, and fixed-width labels.
struct HourRailView: View {
    let metrics: DayMetrics

    private let labelWidth: CGFloat = 45
    private let labelHeight: CGFloat = 17

    var body: some View {
        ZStack(alignment: .topLeading) {
            railBody
            tickMarks

            ForEach(metrics.hourMarks, id: \.self) { h in
                hourMarker(hour: h)
            }
        }
        .frame(width: metrics.size.width, height: metrics.size.height)
        .accessibilityHidden(true) // decorative; time positions spoken per event tile
    }

    private var railBody: some View {
        ZStack {
            Capsule()
                .fill(
                    LinearGradient(
                        colors: [
                            T.ink.opacity(0.16),
                            T.ink.opacity(0.05),
                            T.ink.opacity(0.14)
                        ],
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: 9, height: metrics.size.height)

            Capsule()
                .fill(.white.opacity(0.42))
                .frame(width: 2, height: metrics.size.height)
                .offset(x: -2)

            Capsule()
                .fill(T.ink.opacity(0.26))
                .frame(width: 1, height: metrics.size.height)
                .offset(x: 3)
        }
        .position(x: metrics.railX, y: metrics.size.height / 2)
        .shadow(color: T.ink.opacity(0.10), radius: 3, x: 0, y: 1)
    }

    private var tickMarks: some View {
        ForEach(0...Int(metrics.totalHours * 4), id: \.self) { index in
            let hour = Double(index) / 4.0
            let y = metrics.y(for: hour)
            let isHour = index.isMultiple(of: 4)
            let isHalfHour = index.isMultiple(of: 2)
            let isSixHour = isHour && Int(hour).isMultiple(of: 6)
            let length: CGFloat = isHour ? 16 : isHalfHour ? 11 : 7
            let lineWidth: CGFloat = isHour ? 1.35 : 0.85
            let color = isSixHour ? T.amber.opacity(0.72) : T.ink.opacity(isHour ? 0.42 : 0.20)

            ZStack(alignment: .topLeading) {
                Path { path in
                    path.move(to: CGPoint(x: metrics.railX + 12, y: y))
                    path.addLine(to: CGPoint(x: metrics.size.width - 10, y: y))
                }
                .stroke(
                    isSixHour ? T.amber.opacity(0.20) : T.ink.opacity(isHour ? 0.13 : isHalfHour ? 0.08 : 0.045),
                    style: StrokeStyle(
                        lineWidth: isSixHour ? 0.9 : isHour ? 0.7 : 0.45,
                        dash: isHour ? [] : [2, 8]
                    )
                )

                HStack(spacing: 3) {
                    Capsule()
                        .fill(color)
                        .frame(width: length, height: lineWidth)
                    Capsule()
                        .fill(color)
                        .frame(width: isHour ? 6 : 3, height: lineWidth)
                }
                .position(x: metrics.railX + length / 2 + 9, y: y)
            }
        }
    }

    private func hourMarker(hour h: Int) -> some View {
        let y = metrics.y(for: Double(h))
        let isEven = h % 2 == 0
        let isSixHour = h.isMultiple(of: 6)

        return ZStack {
            Text(DayMetrics.hourMinuteLabel(for: Double(h)))
                .font(T.font(size: 10.5, weight: isSixHour ? .heavy : .bold))
                .monospacedDigit()
                .foregroundStyle(isSixHour ? T.ink : isEven ? T.ink2 : T.ink3)
                .frame(width: labelWidth - 8, alignment: .center)
                .frame(width: labelWidth, height: labelHeight)
                .background {
                    Capsule()
                        .fill(isSixHour ? T.card.opacity(0.78) : T.paper.opacity(0.48))
                        .overlay(
                            Capsule()
                                .stroke(isSixHour ? T.amber.opacity(0.34) : T.hairline.opacity(0.45), lineWidth: 0.7)
                        )
                }
                .position(x: metrics.hourLabelX + labelWidth / 2, y: y)

            Circle()
                .fill(isSixHour ? T.amber : T.paper)
                .frame(width: isSixHour ? 9 : 7, height: isSixHour ? 9 : 7)
                .overlay(
                    Circle()
                        .stroke(isSixHour ? T.ink.opacity(0.44) : T.ink3.opacity(0.72), lineWidth: isSixHour ? 1.4 : 1)
                )
                .overlay {
                    Circle()
                        .fill(T.ink.opacity(isSixHour ? 0.22 : 0.10))
                        .frame(width: 2.5, height: 2.5)
                }
                .position(x: metrics.railX, y: y)
        }
        .accessibilityLabel(DayMetrics.hourMinuteLabel(for: Double(h)))
    }
}
