import SwiftUI

// Assembles the full day-stack canvas: hour rail, ghost suggestions, event tiles, NOW line.
// Parent provides fixed height via GeometryReader; no internal scrolling.
struct DayStackView: View {
    let events:       [TimelineEvent]
    let date:         Date
    var onCaptureTap: (() -> Void)? = nil
    var onJarTap:     (() -> Void)? = nil

    var body: some View {
        VStack(spacing: 0) {
            AppHeaderView(date: date)

            GeometryReader { geo in
                let metrics = DayMetrics(size: geo.size)
                let gaps    = computeGaps(events: events,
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

                    // Ghost suggestions — behind event tiles
                    ForEach(ghostPlacements) { placement in
                        GhostSuggestionView(
                            gap: placement.gap,
                            metrics: metrics,
                            tileTop: placement.top,
                            tileHeight: placement.height
                        )
                    }

                    // Hour rail and calibration lines sit above transparent hints, below real events.
                    HourRailView(metrics: metrics)

                    // Event tiles
                    ForEach(eventPlacements) { placement in
                        EventTileView(
                            event: placement.event,
                            metrics: metrics,
                            tileTop: placement.top,
                            tileHeight: placement.height
                        )
                    }

                    // Live NOW line — wraps in periodic TimelineView
                    LiveNowLineView(metrics: metrics)
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }

            // Capture bar pinned at bottom
            CaptureBarView(onCaptureTap: onCaptureTap, onJarTap: onJarTap)
                .padding(.horizontal, 16)
                .padding(.bottom, 12)
                .padding(.top, 8)
        }
        .background(T.paper)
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
            LinearGradient(
                colors: [
                    T.paper,
                    T.skySoft.opacity(0.36),
                    T.paper,
                    T.sageSoft.opacity(0.34),
                    T.paper
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ForEach(metrics.hourMarks, id: \.self) { hour in
                let y = metrics.y(for: Double(hour))
                let isFocusWindow = (9...11).contains(hour) || (14...16).contains(hour)

                Rectangle()
                    .fill(
                        isFocusWindow
                        ? T.card.opacity(0.38)
                        : (hour.isMultiple(of: 2) ? .white.opacity(0.18) : T.paper2.opacity(0.18))
                    )
                    .frame(width: metrics.size.width, height: max(1, metrics.pxPerHour))
                    .position(x: metrics.size.width / 2, y: y + metrics.pxPerHour / 2)

                Path { path in
                    path.move(to: CGPoint(x: metrics.tileLeft - 10, y: y))
                    path.addLine(to: CGPoint(x: metrics.tileRight, y: y))
                }
                .stroke(T.hairline.opacity(hour.isMultiple(of: 6) ? 0.95 : 0.42), lineWidth: hour.isMultiple(of: 6) ? 1 : 0.5)
            }
        }
        .frame(width: metrics.size.width, height: metrics.size.height)
        .accessibilityHidden(true)
    }
}
