#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
public typealias UIImage = NSImage
#endif
import SwiftUI
import Combine

/// アプリ全体の Single Source of Truth
/// 全画面がこのオブジェクトを @EnvironmentObject で参照する
@MainActor
final class AppState: ObservableObject {

    // ─── Image & ML ───
    @Published var selectedImage: UIImage? = nil
    @Published var topPredictions: [(label: String, confidence: Double)] = []

    // ─── User Override ───
    @Published var chosenCategoryID: String? = nil

    // ─── Data ───
    @Published var db: WashokuData? = nil

    // ─── Empathy Meter ───
    @Published var empathyScore: Int = 0
    @Published var empathyActions: Set<EmpathyAction> = []
    @Published var respectfulBiteEarned: Bool = false

    // ─── Demo Mode ───
    @Published var isDemoMode: Bool = false
    @Published var isAutoplayMode: Bool = false

    // ─── Explainability ───
    @Published var saliencyImage: UIImage? = nil
    @Published var showExplainability: Bool = false

    // ─── Accessibility Preview ───
    @Published var simulateReduceTransparency: Bool = false
    @Published var simulateLargeType: Bool = false

    // MARK: - Derived Properties

    /// ML 予測の第1候補カテゴリID
    var predictedCategoryID: String? {
        topPredictions.first?.label
    }

    /// ML 予測の第1候補の信頼度
    var confidence: Double {
        topPredictions.first?.confidence ?? 0.0
    }

    /// 信頼度レベル（3段階）
    var confidenceLevel: ConfidenceLevel {
        if topPredictions.isEmpty { return .unidentified }
        return confidence >= Constants.confidenceThreshold ? .confident : .notSure
    }

    /// ユーザー選択 or ML予測 の有効カテゴリID
    var activeCategoryID: String? {
        chosenCategoryID ?? predictedCategoryID
    }

    /// 有効カテゴリに対応する WashokuCategory
    var activeCategory: WashokuCategory? {
        guard let id = activeCategoryID else { return nil }
        return db?.categories.first { $0.id == id }
    }

    /// Empathy Meter の最大スコア（全カテゴリ共通の固定値）
    var empathyMaxScore: Int {
        Constants.empathyMaxScore
    }

    /// Empathy の進捗パーセンテージ（0〜100）
    var empathyPercentage: Double {
        guard empathyMaxScore > 0 else { return 0 }
        return Double(empathyScore) / Double(empathyMaxScore) * 100
    }

    /// Empathy の進捗メッセージ
    var empathyMessage: String {
        switch empathyPercentage {
        case 0..<30:   return "Just eating"
        case 30..<70:  return "Getting curious"
        case 70..<100: return "Almost there!"
        default:       return "Tasting the culture!"
        }
    }
}

// MARK: - Actions
extension AppState {

    /// 全状態をリセット（Try another / Home に戻る時）
    func reset() {
        selectedImage = nil
        topPredictions = []
        chosenCategoryID = nil
        empathyScore = 0
        empathyActions = []
        respectfulBiteEarned = false
        isDemoMode = false
        isAutoplayMode = false
        saliencyImage = nil
        showExplainability = false
    }

    /// Empathy スコアを加算（同一アクションは重複加点しない）
    func recordEmpathy(_ action: EmpathyAction) {
        guard !empathyActions.contains(action) else { return }
        empathyActions.insert(action)
        empathyScore += 1
        if empathyScore >= empathyMaxScore {
            respectfulBiteEarned = true
        }
    }

    /// カテゴリを手動選択（Empathyはリセット、画像はクリア）
    func selectCategory(_ id: String) {
        chosenCategoryID = id
        empathyScore = 0
        empathyActions = []
        respectfulBiteEarned = false
        // Avoid setting selectedImage to nil if it was just loaded by a sample function
        if selectedImage == nil {
            saliencyImage = nil
        }
    }
}

// MARK: - Enums
extension AppState {
    enum ConfidenceLevel {
        case confident      // >= 0.8
        case notSure        // < 0.8
        case unidentified   // 0.0 or empty
        
        var icon: String {
            switch self {
            case .confident: return "checkmark.circle.fill"
            case .notSure:   return "exclamationmark.triangle.fill"
            case .unidentified: return "questionmark.circle.fill"
            }
        }
        
        var label: String {
            switch self {
            case .confident: return "Confident match"
            case .notSure:   return "Seems like..."
            case .unidentified: return "Couldn't identify"
            }
        }
        
        var color: Color {
            switch self {
            case .confident: return .green
            case .notSure:   return .orange
            case .unidentified: return .gray
            }
        }
    }
}
