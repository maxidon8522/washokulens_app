import SwiftUI

/// Empathy Meter — 文化的共感度の進捗表示（Designer aesthetic適用）
struct EmpathyMeterView: View {
    @EnvironmentObject var state: AppState

    @State private var animatedPercentage: Double = 0
    @State private var showMilestoneFlash = false

    var body: some View {
        VStack(spacing: 10) {
            // Header
            HStack {
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .font(.caption)
                        .foregroundStyle(Color.brandGold)
                    Text("Cultural Empathy")
                        .font(.system(size: 14, weight: .bold)) // Updated from Georgia
                        .foregroundStyle(Color.brandGold)
                }

                Spacer()

                Text("\(Int(state.empathyPercentage))%")
                    .font(.system(size: 13, weight: .bold).monospacedDigit())
                    .foregroundStyle(Color.brandGold)
                    .contentTransition(.numericText())
            }

            // Progress Bar — solid color
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    // Background track
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.brandLightGray.opacity(0.2))
                        .frame(height: 8)

                    // Filled bar
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.brandGold)
                        .frame(width: max(0, geo.size.width * CGFloat(animatedPercentage / 100)), height: 8)

                    // Milestone flash
                    if showMilestoneFlash {
                        RoundedRectangle(cornerRadius: 3)
                            .fill(Color.white.opacity(0.55))
                            .frame(width: geo.size.width * CGFloat(animatedPercentage / 100), height: 8)
                            .transition(.opacity)
                    }
                }
            }
            .frame(height: 8)
            .animation(.spring(response: 0.5, dampingFraction: 0.7), value: animatedPercentage)

            // Completion dots (How / Story / Tip)
            HStack(spacing: 8) {
                let cardActions: [EmpathyAction] = [.viewedHow, .viewedStory, .viewedTip]
                let labels = ["How", "Story", "Tip"]
                ForEach(Array(zip(cardActions, labels)), id: \.0) { action, label in
                    let completed = state.empathyActions.contains(action)
                    HStack(spacing: 4) {
                        Circle()
                            .fill(completed ? Color.brandGold : Color.white.opacity(0.2)) // Update from washiSurface
                            .frame(width: 7, height: 7)
                        Text(label)
                            .font(.system(size: 10, weight: completed ? .bold : .regular))
                            .foregroundStyle(completed ? Color.brandGold : .gray)
                    }
                    .scaleEffect(completed ? 1.0 : 0.9)
                    .animation(.spring(response: 0.3), value: completed)
                }
                Spacer()
            }

            // Message
            Text(state.empathyMessage)
                .font(.system(size: 11))
                .foregroundStyle(.gray)
                .frame(maxWidth: .infinity, alignment: .leading)
                .animation(.easeInOut, value: state.empathyMessage)
        }
        .padding(16)
        .background(Color.brandNavyDark) // Was lacquerDark
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.white.opacity(0.1), lineWidth: 1) // Update from washiSurface
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Cultural understanding: \(Int(state.empathyPercentage)) percent, \(state.empathyMessage)")
        .onAppear {
            withAnimation(.easeOut(duration: 0.6)) {
                animatedPercentage = state.empathyPercentage
            }
        }
        .onChange(of: state.empathyPercentage) { _, newValue in
            let oldValue = animatedPercentage
            withAnimation(.easeOut(duration: 0.4)) {
                animatedPercentage = newValue
            }
            if (oldValue < 50 && newValue >= 50) || (oldValue < 100 && newValue >= 100) {
                triggerMilestoneFlash()
                HapticsManager.shared.empathyMilestone()
            }
        }
    }

    private func triggerMilestoneFlash() {
        withAnimation(.easeIn(duration: 0.15)) { showMilestoneFlash = true }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            withAnimation(.easeOut(duration: 0.3)) { showMilestoneFlash = false }
        }
    }
}
