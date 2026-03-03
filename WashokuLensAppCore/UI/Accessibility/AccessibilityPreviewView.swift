import SwiftUI

/// アクセシビリティ設定のプレビュー/シミュレーション画面
struct AccessibilityPreviewView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router
    @Environment(\.dynamicTypeSize) var currentTypeSize
    @Environment(\.colorScheme) private var colorScheme

    var body: some View {
        ZStack {
            Color.brandNavy.ignoresSafeArea()
            // Removed KintsugiBackground


            VStack(spacing: 0) {
                darkStickyHeader(title: "Accessibility", router: router)

                ScrollView(showsIndicators: false) {
                    VStack(alignment: .leading, spacing: 20) {
                        // Simulation toggles
                        simulationSection

                        // Current settings info
                        currentSettingsSection

                        // VoiceOver guide
                        voiceOverSection

                        // Features list
                        featuresSection
                    }
                    .padding(.horizontal, 16)
                    .padding(.vertical, 12)
                    .padding(.bottom, 28)
                }
            }
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
    }

    // MARK: - Simulation Toggles
    private var simulationSection: some View {
        accessibilityCard(title: "Visual Simulation", icon: "eye.fill") {
            VStack(spacing: 0) {
                toggleRow(
                    icon: "circle.lefthalf.strikethrough",
                    label: "Reduce Transparency",
                    hint: "Replaces blur with solid colors",
                    binding: $state.simulateReduceTransparency
                )
                Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1)
                toggleRow(
                    icon: "textformat.size.larger",
                    label: "Large Type",
                    hint: "Previews accessibility text sizes",
                    binding: $state.simulateLargeType
                )
            }

            Text("Changes are temporary and do not affect system settings.")
                .font(.system(size: 11))
                .foregroundStyle(.gray)
                .padding(.top, 8)
        }
    }

    // MARK: - Current Settings
    private var currentSettingsSection: some View {
        accessibilityCard(title: "Current System Settings", icon: "gear") {
            VStack(spacing: 10) {
                settingRow(icon: "textformat.size", label: "Dynamic Type Size", value: currentTypeSize.name)
                Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1)
                settingRow(icon: "circle.lefthalf.filled", label: "Color Scheme", value: colorScheme == .dark ? "Dark" : "Light")
            }
        }
    }

    // MARK: - VoiceOver Guide
    private var voiceOverSection: some View {
        accessibilityCard(title: "VoiceOver", icon: "speaker.wave.3.fill") {
            VStack(alignment: .leading, spacing: 6) {
                Text("This app is fully labeled for VoiceOver.")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white) // Update from paperWhite
                Text("All interactive elements include labels and hints. Cultural content, confidence levels, and empathy progress are described in natural language.")
                    .font(.system(size: 13))
                    .foregroundStyle(.gray)
            }
        }
    }

    // MARK: - Features List
    private var featuresSection: some View {
        accessibilityCard(title: "Accessibility Features", icon: "accessibility") {
            VStack(spacing: 0) {
                featureRow(icon: "hand.raised.fill", title: "Minimum Tap Target",
                           detail: "All buttons are at least \(Int(Constants.minTapTarget))pt")
                Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1)
                featureRow(icon: "text.redaction", title: "Reduce Transparency",
                           detail: "Blur replaced with solid backgrounds")
                Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1)
                featureRow(icon: "figure.walk.motion", title: "Reduce Motion",
                           detail: "Animations simplified to cross-fades")
                Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1)
                featureRow(icon: "textformat.abc", title: "Dynamic Type",
                           detail: "All text scales with system settings")
                Rectangle().fill(Color.white.opacity(0.06)).frame(height: 1)
                featureRow(icon: "speaker.wave.3.fill", title: "VoiceOver",
                           detail: "Full labels, hints, and sort priorities")
            }
        }
    }

    // MARK: - Helpers

    private func toggleRow(icon: String, label: String, hint: String, binding: Binding<Bool>) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color.brandGold) // Update from kintsugiGold
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(label)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white) // Update from paperWhite
                Text(hint)
                    .font(.system(size: 11))
                    .foregroundStyle(.gray)
            }
            Spacer()
            Toggle("", isOn: binding)
                .tint(Color.brandGold) // Update from lacquerRed
                .labelsHidden()
        }
        .padding(.vertical, 12)
        .accessibilityLabel(label)
        .accessibilityHint(hint)
    }

    private func settingRow(icon: String, label: String, value: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundStyle(Color.brandGold) // Update from kintsugiGold
                .frame(width: 22)
            Text(label)
                .font(.system(size: 14))
                .foregroundStyle(Color.white) // Update from paperWhite
            Spacer()
            Text(value)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(.gray)
        }
        .padding(.vertical, 12)
    }

    private func featureRow(icon: String, title: String, detail: String) -> some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Color.brandGold) // Update from kintsugiGold
                .frame(width: 22)
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white) // Update from paperWhite
                Text(detail)
                    .font(.system(size: 12))
                    .foregroundStyle(.gray)
            }
            Spacer()
        }
        .padding(.vertical, 12)
    }

    private func accessibilityCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundStyle(Color.brandGold) // Update from kintsugiGold
                Text(title)
                    .font(.system(size: 16, weight: .bold)) // Update from Georgia
                    .foregroundStyle(Color.brandGold) // Update from kintsugiGold
                Spacer()
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 14)

            Rectangle().fill(Color.brandGold.opacity(0.2)).frame(height: 1) // Update from kintsugiGold

            VStack(alignment: .leading, spacing: 0) {
                content()
            }
            .padding(.horizontal, 16)
            .padding(.bottom, 14)
        }
        .background(Color.brandNavyDark) // Update from lacquerDark
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.brandLightGray) // Update from lacquerRed
                .frame(width: 4)
        }
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}

// MARK: - DynamicTypeSize Name Extension

extension DynamicTypeSize {
    var name: String {
        switch self {
        case .xSmall: return "XS"
        case .small: return "S"
        case .medium: return "M"
        case .large: return "L (Default)"
        case .xLarge: return "XL"
        case .xxLarge: return "XXL"
        case .xxxLarge: return "XXXL"
        case .accessibility1: return "A1"
        case .accessibility2: return "A2"
        case .accessibility3: return "A3"
        case .accessibility4: return "A4"
        case .accessibility5: return "A5"
        @unknown default: return "Unknown"
        }
    }
}

// MARK: - View Modifier

extension View {
    func applyAccessibilityPreview(_ state: AppState) -> some View {
        self
            .environment(\.dynamicTypeSize,
                state.simulateLargeType ? .accessibility3 : .large)
    }
}
