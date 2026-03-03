import SwiftUI

/// ヒートマップのオーバーレイおよび操作ボタン
struct ExplainabilityView: View {
    @EnvironmentObject var state: AppState
    
    // エンジンは都度生成またはDI（ここでは簡易的に生成）
    private let engine = SaliencyEngine()

    var body: some View {
        VStack(spacing: 8) {
            // Explainability Toggle Button
            Button {
                withAnimation(.easeInOut) {
                    state.showExplainability.toggle()
                    if state.showExplainability {
                        HapticsManager.shared.explainabilityShown()
                    }
                }
                // 表示かつデータ未生成なら生成
                if state.showExplainability && state.saliencyImage == nil {
                    generateSaliency()
                }
            } label: {
                HStack(spacing: 6) {
                    Image(systemName: state.showExplainability ? "eye.slash.fill" : "eye.trianglebadge.exclamationmark.fill")
                    Text(state.showExplainability ? "Hide AI Focus" : "Why this guess?")
                }
                .font(.subheadline.weight(.bold))
                .padding(.horizontal, 14)
                .padding(.vertical, 10)
                .background(
                    state.showExplainability
                        ? AnyShapeStyle(Color.brandNavyDark)
                        : AnyShapeStyle(.white.opacity(0.05)),
                    in: Capsule()
                )
                .foregroundStyle(state.showExplainability ? Color.brandLightGray : Color.brandGold)
                .overlay(
                    Capsule().stroke(Color.brandGold.opacity(0.3), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)

            // 免責文 (修正 H)
            if state.showExplainability {
                Text("This highlights regions that influenced the guess — not a certainty.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 16)
                    .transition(.opacity.combined(with: .scale(scale: 0.95)))
            }
        }
    }
    
    private func generateSaliency() {
        guard let originalImage = state.selectedImage else { return }
        
        Task {
            // アクセシビリティ設定に応じて生成ロジックを分岐
            // Reduce Transparency が ON なら輪廓抽出
            // ここでは AppState のシミュレーションフラグまたは環境設定を参照すべきだが、
            // 簡易的に通常生成を行う。Accessibility対応は Step 18 で強化。
            if let map = await engine.generateSaliencyMap(from: originalImage) {
                await MainActor.run {
                    withAnimation {
                        state.saliencyImage = map
                    }
                }
            }
        }
    }
}

/// 画像の上にヒートマップを重ねるオーバーレイ View
struct SaliencyOverlay: View {
    @EnvironmentObject var state: AppState
    
    var body: some View {
        if state.showExplainability, let map = state.saliencyImage {
            #if canImport(UIKit)
             Image(uiImage: map)
                .resizable()
                .scaledToFill()
                .opacity(0.6)
                .allowsHitTesting(false)
                .transition(.opacity)
            #elseif canImport(AppKit)
             Image(nsImage: map)
                .resizable()
                .scaledToFill()
                .opacity(0.6)
                .allowsHitTesting(false)
                .transition(.opacity)
            #endif
        }
    }
}
