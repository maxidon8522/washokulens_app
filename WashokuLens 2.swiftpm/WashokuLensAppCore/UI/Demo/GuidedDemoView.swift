import SwiftUI

/// Guided Demo — コーチマーク付きのインタラクティブなデモ
struct GuidedDemoView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router
    @StateObject private var demo = DemoController()

    var body: some View {
        ZStack {
            Color.brandNavy.ignoresSafeArea()
            // Removed KintsugiBackground


            VStack(spacing: 0) {
                // Header
                darkStickyHeader(title: "Guided Demo", router: router)

                // Gold progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Color.white.opacity(0.08)
                        Rectangle()
                            .fill(WashokuGradients.goldLeaf)
                            .frame(width: geo.size.width * (Double(demo.currentStep.rawValue) / Double(DemoStep.allCases.count - 1)))
                            .goldGlow()
                            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: demo.currentStep)
                    }
                }
                .frame(height: 3)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Coach card
                        coachCard.padding(.horizontal, 16).padding(.top, 12)

                        if state.activeCategory != nil {
                            demoContent.padding(.horizontal, 16)
                        } else {
                            welcomeSection.padding(.horizontal, 16)
                        }
                    }
                    .padding(.bottom, 24)
                }

                // Bottom action bar
                bottomBar
            }
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
        .onAppear {
            demo.loadSampleImage(.sushi, into: state)
        }
    }

    // MARK: - Coach Card
    private var coachCard: some View {
        HStack(spacing: 14) {
            Image(systemName: coachIcon)
                .font(.title2)
                .foregroundStyle(Color.white)
                .frame(width: 46, height: 46)
                .background(Color.brandSoftRed) // Update from lacquerRed
                .clipShape(Circle())

            VStack(alignment: .leading, spacing: 4) {
                Text("GUIDE")
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Color.brandGold)
                    .tracking(3)
                Text(demo.coachMessage)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white)
                    .lineLimit(3)
            }
            Spacer()
        }
        .padding(14)
        .background(Color.brandNavyDark)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.brandGold.opacity(0.25), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .animation(.easeInOut, value: demo.currentStep)
    }

    private var coachIcon: String {
        switch demo.currentStep {
        case .complete: return "checkmark.circle.fill"
        case .start: return "hand.wave.fill"
        default: return "hand.point.right.fill"
        }
    }

    // MARK: - Welcome
    private var welcomeSection: some View {
        VStack(spacing: 16) {
            Text("🍣")
                .font(.system(size: 64))
                .shadow(color: Color.brandGold.opacity(0.3), radius: 20)
            Text("Welcome to Washoku Lens")
                .font(.system(size: 24, weight: .bold)) // Update from serifDisplay
                .foregroundStyle(Color.white)
                .multilineTextAlignment(.center)
            Text("Experience a guided tour of cultural Japanese cuisine learning")
                .font(.system(size: 15, weight: .medium))
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
        }
        .padding(.top, 40)
    }

    // MARK: - Demo Content
    private var demoContent: some View {
        VStack(spacing: 16) {
            if let category = state.activeCategory {
                VStack(spacing: 8) {
                    Text(category.emoji)
                        .font(.system(size: 48))
                    Text(category.displayName)
                        .font(.system(size: 28, weight: .bold)) // Update from serifDisplay
                        .foregroundStyle(Color.white)
                    Text(category.pronunciation)
                        .font(.system(size: 14, weight: .medium))
                        .foregroundStyle(.gray)
                }

                demoCardForStep(category: category)
                EmpathyMeterView()

                if state.respectfulBiteEarned {
                    RespectfulBiteView()
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
    }

    @ViewBuilder
    private func demoCardForStep(category: WashokuCategory) -> some View {
        switch demo.currentStep {
        case .howCard:
            HowCardView(card: category.cards.how)
        case .tipCard:
            TipCardView(card: category.cards.tip)
        default:
            StoryCardView(card: category.cards.story) { _ in }
        }
    }

    // MARK: - Bottom Bar
    private var bottomBar: some View {
        HStack(spacing: 12) {
            if demo.currentStep != .start {
                Button("Exit Demo") {
                    state.isDemoMode = false
                    router.popToRoot()
                }
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(.gray)
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .liquidGlass(cornerRadius: 8)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            }

            Spacer()

            if demo.currentStep == .complete {
                Button("Try Your Own!") {
                    state.isDemoMode = false
                    state.reset()
                    router.popToRoot()
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.brandNavyDark)
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
                .background(Color.brandLightGray)
                .clipShape(RoundedRectangle(cornerRadius: 8))
            } else {
                Button {
                    demo.advance(state: state)
                    HapticsManager.shared.cardSwitched()
                } label: {
                    HStack(spacing: 8) {
                        Text("Next")
                            .font(.system(size: 14, weight: .bold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundStyle(Color.brandNavyDark)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 12)
                    .background(Color.brandLightGray)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.brandNavyDark) // Update from lacquerDark
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.white.opacity(0.05))
                .frame(height: 1)
        }
    }
}
