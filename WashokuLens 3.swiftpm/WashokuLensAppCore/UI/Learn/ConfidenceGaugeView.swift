import SwiftUI

/// 信頼度ゲージ（Designer aesthetic適用）
struct ConfidenceGaugeView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: state.confidenceLevel.icon)
                .foregroundStyle(gaugeColor)
                .font(.body)

            Text(state.confidenceLevel.label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(gaugeColor)

            // Gauge Bar
            if state.confidenceLevel != .unidentified {
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        RoundedRectangle(cornerRadius: 2)
                            .fill(Color.white.opacity(0.1))
                            .frame(height: 5)

                        RoundedRectangle(cornerRadius: 2)
                            .fill(gaugeGradient)
                            .frame(width: geo.size.width * CGFloat(state.confidence), height: 5)
                            .shadow(color: gaugeColor.opacity(0.4), radius: 4)
                            .animation(.easeOut(duration: 0.8), value: state.confidence)
                    }
                }
                .frame(height: 5)
                .frame(maxWidth: 90)
            }

            Spacer()

            Text(String(format: "%.0f%%", state.confidence * 100))
                .font(.system(size: 12, weight: .bold).monospacedDigit())
                .foregroundStyle(gaugeColor)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 9)
        .background(gaugeColor.opacity(0.1))
        .overlay(
            Capsule()
                .stroke(gaugeColor.opacity(0.3), lineWidth: 1)
        )
        .clipShape(Capsule())
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Confidence: \(Int(state.confidence * 100)) percent, \(state.confidenceLevel.label)")
    }

    // Consistent with designer palette
    private var gaugeColor: Color {
        switch state.confidenceLevel {
        case .confident: return Color.brandGold
        case .notSure:   return Color(red: 0.9, green: 0.6, blue: 0.2) // Will leave notSure yellow-ish
        case .unidentified: return Color.brandSoftRed // Was lacquerRed
        }
    }

    private var gaugeGradient: LinearGradient {
        switch state.confidenceLevel {
        case .confident: return LinearGradient(colors: [Color.brandGold.opacity(0.8), Color.brandGold], startPoint: .leading, endPoint: .trailing)
        default:
            return LinearGradient(colors: [gaugeColor, gaugeColor.opacity(0.7)],
                                  startPoint: .leading, endPoint: .trailing)
        }
    }
}
