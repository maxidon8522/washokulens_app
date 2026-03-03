import SwiftUI

struct TipCardView: View {
    let card: TipCard

    var body: some View {
        VStack(spacing: 0) {
            // Card header
            HStack(spacing: 12) {
                Image(systemName: "lightbulb.fill")
                    .font(.body)
                    .foregroundStyle(Color.brandGold)
                Text("Tips for Your Visit")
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

            VStack(alignment: .leading, spacing: 16) {
                // Ordering Tip
                TipSection(
                    icon: "square.and.arrow.up.circle",
                    label: "ORDERING TIP",
                    tipBody: card.orderingTip
                )

                // Flavor Twist
                if !card.flavorTwist.isEmpty {
                    TipSection(
                        icon: "flame.fill",
                        label: "FLAVOR TWIST",
                        tipBody: card.flavorTwist
                    )
                }

                // Phrases
                if !card.phrases.isEmpty {
                    VStack(alignment: .leading, spacing: 8) {
                        HStack(spacing: 6) {
                            Image(systemName: "text.bubble.fill")
                                .font(.caption)
                                .foregroundStyle(Color.brandGold.opacity(0.8))
                            Text("USEFUL PHRASES")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Color.brandGold.opacity(0.8))
                                .tracking(2)
                        }

                        ForEach(card.phrases, id: \.phrase) { phrase in
                            VStack(alignment: .leading, spacing: 3) {
                                Text(phrase.phrase)
                                    .font(.system(size: 14, weight: .bold))
                                    .foregroundStyle(Color.white) // Update from paperWhite
                                Text(phrase.meaning)
                                    .font(.system(size: 12, weight: .medium)) // Update from Georgia-Italic
                                    .foregroundStyle(.gray)
                            }
                            .padding(12)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color.white.opacity(0.05))
                            .clipShape(RoundedRectangle(cornerRadius: 6))
                        }
                    }
                }

                // Respectful Fallback
                if !card.respectfulFallback.isEmpty {
                    HStack(alignment: .top, spacing: 10) {
                        Image(systemName: "hand.raised.fill")
                            .font(.caption)
                            .foregroundStyle(Color.brandGold.opacity(0.7))
                        VStack(alignment: .leading, spacing: 2) {
                            Text("RESPECTFUL PHRASE")
                                .font(.system(size: 9, weight: .bold))
                                .foregroundStyle(Color.brandGold.opacity(0.7))
                                .tracking(2)
                            Text("\"\(card.respectfulFallback)\"")
                                .font(.system(size: 13, weight: .medium)) // Update from Georgia-Italic
                                .foregroundStyle(Color(white: 0.7))
                        }
                    }
                    .padding(12)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color.brandGold.opacity(0.08))
                    .clipShape(RoundedRectangle(cornerRadius: 6))
                    .overlay(
                        RoundedRectangle(cornerRadius: 6)
                            .stroke(Color.brandGold.opacity(0.2), lineWidth: 1)
                    )
                }
            }
            .padding(20)
        }
        .background(Color.brandNavyDark)
        .overlay(
            RoundedRectangle(cornerRadius: 4, style: .continuous)
                .stroke(Color.white.opacity(0.06), lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.brandGold) // Update from lacquerRed
                .frame(width: 4)
        }
        .clipShape(RoundedRectangle(cornerRadius: 4, style: .continuous))
    }
}

// MARK: - Tip Section Component

struct TipSection: View {
    let icon: String
    let label: String
    let tipBody: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                    .foregroundStyle(Color.brandGold.opacity(0.8))
                Text(label)
                    .font(.system(size: 10, weight: .bold))
                    .foregroundStyle(Color.brandGold.opacity(0.8))
                    .tracking(2)
            }
            Text(tipBody)
                .font(.system(size: 14))
                .foregroundStyle(Color(white: 0.82))
                .lineSpacing(4)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
