import SwiftUI

struct StoryCardView: View {
    let card: StoryCard
    let onSymbolismTap: (String) -> Void

    var body: some View {
        VStack(spacing: 0) {
            // Card header
            HStack(spacing: 12) {
                Image(systemName: "book.fill")
                    .font(.body)
                    .foregroundStyle(Color.brandGold)
                Text("Origins & Meaning")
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

            // Story body
            VStack(alignment: .leading, spacing: 16) {
                Text(card.body)
                    .font(.system(size: 15, weight: .medium)) // Update from Georgia
                    .foregroundStyle(Color(white: 0.9)) // Update from 0.82
                    .lineSpacing(5)
                    .frame(maxWidth: .infinity, alignment: .leading)

                // Symbolism chips
                if !card.symbolisms.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        HStack(spacing: 6) {
                            Image(systemName: "sparkle")
                                .font(.caption)
                                .foregroundStyle(Color.brandGold)
                            Text("CULTURAL MEANING")
                                .font(.system(size: 10, weight: .bold))
                                .foregroundStyle(Color.brandGold)
                                .tracking(2)
                        }

                        FlowLayout(spacing: 8) {
                            ForEach(card.symbolisms, id: \.keyword) { item in
                                Button {
                                    HapticsManager.shared.meaningPopup()
                                    onSymbolismTap(item.keyword)
                                } label: {
                                    HStack(spacing: 6) {
                                        Text(item.emoji)
                                        Text(item.keyword)
                                            .font(.system(size: 13, weight: .medium))
                                            .foregroundStyle(Color.white) // Update from paperWhite
                                            .underline(color: Color.brandSoftRed.opacity(0.7)) // Update from lacquerRed
                                    }
                                    .padding(.horizontal, 12)
                                    .padding(.vertical, 7)
                                    .background(Color.white.opacity(0.07))
                                    .overlay(
                                        Capsule()
                                            .stroke(Color.brandGold.opacity(0.3), lineWidth: 1) // Update from kintsugiGold
                                    )
                                    .clipShape(Capsule())
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("\(item.keyword), tap to learn meaning")
                                .accessibilityHint("Shows cultural symbolism")
                            }
                        }
                    }
                }
            }
            .padding(20)
        }
        // Card container style (same as HowCard)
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
        // Subtle dot pattern overlay removed for clean layout
    }
}

// FlowLayout (keeps unchanged from original)
struct FlowLayout: Layout {
    var spacing: CGFloat

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        let width = proposal.width ?? 0
        let height = rows.last?.maxY ?? 0
        return CGSize(width: width, height: height)
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let rows = computeRows(proposal: proposal, subviews: subviews)
        for row in rows {
            for element in row.elements {
                element.subview.place(at: CGPoint(x: bounds.minX + element.x, y: bounds.minY + row.y), proposal: proposal)
            }
        }
    }

    struct Row { var elements: [Element]; var y: CGFloat; var maxY: CGFloat }
    struct Element { var subview: LayoutSubview; var x: CGFloat }

    func computeRows(proposal: ProposedViewSize, subviews: Subviews) -> [Row] {
        var rows: [Row] = []
        var currentX: CGFloat = 0
        var currentY: CGFloat = 0
        var currentRowHeight: CGFloat = 0
        var currentElements: [Element] = []
        let maxWidth = proposal.width ?? .infinity

        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if currentX + size.width > maxWidth && !currentElements.isEmpty {
                rows.append(Row(elements: currentElements, y: currentY, maxY: currentY + currentRowHeight))
                currentY += currentRowHeight + spacing
                currentX = 0
                currentRowHeight = 0
                currentElements = []
            }
            currentElements.append(Element(subview: subview, x: currentX))
            currentX += size.width + spacing
            currentRowHeight = max(currentRowHeight, size.height)
        }
        if !currentElements.isEmpty {
            rows.append(Row(elements: currentElements, y: currentY, maxY: currentY + currentRowHeight))
        }
        return rows
    }
}
