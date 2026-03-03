import SwiftUI

/// Respectful Bite 達成ビュー — 全 Empathy ポイント獲得時に表示（Designer aesthetic適用）
struct RespectfulBiteView: View {
    @EnvironmentObject var state: AppState

    @State private var isAppearing = false
    @State private var showGlow = false

    var body: some View {
        VStack(spacing: 16) {
            // Badge with glow
            ZStack {
                Circle()
                    .fill(Color.brandGold.opacity(showGlow ? 0.18 : 0.06))
                    .frame(width: 110, height: 110)
                    .scaleEffect(showGlow ? 1.15 : 0.9)
                    .animation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true), value: showGlow)

                Text("🏅")
                    .font(.system(size: 56))
                    .scaleEffect(isAppearing ? 1.0 : 0.3)
                    .opacity(isAppearing ? 1.0 : 0.0)
            }

            // Title
            Text("Respectful Bite Earned!")
                .font(.system(size: 22, weight: .bold)) // Update from serifDisplay
                .foregroundStyle(Color.white) // Update from paperWhite
                .opacity(isAppearing ? 1.0 : 0.0)
                .offset(y: isAppearing ? 0 : 10)

            // Description
            Text("You've explored this dish with cultural curiosity — learning how to eat it, its story, and practical tips.")
                .font(.system(size: 13))
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
                .opacity(isAppearing ? 1.0 : 0.0)

            // Next step suggestion
            if let category = state.activeCategory {
                VStack(spacing: 10) {
                    Rectangle()
                        .fill(Color.brandGold.opacity(0.25))
                        .frame(height: 1)

                    HStack(spacing: 8) {
                        Image(systemName: "hand.raised.fill")
                            .font(.caption)
                            .foregroundStyle(Color.brandGold)
                        Text("Next step:")
                            .font(.system(size: 11, weight: .bold))
                            .tracking(2)
                            .foregroundStyle(Color.brandGold)
                    }

                    Text("\"\(category.cards.tip.respectfulFallback)\"")
                        .font(.system(size: 14, weight: .regular)) // Update from Georgia-Italic
                        .foregroundStyle(Color.brandGold) // Update from kintsugiGoldLight
                        .multilineTextAlignment(.center)
                }
                .opacity(isAppearing ? 1.0 : 0.0)
            }
        }
        .padding(24)
        .frame(maxWidth: .infinity)
        .background(Color.brandNavyDark)
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.brandGold.opacity(0.35), lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.brandGold)
                .frame(width: 4)
        }
        .clipShape(RoundedRectangle(cornerRadius: 4))
        .goldGlow()
        .onAppear {
            withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                isAppearing = true
            }
            withAnimation(.easeInOut(duration: 0.3).delay(0.3)) {
                showGlow = true
            }
            HapticsManager.shared.respectfulBite()
        }
    }
}
