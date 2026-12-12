import Foundation

enum ArtDensity: String, CaseIterable {
    case minimal = "minimal"
    case balanced = "balanced"
    case lush = "lush"

    var multiplier: Double {
        switch self {
        case .minimal: return 0.7
        case .balanced: return 1.0
        case .lush: return 1.4
        }
    }
}
