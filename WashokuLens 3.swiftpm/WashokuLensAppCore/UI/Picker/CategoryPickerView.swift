import SwiftUI

struct CategoryPickerView: View {
    let source: PickerSource
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router
    @Environment(\.dismiss) var dismiss

    var body: some View {
        ZStack {
            Color.brandNavy.ignoresSafeArea()

            VStack(spacing: 0) {
                // Header
                darkStickyHeader(title: "Identify Dish", router: router)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Suggested section
                        if !state.topPredictions.isEmpty && state.confidence > 0 {
                            pickerSection(title: "SUGGESTED") {
                                VStack(spacing: 1) {
                                    ForEach(Array(state.topPredictions.enumerated()), id: \.element.label) { index, prediction in
                                        if let category = state.db?.categories.first(where: { $0.id == prediction.label }) {
                                            categoryRow(category: category, badge: "\(Int(prediction.confidence * 100))%", badgeColor: .brandGold) // Update from kintsugiGold
                                        }
                                    }
                                }
                            }
                        }

                        // All Dishes section
                        pickerSection(title: "ALL DISHES (\(state.db?.categories.count ?? 0))") {
                            if let categories = state.db?.categories {
                                VStack(spacing: 1) {
                                    ForEach(categories) { category in
                                        categoryRow(
                                            category: category,
                                            badge: state.chosenCategoryID == category.id ? "✓" : nil,
                                            badgeColor: .brandGold
                                        )
                                    }
                                }
                            } else {
                                Text("Loading...")
                                    .foregroundStyle(.gray)
                                    .padding()
                            }
                        }
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .padding(.bottom, 24)
                }
            }
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
    }

    // MARK: - Section Builder
    private func pickerSection<Content: View>(title: String, @ViewBuilder rows: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(.system(size: 10, weight: .bold))
                .foregroundStyle(Color.brandGold)
                .tracking(3)

            VStack(spacing: 0) {
                rows()
            }
            .background(Color.brandNavyDark) // Was lacquerDark
            .overlay(
                RoundedRectangle(cornerRadius: 8)
                    .stroke(Color.washiSurface.opacity(0.1), lineWidth: 1)
            )
            .clipShape(RoundedRectangle(cornerRadius: 8))
        }
    }

    // MARK: - Category Row
    private func categoryRow(category: WashokuCategory, badge: String?, badgeColor: Color) -> some View {
        Button {
            select(category)
        } label: {
            HStack(spacing: 14) {
                Text(category.emoji)
                    .font(.title2)
                    .frame(width: 40)

                VStack(alignment: .leading, spacing: 3) {
                    Text(category.displayName)
                        .font(.system(size: 16, weight: .bold)) // Updated from medium
                        .foregroundStyle(Color.white)
                    Text(category.pronunciation)
                        .font(.system(size: 12, weight: .medium)) // Update from Georgia-Italic
                        .foregroundStyle(Color.washiSurface.opacity(0.7))
                }

                Spacer()

                if let badge = badge {
                    Text(badge)
                        .font(.system(size: 12, weight: .bold))
                        .foregroundStyle(badgeColor)
                        .padding(.horizontal, 10)
                        .padding(.vertical, 4)
                        .overlay(
                            Capsule()
                                .stroke(badgeColor.opacity(0.5), lineWidth: 1)
                        )
                }

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(Color.white.opacity(0.2))
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .background(
            state.chosenCategoryID == category.id
                ? Color.brandGold.opacity(0.1) // Was lacquerRed
                : Color.clear
        )
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.washiSurface.opacity(0.05))
                .frame(height: 1)
        }
        .accessibilityLabel("\(category.displayName), \(category.pronunciation)")
        .accessibilityHint("Tap to view cultural information")
    }

    // MARK: - Select
    private func select(_ category: WashokuCategory) {
        state.selectCategory(category.id)
        switch source {
        case .home:
            router.navigate(to: .learn)
        case .learn:
            router.pop()
        }
    }
}
