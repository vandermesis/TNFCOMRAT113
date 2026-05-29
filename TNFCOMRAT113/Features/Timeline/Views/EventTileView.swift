import SwiftUI

// Single event tile: icon + title + time badges on a diagonal gradient.
struct EventTileView: View {
    let event: TimelineEvent
    let metrics: DayMetrics
    let tileTop: CGFloat
    let tileHeight: CGFloat

    private var hue: EventHue { event.hueName.colors }
    private var iconSize: CGFloat { tileHeight >= 70 ? 26 : tileHeight >= 50 ? 22 : 18 }
    private var showsTitle: Bool { tileHeight >= 32 && metrics.tileWidth >= 120 }
    private var showsTimeBadges: Bool { tileHeight >= 50 }

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: event.icon)
                .font(.system(size: iconSize, weight: .semibold))
                .foregroundStyle(hue.ink)

            if showsTitle {
                Text(event.title)
                    .font(T.font(size: 14, weight: .bold))
                    .foregroundStyle(hue.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.80)
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .frame(width: metrics.tileWidth, height: tileHeight)
        .background {
            RoundedRectangle(cornerRadius: 14)
                .fill(
                    LinearGradient(
                        colors: [hue.soft, hue.mid.opacity(0.90)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                )
                .overlay(alignment: .top) {
                    Rectangle()
                        .fill(.white.opacity(0.36))
                        .frame(height: 1)
                        .clipShape(.rect(topLeadingRadius: 14, topTrailingRadius: 14))
                }
        }
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(hue.mid.opacity(0.55), lineWidth: 1)
        )
        .overlay(alignment: .topTrailing) {
            if showsTimeBadges {
                timeBadge(DayMetrics.hourMinuteLabel(for: event.startHour))
                    .padding(.top, 5)
                    .padding(.trailing, 6)
            }
        }
        .overlay(alignment: .bottomTrailing) {
            if showsTimeBadges {
                timeBadge(DayMetrics.hourMinuteLabel(for: event.endHour))
                    .padding(.bottom, 5)
                    .padding(.trailing, 6)
            }
        }
        .shadow(color: hue.ink.opacity(0.10), radius: 8, y: 4)
        .opacity(event.isPast ? 0.60 : 1.0)
        .position(
            x: metrics.tileLeft + metrics.tileWidth / 2,
            y: tileTop + tileHeight / 2
        )
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
    }

    private func timeBadge(_ label: String) -> some View {
        Text(label)
            .font(T.font(size: 9, weight: .semibold))
            .monospacedDigit()
            .foregroundStyle(.white)
            .padding(.horizontal, 5)
            .padding(.vertical, 3)
            .background(hue.ink.opacity(0.75), in: RoundedRectangle(cornerRadius: 3))
    }

    private var accessibilityLabel: String {
        let start = DayMetrics.hourMinuteLabel(for: event.startHour)
        let end = DayMetrics.hourMinuteLabel(for: event.endHour)
        let dur = event.durationHours >= 1
            ? String(format: "%.0f hours", event.durationHours)
            : "\(Int(event.durationHours * 60)) minutes"
        let status = event.isPast ? "Done." : event.isNow ? "Happening now." : ""
        return "\(event.title), \(start) to \(end), \(dur). \(status)"
    }
}
