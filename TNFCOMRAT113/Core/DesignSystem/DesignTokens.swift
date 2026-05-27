import SwiftUI

// Design tokens mapped 1:1 from tnf-system.jsx T{} object.
// Neurodivergent-tuned: warm off-white bg, warm-gray ink, calm semantic palette,
// all tokens paired with shape/label (never color as sole differentiator).
enum T {
    // MARK: Surfaces
    static let paper    = Color(hex: "#f3eee4") // screen background — warm cream
    static let paper2   = Color(hex: "#ebe5d8") // receding zones
    static let card     = Color(hex: "#fbf8f1") // raised surface
    static let cardSoft = Color(hex: "#f7f3ea") // soft card

    // MARK: Ink
    static let ink      = Color(hex: "#2a261f") // primary — warm dark, not pure black
    static let ink2     = Color(hex: "#6b6357") // secondary
    static let ink3     = Color(hex: "#a8a094") // tertiary / disabled
    static let hairline = Color(hex: "#2a261f").opacity(0.10)

    // MARK: Semantic (color-blind safe — never red/green pairs)
    static let sage      = Color(hex: "#6e8d6f")
    static let sageSoft  = Color(hex: "#d9e3d4")
    static let sky       = Color(hex: "#4d7da9")
    static let skySoft   = Color(hex: "#d7e4ef")
    static let amber     = Color(hex: "#c4934f") // NOW / attention
    static let amberSoft = Color(hex: "#f0e0c3")
    static let plum      = Color(hex: "#8e6a8a")
    static let plumSoft  = Color(hex: "#e6dce5")

    // MARK: Radii
    static let r1: CGFloat = 12
    static let r2: CGFloat = 18
    static let r3: CGFloat = 24
    static let r4: CGFloat = 32

    // MARK: Typography
    // Atkinson Hyperlegible: independently tested for legibility across dyslexia & low-vision
    // guidance. Falls back gracefully to system font if not bundled yet.
    static func font(_ style: Font.TextStyle = .body, size: CGFloat? = nil, weight: Font.Weight = .regular) -> Font {
        let base: Font = size != nil
            ? .custom("Atkinson Hyperlegible", fixedSize: size!)
            : .custom("Atkinson Hyperlegible", size: 17, relativeTo: style)
        return base.weight(weight)
    }
}
