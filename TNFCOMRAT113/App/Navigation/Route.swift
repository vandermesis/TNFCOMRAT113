import Foundation

// Type-safe navigation destinations.
// F1: eventDetail destination is a stub — wired up fully in F2 (Quick Add).
enum Route: Hashable {
    case eventDetail(UUID)
    case settings
}
