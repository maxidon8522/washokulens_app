import SwiftUI

/// Reduce Motion 対応のアニメーションヘルパー
/// - Reduce Motion ON:  easeInOut(0.15) — 最小限のフェード
/// - Reduce Motion OFF: spring(0.4, 0.8) — リッチなスプリング
enum AdaptiveAnimation {

    /// Reduce Motion 設定に応じた標準アニメーション
    static func standard(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: 0.15)
            : .spring(response: 0.4, dampingFraction: 0.8)
    }

    /// コンテンツ切替用（カードタブなど）
    static func contentSwitch(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: 0.1)
            : .easeInOut(duration: 0.2)
    }

    /// スケールポップ（バッジ出現など）
    static func pop(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: 0.15)
            : .spring(response: 0.5, dampingFraction: 0.7)
    }

    /// ゲージ伸長
    static func gauge(reduceMotion: Bool) -> Animation {
        reduceMotion
            ? .easeInOut(duration: 0.2)
            : .easeOut(duration: 0.6)
    }
}

// MARK: - View Extension

extension View {
    /// Reduce Motion に適応するアニメーション修飾子
    func adaptiveAnimation<V: Equatable>(
        _ reduceMotion: Bool,
        value: V,
        style: AdaptiveAnimationStyle = .standard
    ) -> some View {
        let animation: Animation = switch style {
        case .standard: AdaptiveAnimation.standard(reduceMotion: reduceMotion)
        case .contentSwitch: AdaptiveAnimation.contentSwitch(reduceMotion: reduceMotion)
        case .pop: AdaptiveAnimation.pop(reduceMotion: reduceMotion)
        case .gauge: AdaptiveAnimation.gauge(reduceMotion: reduceMotion)
        }
        return self.animation(animation, value: value)
    }
}

enum AdaptiveAnimationStyle {
    case standard
    case contentSwitch
    case pop
    case gauge
}
