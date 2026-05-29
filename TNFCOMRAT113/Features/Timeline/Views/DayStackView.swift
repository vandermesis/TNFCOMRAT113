import SwiftUI

// Assembles the full day-stack canvas: hour rail, ghost suggestions, event tiles, NOW line.
// Parent provides fixed height via GeometryReader; no internal scrolling.
struct DayStackView: View {
    let events: [TimelineEvent]
    let date: Date
    let nowHour: Double
    var onCaptureTap: (() -> Void)?
    var onJarTap: (() -> Void)?

    private var currentTitle: String {
        if let active = events.first(where: { $0.isNow }) { return active.title }
        if let next = events.first(where: { !$0.isPast }) { return next.title }
        return "Today"
    }

    private var currentSubtitle: String? {
        if let active = events.first(where: { $0.isNow }) {
            let start = DayMetrics.hourMinuteLabel(for: active.startHour)
            let end = DayMetrics.hourMinuteLabel(for: active.endHour)
            return "\(start) – \(end)"
        }
        if let next = events.first(where: { !$0.isPast }) {
            return "next · \(DayMetrics.hourMinuteLabel(for: next.startHour))"
        }
        return nil
    }

    var body: some View {
        VStack(spacing: 0) {
            AppHeaderView(date: date, title: currentTitle, subtitle: currentSubtitle)

            GeometryReader { geo in
                let metrics = DayMetrics(size: geo.size)
                let gaps = computeGaps(events: events,
                                       dayStart: metrics.dayStart,
                                       dayEnd: metrics.dayEnd)
                let eventPlacements = computeTilePlacements(events: events, metrics: metrics)
                let ghostPlacements = computeGhostPlacements(
                    gaps: gaps,
                    eventPlacements: eventPlacements,
                    metrics: metrics
                )

                ZStack(alignment: .topLeading) {
                    TimelineBackdropView(metrics: metrics)

                    ForEach(ghostPlacements) { placement in
                        GhostSuggestionView(
                            gap: placement.gap,
                            metrics: metrics,
                            tileTop: placement.top,
                            tileHeight: placement.height
                        )
                    }

                    HourRailView(metrics: metrics)

                    ForEach(eventPlacements) { placement in
                        EventTileView(
                            event: placement.event,
                            metrics: metrics,
                            tileTop: placement.top,
                            tileHeight: placement.height
                        )
                    }

                    LiveNowLineView(metrics: metrics)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }

            CaptureBarView(onCaptureTap: onCaptureTap, onJarTap: onJarTap)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
                .padding(.top, 8)
        }
        .background(.white)
    }
}

private struct TimelineTilePlacement: Identifiable {
    var id: UUID { event.id }
    let event: TimelineEvent
    let top: CGFloat
    let height: CGFloat

    var bottom: CGFloat { top + height }
}

private struct TimelineGhostPlacement: Identifiable {
    var id: Double { gap.startHour }
    let gap: TimeGap
    let top: CGFloat
    let height: CGFloat
}

private func computeTilePlacements(events: [TimelineEvent], metrics: DayMetrics) -> [TimelineTilePlacement] {
    var placements: [TimelineTilePlacement] = []
    var previousBottom: CGFloat = -metrics.tileGap

    for event in events.sorted(by: { $0.startHour < $1.startHour }) {
        let idealTop = metrics.y(for: event.startHour)
        let top = max(idealTop, previousBottom + metrics.tileGap)
        let height = metrics.tileHeight(forHours: event.durationHours)

        placements.append(TimelineTilePlacement(event: event, top: top, height: height))
        previousBottom = top + height
    }

    return placements
}

private func computeGhostPlacements(
    gaps: [TimeGap],
    eventPlacements: [TimelineTilePlacement],
    metrics: DayMetrics
) -> [TimelineGhostPlacement] {
    gaps.compactMap { gap in
        var top = metrics.y(for: gap.startHour)
        var bottom = metrics.y(for: gap.endHour) - metrics.tileGap

        for placement in eventPlacements {
            if placement.event.endHour <= gap.startHour {
                top = max(top, placement.bottom + metrics.tileGap)
            } else if placement.event.startHour >= gap.endHour {
                bottom = min(bottom, placement.top - metrics.tileGap)
            }
        }

        let height = bottom - top
        guard height >= metrics.minimumSecondaryTileHeight else { return nil }

        return TimelineGhostPlacement(gap: gap, top: top, height: height)
    }
}

private struct TimelineBackdropView: View {
    let metrics: DayMetrics

    var body: some View {
        ZStack(alignment: .topLeading) {
            Color.white

            ForEach(metrics.hourMarks, id: \.self) { hour in
                let yPos = metrics.y(for: Double(hour))
                Path { path in
                    path.move(to: CGPoint(x: metrics.hourLabelX, y: yPos))
                    path.addLine(to: CGPoint(x: metrics.tileRight, y: yPos))
                }
                .stroke(Color(hex: "#dedede"), lineWidth: 0.5)
            }
        }
        .frame(width: metrics.size.width, height: metrics.size.height)
        .accessibilityHidden(true)
    }
}
