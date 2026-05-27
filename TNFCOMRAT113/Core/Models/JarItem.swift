import Foundation
import SwiftData

// A captured idea/task that hasn't been scheduled yet.
// Positioned in the Gravity Cloud by effort × energy coordinates.
// CloudKit-compatible: all properties have defaults.
@Model
final class JarItem {
    var id:           UUID    = UUID()
    var title:        String  = ""
    var iconName:     String? = nil   // SF Symbol name
    var tintTokenRaw: String? = nil   // EventHueName.rawValue
    var effortScore:  Double  = 0.5   // 0.0 (easy) … 1.0 (heavy)
    var energyScore:  Double  = 0.5   // 0.0 (draining) … 1.0 (energising)
    var createdAt:    Date    = Date.now

    init(
        title:        String,
        iconName:     String?       = nil,
        hueName:      EventHueName? = nil,
        effort:       Double        = 0.5,
        energy:       Double        = 0.5
    ) {
        self.title        = title
        self.iconName     = iconName
        self.tintTokenRaw = hueName?.rawValue
        self.effortScore  = effort
        self.energyScore  = energy
    }

    var hueName: EventHueName { EventHueName(rawValue: tintTokenRaw ?? "") ?? .sage }

    // Bubble diameter in points — scales with effort (heavier = bigger)
    var bubbleDiameter: CGFloat {
        max(36, min(62, 36 + CGFloat(effortScore) * 38))
    }
}
