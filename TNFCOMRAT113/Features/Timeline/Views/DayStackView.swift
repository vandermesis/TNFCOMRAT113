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

                ZStack(alignment: .topLeading) {
                    // Background
                    T.paper.ignoresSafeArea()

                    // Hour rail — bottom layer
                    HourRailView(metrics: metrics)

                    // Ghost suggestions — behind event tiles
                    ForEach(gaps, id: \.startHour) { gap in
                        GhostSuggestionView(gap: gap, metrics: metrics)
                    }

                    // Event tiles
                    ForEach(events) { event in
                        EventTileView(event: event, metrics: metrics)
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
