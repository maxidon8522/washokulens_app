import Foundation

/// Empathy Meter のスコア加算イベント
/// Set<EmpathyAction> で管理し、同一アクションの重複加点を防止
enum EmpathyAction: Hashable {
    case viewedHow
    case viewedStory
    case viewedTip
    case viewedSymbolism(keyword: String)
}
