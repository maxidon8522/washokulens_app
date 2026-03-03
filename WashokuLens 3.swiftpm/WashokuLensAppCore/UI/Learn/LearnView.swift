import SwiftUI

/// アプリのコア画面 — 料理の文化的背景を学ぶ
struct LearnView: View {
    let namespace: Namespace.ID
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router
    @State private var selectedTab: CardTab = .story
    @State private var selectedSymbolism: Symbolism?

    enum CardTab: String, CaseIterable {
        case how = "How"
        case story = "Story"
        case tip = "Tip"

        var icon: String {
            switch self {
            case .how:   return "hand.raised.fill"
            case .story: return "book.fill"
            case .tip:   return "lightbulb.fill"
            }
        }
    }

    var body: some View {
        ZStack(alignment: .top) {
            Color.brandNavy.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 20) {
                    // sticky header spacer
                    Spacer().frame(height: 56)

                    if state.confidenceLevel == .unidentified {
                        UnidentifiedHeaderView()
                            .padding(.horizontal, 16)
                            .padding(.top, 12)
                        Spacer()
                        tryAnotherButton
                            .padding(.horizontal, 16)
                    } else {
                        // 1. Result Image + Identified
                        resultHeader

                        // 4. Not this dish? (Now positioned closer to the top for easy access if the guess is wrong)
                        notThisDishPrompt
                            .padding(.horizontal, 16)

                        // 5. Card Tabs
                        cardTabBar
                            .padding(.horizontal, 12)

                        // 6. Card Content
                        cardContent
                            .padding(.horizontal, 16)

                        // 7. Empathy Meter
                        empathyMeter
                            .padding(.horizontal, 16)

                        // 8. Respectful Bite
                        if state.respectfulBiteEarned {
                            RespectfulBiteView()
                                .padding(.horizontal, 16)
                                .transition(.scale.combined(with: .opacity))
                                .accessibilityLabel("Respectful Bite earned")
                                .accessibilityHint("You've explored the full cultural depth")
                        }

                        // Divider
                        Rectangle()
                            .fill(Color.brandGold.opacity(0.15)) // Update from washiSurface
                            .frame(height: 1)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)

                        // 2. Explainability
                        ExplainabilityView()
                            .padding(.horizontal, 16)

                        // 3. Confidence Gauge
                        ConfidenceGaugeView()
                            .padding(.horizontal, 16)

                        // 9. Try Another
                        tryAnotherButton
                            .padding(.horizontal, 16)

                        // 10. Sources
                        SourceCitationView()
                            .padding(.horizontal, 16)
                            .padding(.bottom, 24)
                    }
                }
            }

            // Sticky Header Overlay
            stickyHeader
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
        .sheet(item: $selectedSymbolism) { symbolism in
            MeaningPopup(symbolism: symbolism)
        }
    }

    private var stickyHeader: some View {
        HStack {
            Button {
                router.popToRoot()
            } label: {
                Image(systemName: "chevron.left")
                    .font(.title3)
                    .foregroundStyle(Color.brandGold)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Back")

            Spacer()

            Text("WASHOKU LENS")
                .font(.system(size: 15, weight: .bold))
                .foregroundStyle(Color.brandGold)
                .tracking(3)

            Spacer()

            Button {
                router.navigate(to: .startMenu)
            } label: {
                Image(systemName: "camera.fill")
                    .font(.title3)
                    .foregroundStyle(Color.brandGold)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Scan another dish")
        }
        .padding(.horizontal, 12)
        .frame(height: 56)
        .background(Color.brandNavyDark.opacity(0.95))
        .overlay(alignment: .bottom) {
            Rectangle()
                .fill(Color.brandGold.opacity(0.15)) // Update from washiSurface
                .frame(height: 1)
        }
    }

    // MARK: - 1. Result Header
    private var resultHeader: some View {
        VStack(spacing: 0) {
            // Hero Image Area
            ZStack {
                Color.brandNavyDark
                if let image = state.selectedImage {
                    #if canImport(UIKit)
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFill()
                    #elseif canImport(AppKit)
                    Image(nsImage: image)
                        .resizable()
                        .scaledToFill()
                    #endif
                } else if let category = state.activeCategory {
                    Text(category.emoji)
                        .font(.system(size: 64))
                }
            }
            .aspectRatio(16/9, contentMode: .fill)
            .clipped()
            .matchedGeometryEffect(id: Constants.heroAnimationID, in: namespace)
            .overlay(SaliencyOverlay())
            .overlay { WashokuGradients.heroOverlay }
            
            // Confidence badge overlay removed from image to reduce clutter and moved to bottom
            
            // Gold L-bracket ornament (top-right of image)
            .overlay(alignment: .topTrailing) {
                ZStack(alignment: .topTrailing) {
                    Rectangle().fill(Color.clear)
                    Path { path in
                        path.move(to: CGPoint(x: 28, y: 0))
                        path.addLine(to: CGPoint(x: 36, y: 0))
                        path.addLine(to: CGPoint(x: 36, y: 8))
                    }
                    .stroke(Color.brandGold, lineWidth: 2)
                    .frame(width: 36, height: 36)
                }
                .frame(width: 36, height: 36)
                .padding(.trailing, 16)
                .padding(.top, 16)
            }
            .padding(.horizontal, 16)

            // Identified label + dish name (Below Image)
            // Note: The "Why this guess?" button here was duplicated with ExplainabilityView, creating layout clutter, so it has been removed from this row.
            HStack(alignment: .bottom) {
                VStack(alignment: .leading, spacing: 4) {

                    if let category = state.activeCategory {
                        Text(category.displayName)
                            .font(.system(size: 38, weight: .bold)) // Update font to match modern theme instead of serifDisplay
                            .foregroundStyle(.white)
                            .lineLimit(1)
                            .minimumScaleFactor(0.7)
                    }
                }

                Spacer()
            }
            .padding(.horizontal, 20)
            .padding(.top, 16)
            .padding(.bottom, 8)
            .overlay(alignment: .bottom) {
                // Gold underline separator—partial, left-aligned
                HStack {
                    Rectangle()
                        .fill(WashokuGradients.goldLine)
                        .frame(width: 120, height: 1.5)
                        .opacity(0.6)
                    Spacer()
                }
                .padding(.horizontal, 20)
            }
        }
    }

    // MARK: - 4. Not this dish?
    @ViewBuilder
    private var notThisDishPrompt: some View {
        if state.confidenceLevel == .notSure {
            Button {
                router.navigate(to: .categoryPicker(source: .learn))
            } label: {
                Label("Not this dish? Choose manually", systemImage: "arrow.triangle.2.circlepath")
                    .font(.subheadline)
                    .foregroundStyle(Color.brandGold)
            }
            .buttonStyle(.bordered)
            .tint(Color.brandGold)
            .accessibilityLabel("Not sure about this dish")
            .accessibilityHint("Open dish picker to select manually")
        }
    }

    // MARK: - 5. Card Tabs
    private var cardTabBar: some View {
        HStack(spacing: 8) {
            ForEach(CardTab.allCases, id: \.self) { tab in
                Button {
                    withAnimation(.easeInOut(duration: 0.22)) {
                        selectedTab = tab
                    }
                    HapticsManager.shared.cardSwitched()
                } label: {
                    ZStack {
                        // Selected background
                        if selectedTab == tab {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.brandLightGray)
                        } else {
                            RoundedRectangle(cornerRadius: 8, style: .continuous)
                                .fill(Color.white.opacity(0.05))
                        }

                        VStack(spacing: 2) {
                            Text(tab.rawValue)
                                .font(.system(size: 15, weight: .bold)) // Update from Georgia
                                .tracking(1)
                                .foregroundStyle(
                                    selectedTab == tab
                                        ? Color.brandNavyDark
                                        : Color.white.opacity(0.6)
                                )
                                .overlay(alignment: .bottom) {
                                    if selectedTab == tab {
                                        Rectangle()
                                            .fill(Color.brandNavyDark)
                                            .frame(height: 2)
                                            .offset(y: 4)
                                    }
                                }
                        }
                        .padding(.vertical, 12)
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("\(tab.rawValue) card")
                .accessibilityHint("Shows \(tab.rawValue.lowercased()) information")
            }
        }
        .frame(height: 46)
    }

    // MARK: - 6. Card Content
    private var cardContent: some View {
        Group {
            if let category = state.activeCategory {
                switch selectedTab {
                case .how:
                    HowCardView(card: category.cards.how)
                        .onAppear { state.recordEmpathy(.viewedHow) }
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                case .story:
                    StoryCardView(card: category.cards.story) { keyword in
                        if let sym = category.cards.story.symbolisms.first(where: { $0.keyword == keyword }) {
                            selectedSymbolism = sym
                        }
                    }
                    .onAppear { state.recordEmpathy(.viewedStory) }
                    .transition(.opacity.combined(with: .move(edge: .bottom)))
                case .tip:
                    TipCardView(card: category.cards.tip)
                        .onAppear { state.recordEmpathy(.viewedTip) }
                        .transition(.opacity.combined(with: .move(edge: .bottom)))
                }
            } else {
                ContentUnavailableView("Select a dish to learn more", systemImage: "fork.knife")
                    .foregroundStyle(Color.white) // Update from paperWhite
            }
        }
        .animation(.easeInOut(duration: 0.22), value: selectedTab)
    }

    // MARK: - 7. Empathy Meter (Designer version)
    private var empathyMeter: some View {
        VStack(spacing: 10) {
            HStack {
                Text("Cultural Level")
                    .font(.system(size: 14, weight: .bold)) // Changed from Georgia
                    .foregroundStyle(Color.brandGold)
                Spacer()
                Text(state.empathyMessage)
                    .font(.system(size: 11, weight: .bold))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 3)
                    .background(Color.brandNavyDark) // From lacquerRed to brandNavyDark
                    .clipShape(RoundedRectangle(cornerRadius: 4))
            }

            // Progress bar
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.brandLightGray.opacity(0.2)) // from white.opacity
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.brandLightGray.opacity(0.1), lineWidth: 1)
                        )

                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.brandGold) // Uses simple gold color
                        .frame(width: geo.size.width * CGFloat(state.empathyPercentage / 100))
                        .animation(.spring(response: 0.5, dampingFraction: 0.7), value: state.empathyPercentage)
                }
            }
            .frame(height: 8)

            // Subtitle
            if state.empathyPercentage < 100 {
                let remaining = Constants.empathyMaxScore - state.empathyScore
                Text("Explore \(remaining) more to unlock")
                    .font(.system(size: 11))
                    .foregroundStyle(.gray)
                + Text(" \"Connoisseur\"")
                    .font(.system(size: 11))
                    .foregroundStyle(Color.brandGold)
            }
        }
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Cultural understanding: \(Int(state.empathyPercentage)) percent, \(state.empathyMessage)")
    }

    // MARK: - 9. Try Another
    private var tryAnotherButton: some View {
        Button {
            state.reset()
            router.popToRoot()
        } label: {
            HStack(spacing: 10) {
                Image(systemName: "camera.fill")
                    .font(.body)
                Text("TRY ANOTHER DISH")
                    .font(.system(size: 16, weight: .bold)) // Larger and distinct
                    .tracking(2)
            }
            .foregroundStyle(Color.brandNavyDark) // Text color
            .frame(maxWidth: .infinity)
            .frame(height: 58) // 58px height like Home View SCAN MEAL
            .background(Color.brandLightGray) // Button background
            .clipShape(Capsule())
        }
        .buttonStyle(.plain)
        .accessibilityLabel("Try another dish")
        .accessibilityHint("Go back to capture a new photo")
    }
}
