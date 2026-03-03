import Foundation

/// デモの進行ステップ（DemoController / AutoplayController 共有）
enum DemoStep: Int, CaseIterable {
    case start
    case storySushi
    case meaningPopup
    case explainability
    case howCard
    case tipCard
    case empathyComplete
    case respectfulBite
    case lowConfidence
    case pickerSuggested
    case matchaStory
    case complete
}

/// コーチマークのターゲット要素
enum CoachTarget {
    case demoButton
    case storyTab
    case symbolismKeyword
    case whyGuess
    case howTab
    case tipTab
    case meter
    case badge
    case pickerLink
    case suggested
    case tryAnother
}

/// サンプル画像のプリセット定義
enum SampleImage: CaseIterable {
    case sushi
    case matcha
    case lowConfidence

    var assetName: String {
        switch self {
        case .sushi:         return "IMG_1799"
        case .matcha:        return "sample_matcha"
        case .lowConfidence: return "sample_low_confidence"
        }
    }

    var presetPredictions: [(label: String, confidence: Double)] {
        switch self {
        case .sushi:         return [("sushi", 0.92), ("sashimi", 0.05)]
        case .matcha:        return [("matcha", 0.88), ("soba", 0.04)]
        case .lowConfidence: return [("sushi", 0.45), ("onigiri", 0.38)]
        }
    }
}
