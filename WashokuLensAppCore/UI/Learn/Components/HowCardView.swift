import SwiftUI

struct HowCardView: View {
    let card: HowCard

    var body: some View {
        VStack(spacing: 0) {
            // Card header
            HStack(spacing: 12) {
                Image(systemName: "book.fill")
                    .font(.body)
                    .foregroundStyle(Color.brandGold)
                Text("How to Eat")
                    .font(.system(size: 18, weight: .bold)) // Update from Georgia
                    .foregroundStyle(Color.brandGold)
                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 20)
            .padding(.bottom, 14)

            // Gold divider
            Rectangle()
                .fill(Color.brandGold.opacity(0.2))
                .frame(height: 1)

            // Steps
            VStack(spacing: 0) {
                ForEach(Array(card.steps.enumerated()), id: \.offset) { index, step in
                    HStack(alignment: .top, spacing: 16) {
                        // Step number in brand gold
                        Text("\(index + 1)")
                            .font(.system(size: 13, weight: .bold))
                            .foregroundStyle(Color.brandNavy) // Update from lacquerBlack
                            .frame(width: 28, height: 28)
                            .background(Color.brandGold)
                            .clipShape(Circle())

                        VStack(alignment: .leading, spacing: 6) {
                            Text(step.instruction)
                                .font(.system(size: 15, weight: .medium))
                                .foregroundStyle(Color.white) // Update from paperWhite
                                .fixedSize(horizontal: false, vertical: true)

                            if !step.why.isEmpty {
                                Text(step.why)
                                    .font(.system(size: 13, weight: .regular)) // Update from Georgia-Italic
                                    .foregroundStyle(Color.gray)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                        }
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal, 20)
                    .padding(.vertical, 14)

                    if index < card.steps.count - 1 {
                        Rectangle()
                            .fill(Color.white.opacity(0.06))
                            .frame(height: 1)
                            .padding(.horizontal, 20)
                    }
                }

                // Do Not section
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundStyle(Color.brandSoftRed) // Update from lacquerRed
                        .font(.body)
                    Text(card.doNot)
                        .font(.system(size: 13))
                        .foregroundStyle(Color.gray)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
                .background(Color.brandSoftRed.opacity(0.08)) // Update from lacquerRed
                .cornerRadius(8)
                .padding(.horizontal, 16)
                .padding(.top, 8)
                .padding(.bottom, 16)
            }

            // Cultural disclaimer (bottom)
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: "info.circle")
                    .font(.caption)
                    .foregroundStyle(Color.brandGold.opacity(0.7))
                Text(card.culturalDisclaimer)
                    .font(.system(size: 12))
                    .foregroundStyle(Color.gray)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .padding(.bottom, 20)
        }
        // Card container
        .background(Color.brandNavyDark)
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            // Left gold accent bar
            Rectangle()
                .fill(Color.brandGold) // Update from lacquerRed
                .frame(width: 4)
        }
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
        // Subtle dot pattern overlay removed for clean layout
    }
}
