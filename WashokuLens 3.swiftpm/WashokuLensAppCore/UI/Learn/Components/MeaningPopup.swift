import SwiftUI

struct MeaningPopup: View {
    let symbolism: Symbolism
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ZStack {
            // Brand background
            Color.brandNavy.ignoresSafeArea()

            // Subtle noise texture overlay
            Canvas { ctx, size in
                // Diagonal fine lines for washi texture
                let spacing: CGFloat = 6
                var x: CGFloat = -size.height
                while x < size.width + size.height {
                    var path = Path()
                    path.move(to: CGPoint(x: x, y: 0))
                    path.addLine(to: CGPoint(x: x + size.height, y: size.height))
                    ctx.stroke(path, with: .color(Color.black.opacity(0.025)), lineWidth: 1)
                    x += spacing
                }
            }
            .ignoresSafeArea()

            VStack(spacing: 0) {
                // Top gold line
                Rectangle()
                    .fill(Color.brandGold) // Update from WashokuGradients.goldLine
                    .frame(height: 2)
                    .opacity(0.85)

                // Content
                VStack(spacing: 20) {
                    // Header row: emoji + keyword + japanese
                    HStack(alignment: .top, spacing: 16) {
                        // Emoji in bordered box
                        Text(symbolism.emoji)
                            .font(.system(size: 44))
                            .frame(width: 80, height: 80)
                            .background(Color.white)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.kintsugiGold.opacity(0.4), lineWidth: 1)
                            )
                            .clipShape(RoundedRectangle(cornerRadius: 8))
                            .shadow(color: .black.opacity(0.06), radius: 4)

                        VStack(alignment: .leading, spacing: 4) {
                            // Symbolism label
                            Text("SYMBOLISM")
                                .font(.system(size: 10, weight: .bold))
                                .tracking(3)
                                .foregroundStyle(Color.brandGold) // Update from kintsugiGold

                            // Keyword (large sans space)
                            Text(symbolism.keyword)
                                .font(.system(size: 32, weight: .bold)) // Update from serifDisplay
                                .foregroundStyle(Color.white) // Update from lacquerBlack
                                .lineLimit(2)
                                .minimumScaleFactor(0.7)
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)

                    // Gold divider
                    Rectangle()
                        .fill(Color.brandGold.opacity(0.25)) // Update from kintsugiGold
                        .frame(height: 1)

                    // Meaning text
                    Text(symbolism.meaning)
                        .font(.system(size: 16, weight: .medium)) // Update from serifBody
                        .foregroundStyle(Color(white: 0.85)) // Update from 0.15 since background is now dark
                        .lineSpacing(6)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    // Close button
                    HStack {
                        Spacer()

                        Button {
                            HapticsManager.shared.meaningPopup()
                            dismiss()
                        } label: {
                            ZStack {
                                Circle()
                                    .stroke(Color.brandSoftRed, lineWidth: 2) // Update from lacquerRed
                                    .frame(width: 48, height: 48)
                                    .background(Color.white.opacity(0.2), in: Circle())

                                Image(systemName: "xmark")
                                    .font(.system(size: 18, weight: .medium))
                                    .foregroundStyle(Color.brandSoftRed) // Update from lacquerRed
                            }
                            // "閉" kanji badge
                            .overlay(alignment: .bottomTrailing) {
                                Text("閉")
                                    .font(.system(size: 10, weight: .bold))
                                    .foregroundStyle(.white)
                                    .frame(width: 18, height: 18)
                                    .background(Color.brandSoftRed, in: Circle()) // Update from lacquerRed
                                    .offset(x: 4, y: 4)
                            }
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel("Close")
                    }
                }
                .padding(24)
                .padding(.top, 8)

                // Bottom gold line
                Rectangle()
                    .fill(Color.brandGold) // Update from WashokuGradients.goldLine
                    .frame(height: 2)
                    .opacity(0.85)
            }
            // Gold corner ornament (top-right)
            .overlay(alignment: .topTrailing) {
                Image(systemName: "sparkle")
                    .font(.system(size: 28))
                    .foregroundStyle(Color.brandGold.opacity(0.35)) // Update from kintsugiGold
                    .rotationEffect(.degrees(15))
                    .padding(.top, 12)
                    .padding(.trailing, 16)
            }
        }
        .presentationDetents([.medium])
        .presentationDragIndicator(.visible)
    }
}

#Preview {
    MeaningPopup(symbolism: Symbolism(
        keyword: "Longevity",
        emoji: "🦐",
        meaning: "Ebi (shrimp) sushi is especially associated with long life because the curved shape of a shrimp resembles an elderly person's bent back.",
        sourceID: "src_01"
    ))
}
