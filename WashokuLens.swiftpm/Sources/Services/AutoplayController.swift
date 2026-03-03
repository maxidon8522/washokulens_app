import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// 60秒自動再生コントローラー
@MainActor
final class AutoplayController: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var isPlaying: Bool = false
    @Published var currentDescription: String = ""
    @Published var progress: Double = 0

    private var timer: Timer?
    private let totalDuration: TimeInterval = 60

    struct AutoplayStep {
        let delay: TimeInterval  // 開始からの絶対秒数
        let action: @MainActor (AppState) -> Void
        let description: String
    }

    let steps: [AutoplayStep] = [
        AutoplayStep(delay: 0, action: { state in
            state.reset()
            #if canImport(UIKit)
            state.selectedImage = UIImage(named: "IMG_1799")
            #endif
            state.topPredictions = [("sushi", 0.92), ("sashimi", 0.05)]
            state.selectCategory("sushi")
        }, description: "Loading Sushi sample"),

        AutoplayStep(delay: 5, action: { state in
            state.recordEmpathy(.viewedStory)
        }, description: "Opening Story + symbolism"),

        AutoplayStep(delay: 10, action: { state in
            state.showExplainability = true
        }, description: "Showing AI focus area"),

        AutoplayStep(delay: 16, action: { state in
            state.showExplainability = false
            state.recordEmpathy(.viewedHow)
        }, description: "Showing How to Eat"),

        AutoplayStep(delay: 22, action: { state in
            state.recordEmpathy(.viewedTip)
        }, description: "Showing Travel Tips"),

        AutoplayStep(delay: 28, action: { state in
            state.recordEmpathy(.viewedSymbolism(keyword: "Prosperity"))
            state.recordEmpathy(.viewedSymbolism(keyword: "Longevity"))
        }, description: "Empathy Meter completing"),

        AutoplayStep(delay: 34, action: { state in
            #if canImport(UIKit)
            state.selectedImage = UIImage(named: "sample_low_confidence")
            #endif
            state.topPredictions = [("sushi", 0.45), ("onigiri", 0.38)]
            state.chosenCategoryID = nil
            state.empathyScore = 0
            state.empathyActions = []
            state.respectfulBiteEarned = false
        }, description: "Switching to low-confidence sample"),

        AutoplayStep(delay: 42, action: { state in
            state.selectCategory("matcha")
            #if canImport(UIKit)
            state.selectedImage = UIImage(named: "sample_matcha")
            #endif
            state.topPredictions = [("matcha", 0.88), ("soba", 0.04)]
        }, description: "Auto-selecting Matcha"),

        AutoplayStep(delay: 52, action: { state in
            state.recordEmpathy(.viewedStory)
        }, description: "Matcha story exploration"),

        AutoplayStep(delay: 58, action: { _ in
            // Demo complete — no state changes
        }, description: "Demo complete! 🎉")
    ]

    func start(state: AppState) {
        isPlaying = true
        currentStep = 0
        currentDescription = steps.first?.description ?? ""
        progress = 0
        executeStep(0, state: state)
        startProgressTimer()
    }

    func stop() {
        isPlaying = false
        timer?.invalidate()
        timer = nil
    }

    /// Guided Demo に切替
    func takeOver() -> DemoController {
        stop()
        let guided = DemoController()
        let stepIndex = min(currentStep, DemoStep.allCases.count - 1)
        guided.currentStep = DemoStep(rawValue: stepIndex) ?? .start
        return guided
    }

    private func executeStep(_ index: Int, state: AppState) {
        guard index < steps.count, isPlaying else {
            isPlaying = false
            return
        }
        let step = steps[index]
        let delay: TimeInterval
        if index == 0 {
            delay = 0
        } else {
            delay = step.delay - steps[index - 1].delay
        }

        timer = Timer.scheduledTimer(withTimeInterval: max(delay, 0.1), repeats: false) { [weak self] _ in
            Task { @MainActor in
                guard let self = self, self.isPlaying else { return }
                step.action(state)
                self.currentStep = index + 1
                self.currentDescription = step.description
                if index + 1 < self.steps.count {
                    self.executeStep(index + 1, state: state)
                } else {
                    self.isPlaying = false
                }
            }
        }
    }

    private func startProgressTimer() {
        let startTime = Date()
        Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] timer in
            Task { @MainActor in
                guard let self = self else { timer.invalidate(); return }
                guard self.isPlaying else { timer.invalidate(); return }
                let elapsed = Date().timeIntervalSince(startTime)
                self.progress = min(elapsed / self.totalDuration, 1.0)
            }
        }
    }
}
