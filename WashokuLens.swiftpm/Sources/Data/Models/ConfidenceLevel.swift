import Foundation

/// ML 判定の信頼度レベル
enum ConfidenceLevel {
    case confident      // ≥ 0.8  → ✅
    case notSure        // < 0.8  → ⚠️
    case unidentified   // empty  → ❌

    var icon: String {
        switch self {
        case .confident:    return "✅"
        case .notSure:      return "⚠️"
        case .unidentified: return "❌"
        }
    }

    var label: String {
        switch self {
        case .confident:    return "Confident"
        case .notSure:      return "Not sure — choose a dish"
        case .unidentified: return "Couldn't identify this dish"
        }
    }
}
