import SwiftUI

enum Constants {
    // MARK: - ML
    static let confidenceThreshold: Double = 0.8
    static let topK: Int = 2
    static let inputResolution: Int = 224

    // MARK: - UI
    static let minTapTarget: CGFloat = 44
    static let cardCornerRadius: CGFloat = 16
    static let heroAnimationID = "dishPhoto"

    // MARK: - Empathy (固定スコア: 全カテゴリ共通)
    static let empathyMaxScore = 5  // 3カード + 2 Symbolism

    // MARK: - Autoplay
    static let autoplayDuration: TimeInterval = 60
    static let quickTourDuration: TimeInterval = 60

    // MARK: - Size Budget (bytes)
    static let maxMLModelSize = 6 * 1024 * 1024      // 6 MB
    static let maxJSONSize = 512 * 1024               // 0.5 MB
    static let maxSampleImagesSize = 3 * 1024 * 1024  // 3 MB
    static let maxZIPSize = 25 * 1024 * 1024          // 25 MB

    // MARK: - Haptics
    static let hapticsCooldown: CFTimeInterval = 0.15  // 150ms

    // MARK: - Branding
    static let tagline = "Eat it right. Feel the story."
    static let valueLine = "Turn eating into cultural understanding."
}
