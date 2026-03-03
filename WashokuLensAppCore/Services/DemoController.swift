import SwiftUI
#if canImport(UIKit)
import UIKit
#endif

/// Guided Demo の進行管理
@MainActor
final class DemoController: ObservableObject {
    @Published var currentStep: DemoStep = .start
    @Published var coachMessage: String = "Tap 'Next' to start the guided demo"
    @Published var coachTarget: CoachTarget? = .demoButton

    func advance(state: AppState) {
        guard let next = DemoStep(rawValue: currentStep.rawValue + 1) else {
            currentStep = .complete
            return
        }
        currentStep = next
        updateCoach(for: next, state: state)
    }

    private func updateCoach(for step: DemoStep, state: AppState) {
        switch step {
        case .start:
            coachMessage = "Let's explore Japanese food culture!"
            coachTarget = .demoButton

        case .storySushi:
            coachMessage = "Tap 'Story' to discover the meaning behind sushi"
            coachTarget = .storyTab
            loadSampleImage(.sushi, into: state)

        case .meaningPopup:
            coachMessage = "Tap a keyword like 'Prosperity' to see its symbolism"
            coachTarget = .symbolismKeyword

        case .explainability:
            coachMessage = "Tap 'Why this guess?' to see what AI focused on"
            coachTarget = .whyGuess

        case .howCard:
            coachMessage = "Tap 'How' to learn the proper way to eat"
            coachTarget = .howTab
            state.recordEmpathy(.viewedStory)

        case .tipCard:
            coachMessage = "Tap 'Tip' for practical travel tips"
            coachTarget = .tipTab
            state.recordEmpathy(.viewedHow)

        case .empathyComplete:
            coachMessage = "Your empathy meter is filling up!"
            coachTarget = .meter
            state.recordEmpathy(.viewedTip)
            state.recordEmpathy(.viewedSymbolism(keyword: "Prosperity"))
            state.recordEmpathy(.viewedSymbolism(keyword: "Longevity"))

        case .respectfulBite:
            coachMessage = "You've earned a Respectful Bite! 🏅"
            coachTarget = .badge

        case .lowConfidence:
            coachMessage = "Now let's try a tricky photo..."
            coachTarget = .pickerLink
            loadSampleImage(.lowConfidence, into: state)

        case .pickerSuggested:
            coachMessage = "When unsure, pick from suggestions"
            coachTarget = .suggested

        case .matchaStory:
            coachMessage = "Explore Matcha's cultural story"
            coachTarget = .storyTab
            loadSampleImage(.matcha, into: state)

        case .complete:
            coachMessage = "Now try it with your own dish! 🍣"
            coachTarget = nil
        }
    }

    func loadSampleImage(_ sample: SampleImage, into state: AppState) {
        #if canImport(UIKit)
        state.selectedImage = UIImage(named: sample.assetName)
        #endif
        state.topPredictions = sample.presetPredictions
        if let categoryID = sample.presetPredictions.first?.label {
            state.selectCategory(categoryID)
            HapticsManager.shared.dishIdentified()
        }
    }
}
