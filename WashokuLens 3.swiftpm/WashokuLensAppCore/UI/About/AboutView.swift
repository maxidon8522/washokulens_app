import SwiftUI

/// アプリについての情報 — Philosophy / Privacy / Sources
struct AboutView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router

    var body: some View {
        ZStack {
            Color.brandNavy.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 0) {
                    // Sticky header
                    darkStickyHeader(title: "About", router: router)

                    VStack(alignment: .leading, spacing: 24) {
                        heroSection
                        DiamondSeparator()
                        philosophySection
                        culturalNoteSection
                        sourcesSection
                        privacySection
                        creditsSection
                    }
                    .padding(.horizontal, 20)
                    .padding(.top, 8)
                    .padding(.bottom, 32)
                }
            }
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
    }

    // MARK: - Hero
    private var heroSection: some View {
        VStack(spacing: 14) {
            Text("🍣")
                .font(.system(size: 60))
                .shadow(color: Color.brandGold.opacity(0.3), radius: 20)

            Text("Washoku Lens")
                .font(.system(size: 30, weight: .bold)) // Updated from serifDisplay
                .foregroundStyle(Color.white)
                .tracking(1)

            Text(Constants.tagline)
                .font(.system(size: 15, weight: .medium)) // Update from Georgia-Italic
                .foregroundStyle(.gray)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 20)
    }

    // MARK: - Philosophy
    private var philosophySection: some View {
        aboutCard(title: "Our Philosophy", icon: "heart.fill") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Washoku Lens helps you understand the cultural context behind Japanese cuisine — not just what to eat, but why it matters.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color(white: 0.8))

                Text("We believe that respectful dining starts with curiosity. Every dish has a story, every technique has a reason, and every meal is an opportunity to connect with centuries of tradition.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color(white: 0.8))

                Text("\"" + Constants.valueLine + "\"")
                    .font(.system(size: 14, weight: .bold, design: .serif))
                    .italic()
                    .foregroundStyle(Color.brandGold)
                    .padding(.top, 2)
            }
        }
    }

    // MARK: - Cultural Note
    private var culturalNoteSection: some View {
        aboutCard(title: "Cultural Note", icon: "globe.asia.australia.fill") {
            VStack(alignment: .leading, spacing: 10) {
                Text("Japanese food culture is rich and varied. Our information reflects common practices, but regional and personal variations exist.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color(white: 0.8))

                Text("This app is a starting point for cultural understanding, not definitive rules. When in Japan, observe locals — curiosity is welcomed.")
                    .font(.system(size: 14))
                    .foregroundStyle(Color(white: 0.8))

                HStack(spacing: 8) {
                    Image(systemName: "checkmark.shield.fill")
                        .foregroundStyle(Color.brandGold)
                        .font(.caption)
                    Text("All content reviewed for cultural accuracy.")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
                .padding(.top, 2)
            }
        }
    }

    // MARK: - Sources
    private var sourcesSection: some View {
        aboutCard(title: "Sources & References", icon: "books.vertical.fill") {
            VStack(alignment: .leading, spacing: 8) {
                if let sources = state.db?.sources {
                    ForEach(sources) { source in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: sourceIcon(for: source.type))
                                .font(.caption)
                                .foregroundStyle(Color.brandGold.opacity(0.7))
                                .frame(width: 14)
                            Text(source.citation)
                                .font(.system(size: 12))
                                .foregroundStyle(.gray)
                        }
                    }
                } else {
                    Text("Loading sources...")
                        .font(.caption)
                        .foregroundStyle(.gray)
                }
            }
        }
    }

    // MARK: - Privacy
    private var privacySection: some View {
        aboutCard(title: "Privacy", icon: "lock.shield.fill") {
            VStack(alignment: .leading, spacing: 10) {
                privacyItem(icon: "iphone", text: "All image analysis happens on your device. Photos never leave your phone.")
                privacyItem(icon: "wifi.slash", text: "No internet required. Works completely offline.")
                privacyItem(icon: "chart.bar.xaxis", text: "We collect zero analytics, usage data, or personal information.")
                privacyItem(icon: "camera.fill", text: "Camera access is only used for dish identification. Photos are never stored.")
            }
        }
    }

    // MARK: - Credits
    private var creditsSection: some View {
        VStack(spacing: 8) {
            DiamondSeparator()
                .padding(.vertical, 4)

            Text("Made with ❤️ for cultural understanding")
                .font(.system(size: 12))
                .foregroundStyle(.gray)

            Text("Swift Student Challenge 2026")
                .font(.system(size: 11))
                .foregroundStyle(Color.brandGold.opacity(0.6))
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
    }

    // MARK: - Card Builder
    private func aboutCard<Content: View>(title: String, icon: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(spacing: 10) {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundStyle(Color.brandGold)
                Text(title)
                    .font(.system(size: 17, weight: .bold)) // Updated from Georgia
                    .foregroundStyle(Color.brandGold)
                Spacer()
            }

            Rectangle()
                .fill(Color.brandGold.opacity(0.2))
                .frame(height: 1)

            content()
        }
        .padding(18)
        .background(Color.brandNavyDark) // Was lacquerDark
        .overlay(
            RoundedRectangle(cornerRadius: 8)
                .stroke(Color.brandGold.opacity(0.2), lineWidth: 1) // Update from washiSurface
        )
        .overlay(alignment: .leading) {
            Rectangle()
                .fill(Color.brandLightGray) // Was lacquerRed
                .frame(width: 4)
        }
        .clipShape(RoundedRectangle(cornerRadius: 8))
    }

    // MARK: - Privacy Item
    private func privacyItem(icon: String, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.body)
                .foregroundStyle(Color.brandGold)
                .frame(width: 22)
            Text(text)
                .font(.system(size: 13))
                .foregroundStyle(Color(white: 0.75))
        }
    }

    private func sourceIcon(for type: String) -> String {
        switch type {
        case "book": return "book.closed.fill"
        case "web": return "globe"
        case "article": return "doc.text.fill"
        default: return "doc.fill"
        }
    }
}
