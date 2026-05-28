import SwiftUI

// Single event tile — icon-first, time label, color rail, NOW callout.
// Absolutely positioned within DayStackView's ZStack via .position().
struct EventTileView: View {
    let event:   TimelineEvent
    let metrics: DayMetrics
    let tileTop: CGFloat
    let tileHeight: CGFloat

    private var hue: EventHue { event.hueName.colors }

    private var iconSize:   CGFloat { tileHeight >= 70 ? 38 : tileHeight >= 50 ? 32 : 28 }
    private var isNow:      Bool    { event.isNow }
    private var showsTitle: Bool    { tileHeight >= 50 && metrics.tileWidth >= 210 }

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

            HStack(spacing: 10) {
                Image(systemName: event.icon)
                    .font(.system(size: iconSize - 9, weight: .semibold))
                    .foregroundStyle(hue.ink)
                    .frame(width: iconSize, height: iconSize)
                    .background(hue.mid.opacity(0.18), in: Circle())
                    .overlay(Circle().stroke(.white.opacity(0.58), lineWidth: 1))

                if showsTitle {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(event.title)
                            .font(T.font(size: 13, weight: .bold))
                            .foregroundStyle(hue.ink)
                            .lineLimit(1)
                            .minimumScaleFactor(0.82)

                        Text(event.isNow ? "in progress" : event.isPast ? "done" : "next")
                            .font(T.font(size: 10, weight: .heavy))
                            .foregroundStyle(hue.ink.opacity(0.68))
                            .textCase(.uppercase)
                            .lineLimit(1)
                    }
                }

                Spacer(minLength: 4)
            }
            .padding(.trailing, 12)
        }
        .frame(width: metrics.tileWidth, height: tileHeight)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        colors: [
                            isNow ? .white : hue.soft.opacity(0.96),
                            isNow ? hue.soft.opacity(0.58) : hue.soft.opacity(0.72)
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(.white.opacity(0.38))
                        .frame(height: 1)
                        .clipShape(.rect(topLeadingRadius: 14, topTrailingRadius: 14))
                }
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(isNow ? T.ink : hue.mid.opacity(0.82), lineWidth: isNow ? 2 : 1)
        )
        .shadow(
            color: isNow ? T.amber.opacity(0.25) : hue.ink.opacity(0.10),
            radius: isNow ? 16 : 8,
            y: isNow ? 10 : 4
        )
        .opacity(event.isPast ? 0.6 : 1.0)
        .overlay(alignment: .topTrailing) { if isNow { nowCallout } }
        .overlay(alignment: .bottomTrailing) { if tileHeight >= 48 { durationPill } }
        .position(
            x: metrics.tileLeft + metrics.tileWidth / 2,
            y: tileTop + tileHeight / 2
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
    }

    private var formattedStart: String {
        DayMetrics.hourMinuteLabel(for: event.startHour)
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
            .background(.white.opacity(0.72))
            .clipShape(Capsule())
            .overlay(Capsule().stroke(.white.opacity(0.75), lineWidth: 1))
            .glassEffect(.regular.tint(hue.soft.opacity(0.18)), in: .capsule)
            .opacity(0.85)
            .padding(.trailing, 8)
            .padding(.bottom, 6)
    }

    private var accessibilityLabel: String {
        let start = formattedStart
        let end = DayMetrics.hourMinuteLabel(for: event.endHour)
        let dur = event.durationHours >= 1
            ? String(format: "%.0f hours", event.durationHours)
            : "\(Int(event.durationHours * 60)) minutes"
        let status = event.isPast ? "Done." : event.isNow ? "Happening now." : ""
        return "\(event.title), \(start) to \(end), \(dur). \(status)"
    }
}
