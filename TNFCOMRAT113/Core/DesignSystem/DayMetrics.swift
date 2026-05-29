import CoreGraphics
import Foundation

// Geometry constants for the Day Stack timeline.
// The whole day (00:00–23:59) fits in a fixed-height view — no scrolling.
// All values adapt to the actual screen height via pxPerHour.
struct DayMetrics: Sendable {
    let size: CGSize

    // Day bounds
    let dayStart: Double = Scheduling.dayStart
    let dayEnd:   Double = Scheduling.dayEnd
    var totalHours: Double { dayEnd - dayStart } // 24h
    var hourMarks: [Int] { Array(Int(dayStart)...Int(dayEnd)) }

    // Horizontal rails
    let hourLabelX: CGFloat = 16  // left edge of hour label column
    let railX:      CGFloat = 66  // spine / gradient bar centre
    let tileLeft:   CGFloat = 90  // event tile left edge
    var tileRight:  CGFloat { size.width - 8 }
    var tileWidth:  CGFloat { tileRight - tileLeft }
    let tileGap:    CGFloat = 8
    let minimumSecondaryTileHeight: CGFloat = 22

    // Vertical: pxPerHour fills the available height exactly
    var pxPerHour: CGFloat { size.height / CGFloat(totalHours) }

    // y-offset of a fractional hour from the top of the timeline area (NOT the screen)
    func y(for hour: Double) -> CGFloat {
        CGFloat(hour - dayStart) * pxPerHour
    }

    // Height of an event tile, leaving visual air between adjacent slots.
    func tileHeight(forHours hours: Double) -> CGFloat {
        max(32, CGFloat(hours) * pxPerHour - tileGap)
    }

    // Fractional hours from a Calendar-components hour/minute pair
    static func fractionalHour(hour: Int, minute: Int) -> Double {
        Double(hour) + Double(minute) / 60.0
    }

    // Display fractional hours as fixed-width 24-hour time, e.g. 9.5 -> "09:30".
    // Hours > 23 wrap around midnight (e.g. 25.0 -> "01:00") for overnight windows.
    static func hourMinuteLabel(for hour: Double) -> String {
        let totalMinutes = Int((hour * 60).rounded())
        let hours = (totalMinutes / 60) % 24
        let minutes = totalMinutes % 60
        return String(format: "%02d:%02d", hours, minutes)
    }
}
