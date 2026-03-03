import Foundation
#if canImport(UIKit)
import UIKit
#endif
import QuartzCore

/// 触覚フィードバックマネージャー（クールダウン付き）
final class HapticsManager {
    static let shared = HapticsManager()
    private var lastFireTime: CFTimeInterval = 0
    private let cooldown: CFTimeInterval = 0.15 // 150ms

    private init() {}

    private func throttled(_ block: () -> Void) {
        let now = CACurrentMediaTime()
        guard now - lastFireTime >= cooldown else { return }
        lastFireTime = now
        block()
    }

    /// ML 識別成功時
    func dishIdentified() {
        #if canImport(UIKit) && !os(watchOS)
        throttled { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        #endif
    }

    /// カードタブ切替時
    func cardSwitched() {
        #if canImport(UIKit) && !os(watchOS)
        throttled { UISelectionFeedbackGenerator().selectionChanged() }
        #endif
    }

    /// ML 識別失敗時
    func identificationFailed() {
        #if canImport(UIKit) && !os(watchOS)
        throttled { UINotificationFeedbackGenerator().notificationOccurred(.error) }
        #endif
    }

    /// Symbolism ポップアップ表示時
    func meaningPopup() {
        #if canImport(UIKit) && !os(watchOS)
        throttled { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        #endif
    }

    /// Explainability (Saliency) 表示時
    func explainabilityShown() {
        #if canImport(UIKit) && !os(watchOS)
        throttled { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
        #endif
    }

    /// Empathy Meter マイルストーン到達時
    func empathyMilestone() {
        #if canImport(UIKit) && !os(watchOS)
        throttled { UINotificationFeedbackGenerator().notificationOccurred(.success) }
        #endif
    }

    /// Respectful Bite 獲得時
    func respectfulBite() {
        #if canImport(UIKit) && !os(watchOS)
        throttled { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
        #endif
    }
}
