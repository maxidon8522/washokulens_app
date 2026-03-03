import SwiftUI

/// ML 完全失敗時の専用ヘッダー（Designer aesthetic適用）
struct UnidentifiedHeaderView: View {
    @EnvironmentObject var router: Router

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                Circle()
                    .fill(Color.brandSoftRed.opacity(0.12)) // Update from lacquerRed
                    .frame(width: 80, height: 80)
                Image(systemName: "questionmark.circle.fill")
                    .font(.system(size: 40))
                    .foregroundStyle(Color.brandSoftRed) // Update from lacquerRed
            }

            VStack(spacing: 6) {
                Text("Couldn't identify this dish")
                    .font(.system(size: 20, weight: .bold)) // Update from serifDisplay
                    .foregroundStyle(Color.white) // Update from paperWhite
                    .multilineTextAlignment(.center)
                Text("Try taking another photo or choose manually.")
                    .font(.system(size: 13))
                    .foregroundStyle(.gray)
                    .multilineTextAlignment(.center)
            }

            Button {
                router.navigate(to: .categoryPicker(source: .learn))
            } label: {
                Text("Search Manually")
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 48)
                    .background(Color.brandSoftRed) // Update from lacquerRed
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Search manually")
            .accessibilityHint("Browse the full dish catalog to select manually")
        }
        .padding(24)
        .background(Color.brandNavyDark) // Update from lacquerDark
        .overlay(
            RoundedRectangle(cornerRadius: 4)
                .stroke(Color.brandSoftRed.opacity(0.3), lineWidth: 1) // Update from lacquerRed
        )
        .clipShape(RoundedRectangle(cornerRadius: 4))
    }
}
