import SwiftUI

struct CulturalBadgeView: View {
    @State private var isAnimating = false

    var body: some View {
        HStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.brandGold.opacity(0.15))
                    .frame(width: 60, height: 60)
                    .scaleEffect(isAnimating ? 1.1 : 0.95)
                    .animation(.easeInOut(duration: 1.4).repeatForever(autoreverses: true), value: isAnimating)

                Image(systemName: "laurel.leading")
                    .font(.title2)
                    .foregroundStyle(Color.brandGold)
                    .offset(x: -20)

                Image(systemName: "laurel.trailing")
                    .font(.title2)
                    .foregroundStyle(Color.brandGold)
                    .offset(x: 20)

                Text("🏅")
                    .font(.largeTitle)
            }

            VStack(alignment: .leading, spacing: 5) {
                Text("Respectful Bite Earned!")
                    .font(.system(size: 16, weight: .bold)) // Upate from Georgia
                    .foregroundStyle(Color.white) // Update from paperWhite

                Text("You've explored the cultural context behind this dish.")
                    .font(.system(size: 12))
                    .foregroundStyle(.gray)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.brandNavyDark)
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(Color.brandGold.opacity(0.3), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        .goldGlow()
        .onAppear { isAnimating = true }
    }
}
