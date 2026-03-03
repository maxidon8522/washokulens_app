import SwiftUI

struct SourceCitationView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            // Gold separator matching rest of dark UI
            DiamondSeparator()

            VStack(alignment: .leading, spacing: 8) {
                HStack(spacing: 6) {
                    Image(systemName: "books.vertical.fill")
                        .font(.caption)
                        .foregroundStyle(Color.brandGold.opacity(0.6)) // Update from kintsugiGold
                    Text("SOURCES & REFERENCES")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Color.brandGold.opacity(0.6)) // Update from kintsugiGold
                        .tracking(2)
                }

                if let sources = state.db?.sources {
                    ForEach(sources) { source in
                        HStack(alignment: .top, spacing: 6) {
                            Text("•")
                                .foregroundStyle(Color.brandGold.opacity(0.4)) // Update from kintsugiGold
                            Text(source.citation)
                                .foregroundStyle(Color(white: 0.4))
                        }
                        .font(.system(size: 11))
                    }
                } else {
                    Text("Loading sources...")
                        .font(.system(size: 11))
                        .foregroundStyle(Color(white: 0.35))
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(.top, 8)
    }
}
