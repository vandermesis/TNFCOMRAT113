import SwiftUI

// Per-event color triple (ink / soft / mid) — one per task category.
// Palette chosen for color-blind safety and low-saturation dyslexia friendliness.
struct EventHue {
    let ink: Color
    let soft: Color
    let mid: Color
}

// String-raw for CloudKit and SwiftData stability.
enum EventHueName: String, CaseIterable, Sendable {
    case amber, sage, sky, plum, mint, ochre, coral, lilac

    var colors: EventHue {
        switch self {
        case .amber: return EventHue(ink: Color(hex: "#a26d2c"), soft: Color(hex: "#f4d9a3"), mid: Color(hex: "#e8b56e"))
        case .sage:  return EventHue(ink: Color(hex: "#3f5b40"), soft: Color(hex: "#cfe1cc"), mid: Color(hex: "#9fc09c"))
        case .sky:   return EventHue(ink: Color(hex: "#2c4f74"), soft: Color(hex: "#cbdcec"), mid: Color(hex: "#9cbed8"))
        case .plum:  return EventHue(ink: Color(hex: "#5d4259"), soft: Color(hex: "#e4d2e3"), mid: Color(hex: "#c79cc6"))
        case .mint:  return EventHue(ink: Color(hex: "#326253"), soft: Color(hex: "#cee8da"), mid: Color(hex: "#9fceb9"))
        case .ochre: return EventHue(ink: Color(hex: "#7c6924"), soft: Color(hex: "#efe2a3"), mid: Color(hex: "#dbc56e"))
        case .coral: return EventHue(ink: Color(hex: "#9c4e35"), soft: Color(hex: "#ffdf85"), mid: Color(hex: "#ff5656"))
        case .lilac: return EventHue(ink: Color(hex: "#4a4374"), soft: Color(hex: "#b0a9f8"), mid: Color(hex: "#ff9af2"))
        }
    }
}

// Design-glyph name → SF Symbol name. Stored as raw strings in the model;
// resolved to SF Symbols at render time so the model stays format-agnostic.
enum AppGlyph: String, Sendable {
    case shield, target, fork, wave, moon, video, book, walk, spark
    case pen, note, mug, phone, mountain, leaf, guitar, plus, mic
    case search, check, compass, sliders, jar, close, undo
    case arrowRight = "arrow-right"
    case arrowUp    = "arrow-up"
    case arrowDown  = "arrow-down"

    var symbolName: String {
        switch self {
        case .shield:     return "shield"
        case .target:     return "target"
        case .fork:       return "fork.knife"
        case .wave:       return "waveform"
        case .moon:       return "moon.fill"
        case .video:      return "video.fill"
        case .book:       return "book.fill"
        case .walk:       return "figure.walk"
        case .spark:      return "sparkles"
        case .pen:        return "pencil"
        case .note:       return "note.text"
        case .mug:        return "cup.and.saucer.fill"
        case .phone:      return "phone.fill"
        case .mountain:   return "mountain.2.fill"
        case .leaf:       return "leaf.fill"
        case .guitar:     return "music.note"
        case .plus:       return "plus"
        case .mic:        return "mic.fill"
        case .search:     return "magnifyingglass"
        case .check:      return "checkmark"
        case .compass:    return "location.north.fill"
        case .sliders:    return "slider.horizontal.3"
        case .jar:        return "tray"
        case .close:      return "xmark"
        case .undo:       return "arrow.uturn.backward"
        case .arrowRight: return "arrow.right"
        case .arrowUp:    return "chevron.up"
        case .arrowDown:  return "chevron.down"
        }
    }

    // Resolve a raw glyph-name string to an SF Symbol name; falls back to circle.fill.
    static func symbolName(for rawName: String) -> String {
        AppGlyph(rawValue: rawName)?.symbolName ?? rawName
    }
}
