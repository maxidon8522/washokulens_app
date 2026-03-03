import SwiftUI

/// QuickTour (60-sec Tour) — 自動再生デモ画面
struct QuickTourView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router
    @StateObject private var autoplay = AutoplayController()

    var body: some View {
        ZStack {
            Color.brandNavy.ignoresSafeArea()
            // Removed KintsugiBackground


            VStack(spacing: 0) {
                darkStickyHeader(title: "60-sec Tour", router: router)

                // Gold progress bar
                GeometryReader { geo in
                    ZStack(alignment: .leading) {
                        Color.white.opacity(0.08)
                        Rectangle()
                            .fill(Color.brandGold) // Update from WashokuGradients.goldLeaf
                            .frame(width: geo.size.width * autoplay.progress)
                            .goldGlow()
                            .animation(.linear(duration: 0.5), value: autoplay.progress)
                    }
                }
                .frame(height: 3)

                // Step counter
                HStack {
                    Text("Step \(autoplay.currentStep) of \(autoplay.steps.count)")
                        .font(.system(size: 11, weight: .medium))
                        .foregroundStyle(.gray)
                    Spacer()
                    Text("\(Int(autoplay.progress * 60))s / 60s")
                        .font(.system(size: 11).monospacedDigit())
                        .foregroundStyle(.gray)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)

                ScrollView(showsIndicators: false) {
                    VStack(spacing: 20) {
                        // Status banner
                        statusBanner.padding(.horizontal, 16)

                        if state.activeCategory != nil {
                            tourContent.padding(.horizontal, 16)
                        } else {
                            loadingView
                        }
                    }
                    .padding(.bottom, 24)
                }

                controlBar
            }
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
        .onAppear { autoplay.start(state: state) }
        .onDisappear { autoplay.stop() }
    }

    // MARK: - Status Banner
    private var statusBanner: some View {
        HStack(spacing: 12) {
            if autoplay.isPlaying {
                Image(systemName: "play.circle.fill")
                    .foregroundStyle(Color.brandGold)
                    .symbolEffect(.pulse)
            } else {
                Image(systemName: "checkmark.circle.fill")
                    .foregroundStyle(Color.brandSoftRed) // Update from lacquerRed
            }

            Text(autoplay.currentDescription)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.white) // Update from paperWhite
                .contentTransition(.numericText())

            Spacer()
        }
        .padding(14)
        .background(Color.brandNavyDark)
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.brandGold.opacity(0.2), lineWidth: 1)
        )
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .animation(.easeInOut, value: autoplay.currentDescription)
    }

    // MARK: - Tour Content
    private var tourContent: some View {
        VStack(spacing: 16) {
            if let category = state.activeCategory {
                VStack(spacing: 8) {
                    Text(category.emoji)
                        .font(.system(size: 48))
                    Text(category.displayName)
                        .font(.system(size: 26, weight: .bold)) // Update from serifDisplay
                        .foregroundStyle(Color.white) // Update from paperWhite
                    ConfidenceGaugeView()
                }

                StoryCardView(card: category.cards.story) { _ in }
                EmpathyMeterView()

                if state.respectfulBiteEarned {
                    RespectfulBiteView()
                        .transition(.scale.combined(with: .opacity))
                }
            }
        }
    }

    // MARK: - Loading
    private var loadingView: some View {
        VStack(spacing: 16) {
            ProgressView()
                .progressViewStyle(.circular)
                .tint(Color.brandGold) // Update from kintsugiGold
                .scaleEffect(1.5)
            Text("Loading tour...")
                .font(.system(size: 14))
                .foregroundStyle(.gray)
        }
        .padding(.top, 60)
    }

    // MARK: - Control Bar
    private var controlBar: some View {
        HStack(spacing: 12) {
            Button("Exit") {
                autoplay.stop()
                state.isAutoplayMode = false
                state.reset()
                router.popToRoot()
            }
            .font(.system(size: 14))
            .foregroundStyle(.gray)
            .padding(.horizontal, 16)
            .padding(.vertical, 10)
            .liquidGlass(cornerRadius: 8)
            .clipShape(RoundedRectangle(cornerRadius: 8))

            Spacer()

            if autoplay.isPlaying {
                Button {
                    autoplay.stop()
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "pause.fill")
                        Text("Pause")
                    }
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(Color.white) // Update from paperWhite
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .liquidGlass(cornerRadius: 8)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            } else if autoplay.progress < 1.0 {
                Button {
                    autoplay.start(state: state)
                } label: {
                    HStack(spacing: 6) {
                        Image(systemName: "play.fill")
                        Text("Resume")
                    }
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(Color.brandNavyDark) // Text color
                    .padding(.horizontal, 16)
                    .padding(.vertical, 10)
                    .background(Color.brandLightGray) // Button background
                    .clipShape(RoundedRectangle(cornerRadius: 8))
                }
                .buttonStyle(.plain)
            } else {
                Button("Done!") {
                    state.isAutoplayMode = false
                    state.reset()
                    router.popToRoot()
                }
                .font(.system(size: 14, weight: .bold))
                .foregroundStyle(Color.brandNavyDark) // Text color
                .padding(.horizontal, 16)
                .padding(.vertical, 10)
                .background(Color.brandLightGray) // Button background
                .clipShape(RoundedRectangle(cornerRadius: 8))
                .buttonStyle(.plain)
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 12)
        .background(Color.brandNavyDark) // Update from lacquerDark
        .overlay(alignment: .top) {
            Rectangle()
                .fill(Color.white.opacity(0.05))
                .frame(height: 1)
        }
    }
}
