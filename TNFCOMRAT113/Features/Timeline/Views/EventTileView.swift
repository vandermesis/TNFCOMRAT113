import SwiftUI

// Single event tile — icon-first, time label, color rail, NOW callout.
// Absolutely positioned within DayStackView's ZStack via .position().
struct EventTileView: View {
    let event:   TimelineEvent
    let metrics: DayMetrics

    private var hue: EventHue { event.hueName.colors }

    private var tileY:      CGFloat { metrics.y(for: event.startHour) }
    private var tileH:      CGFloat { metrics.tileHeight(forHours: event.durationHours) }
    private var iconSize:   CGFloat { tileH >= 70 ? 38 : tileH >= 50 ? 32 : 28 }
    private var isNow:      Bool    { event.isNow }

    var body: some View {
        HStack(spacing: 0) {
            // Left color rail
            Rectangle()
                .fill(hue.mid)
                .frame(width: 5)
                .clipShape(
                    .rect(
                        topLeadingRadius: 13, bottomLeadingRadius: 13,
                        bottomTrailingRadius: 0, topTrailingRadius: 0
                    )
                )

            // Time label
            Text(formattedStart)
                .font(T.font(size: 12, weight: .bold))
                .foregroundStyle(hue.ink)
                .strikethrough(event.isPast)
                .frame(width: 56)
                .multilineTextAlignment(.center)
                .lineLimit(1)

            // Big icon
            Spacer()
            Image(systemName: event.icon)
                .font(.system(size: iconSize - 4, weight: .semibold))
                .foregroundStyle(hue.ink)
                .frame(maxWidth: .infinity)
            Spacer()
        }
        .frame(width: metrics.tileWidth, height: tileH)
        .background(isNow ? Color.white : hue.soft)
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isNow ? T.ink : hue.mid, lineWidth: isNow ? 2 : 1)
        )
        .shadow(
            color: isNow ? T.amber.opacity(0.22) : T.ink.opacity(0.04),
            radius: isNow ? 12 : 3,
            y: isNow ? 8 : 1
        )
        .opacity(event.isPast ? 0.6 : 1.0)
        .overlay(alignment: .topTrailing) { if isNow { nowCallout } }
        .overlay(alignment: .bottomTrailing) { if tileH >= 48 { durationPill } }
        .position(
            x: metrics.tileLeft + metrics.tileWidth / 2,
            y: tileY + tileH / 2
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
    }

    private var formattedStart: String {
        let h = Int(event.startHour)
        let m = Int((event.startHour - Double(h)) * 60)
        return String(format: "%02d:%02d", h, m)
    }

    private var nowCallout: some View {
        HStack(spacing: 5) {
            NowDotView(dotDiameter: 8, ringDiameter: 14)
            Text("NOW")
                .font(T.font(size: 11, weight: .heavy))
                .foregroundStyle(T.amber)
                .kerning(0.8)
        }
        .padding(.trailing, 10)
        .padding(.top, 6)
    }

    private var durationPill: some View {
        Text("\(event.durationHours >= 1 ? String(format: "%.0fh", event.durationHours) : "\(Int(event.durationHours * 60))m")")
            .font(T.font(size: 11, weight: .bold))
            .foregroundStyle(hue.ink)
            .padding(.horizontal, 7)
            .padding(.vertical, 2)
            .background(.white)
            .clipShape(Capsule())
            .opacity(0.85)
            .padding(.trailing, 8)
            .padding(.bottom, 6)
    }

    private var accessibilityLabel: String {
        let start = formattedStart
        let h = Int(event.startHour); let _ = Int((event.startHour - Double(h)) * 60)
        let eh = Int(event.endHour);  let em = Int((event.endHour - Double(eh)) * 60)
        let end = String(format: "%02d:%02d", eh, em)
        let dur = event.durationHours >= 1
            ? String(format: "%.0f hours", event.durationHours)
            : "\(Int(event.durationHours * 60)) minutes"
        let status = event.isPast ? "Done." : event.isNow ? "Happening now." : ""
        return "\(event.title), \(start) to \(end), \(dur). \(status)"
    }
}
