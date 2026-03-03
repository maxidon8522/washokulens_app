import SwiftUI

/// Start ボタン押下後の3択メニュー
struct StartMenuView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router

    var body: some View {
        ZStack {
            Color.brandNavy.ignoresSafeArea()
            // Removed KintsugiBackground


            VStack(spacing: 0) {
                darkStickyHeader(title: "Start", router: router)

                VStack(spacing: 28) {
                    // Header
                    VStack(spacing: 10) {
                        Text("🍴")
                            .font(.system(size: 52))
                            .shadow(color: Color.brandGold.opacity(0.3), radius: 20)
                        Text("How would you like to start?")
                            .font(.system(size: 24, weight: .bold)) // Update from serifDisplay
                            .foregroundStyle(Color.white) // Update from paperWhite
                            .multilineTextAlignment(.center)
                        Text("No permissions needed for Sample")
                            .font(.system(size: 13, weight: .medium)) // Update from Georgia-Italic
                            .foregroundStyle(.gray)
                    }
                    .padding(.top, 24)

                    // Option buttons
                    VStack(spacing: 12) {
                        StartOptionButton(
                            title: "Try a Sample",
                            subtitle: "Explore Sushi — no camera needed",
                            icon: "🍣",
                            isRecommended: true
                        ) {
                            loadSampleAndNavigate()
                        }

                        StartOptionButton(
                            title: "Take a Photo",
                            subtitle: "Use your camera to identify a dish",
                            icon: "📷",
                            isRecommended: false
                        ) {
                            router.navigate(to: .capture)
                        }

                        StartOptionButton(
                            title: "Choose from Library",
                            subtitle: "Pick an existing photo",
                            icon: "🖼️",
                            isRecommended: false
                        ) {
                            router.navigate(to: .capture)
                        }
                    }
                    .padding(.horizontal, 20)

                    Spacer()
                }
            }
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
    }

    // MARK: - Actions
    private func loadSampleAndNavigate() {
        let assetName = "IMG_1799"
        let predictions: [(label: String, confidence: Double)] = [("sushi", 0.92), ("sashimi", 0.05)]
        #if canImport(UIKit)
        state.selectedImage = UIImage(named: assetName)
        #endif
        state.topPredictions = predictions
        if let category = state.db?.categories.first(where: { $0.id == "sushi" }) {
            state.selectCategory(category.id)
        }
        router.navigate(to: .learn)
    }
}

// MARK: - StartOptionButton

struct StartOptionButton: View {
    let title: String
    let subtitle: String
    let icon: String
    let isRecommended: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 14) {
                Text(icon)
                    .font(.title2)
                    .frame(width: 44, height: 44)
                    .background(Color.brandNavyDark, in: RoundedRectangle(cornerRadius: 10)) // Update from lacquerDark

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 8) {
                        Text(title)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundStyle(Color.white) // Update from paperWhite
                        if isRecommended {
                            Text("Recommended")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Color.brandGold) // Update from kintsugiGold
                                .padding(.horizontal, 7)
                                .padding(.vertical, 3)
                                .overlay(Capsule().stroke(Color.brandGold.opacity(0.5), lineWidth: 1)) // Update from kintsugiGold
                                .clipShape(Capsule())
                        }
                    }
                    Text(subtitle)
                        .font(.system(size: 12))
                        .foregroundStyle(.gray)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.25))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                isRecommended
                    ? Color.brandSoftRed.opacity(0.15) // Update from lacquerRed
                    : Color.brandNavyDark // Update from lacquerDark
            )
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(
                        isRecommended
                            ? Color.brandSoftRed.opacity(0.5) // Update from lacquerRed
                            : Color.white.opacity(0.07),
                        lineWidth: 1
                    )
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(title)
        .accessibilityHint(subtitle)
    }
}

#Preview {
    NavigationStack {
        StartMenuView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}
