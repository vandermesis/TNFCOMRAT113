import CoreGraphics

// Geometry constants for the Day Stack timeline.
// The whole day (00:00–23:59) fits in a fixed-height view — no scrolling.
// All values adapt to the actual screen height via pxPerHour.
struct DayMetrics: Sendable {
    let size: CGSize

    // Day bounds
    let dayStart: Double = Scheduling.dayStart
    let dayEnd:   Double = Scheduling.dayEnd
    var totalHours: Double { dayEnd - dayStart } // 24h
    var hourMarks: [Int] { Array(Int(dayStart)..<Int(dayEnd)) }

    // Horizontal rails
    let hourLabelX: CGFloat = 14  // right edge of hour label column
    let railX:      CGFloat = 62  // spine / dot centre
    let tileLeft:   CGFloat = 88  // event tile left edge
    var tileRight:  CGFloat { size.width - 28 } // 28pt right margin
    var tileWidth:  CGFloat { tileRight - tileLeft }

    // Vertical: pxPerHour fills the available height exactly
    var pxPerHour: CGFloat { size.height / CGFloat(totalHours) }

    // y-offset of a fractional hour from the top of the timeline area (NOT the screen)
    func y(for hour: Double) -> CGFloat {
        CGFloat(hour - dayStart) * pxPerHour
    }

    // Height of an event tile (min 36pt to stay tappable at small durations)
    func tileHeight(forHours hours: Double) -> CGFloat {
        max(36, CGFloat(hours) * pxPerHour - 4)
    }

    // Fractional hours from a Calendar-components hour/minute pair
    static func fractionalHour(hour: Int, minute: Int) -> Double {
        Double(hour) + Double(minute) / 60.0
    }
}
