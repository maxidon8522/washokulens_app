import SwiftUI

struct HomeView: View {
    @EnvironmentObject var state: AppState
    @EnvironmentObject var router: Router

    // Menu State
    @State private var isMenuPresented = false

    var body: some View {
        ZStack {
            // New Primary Background
            Color.brandNavy.ignoresSafeArea()

            VStack(spacing: 0) {
                header
                Spacer()
                mainContent
                Spacer()
            }
        }
        .overlay(alignment: .leading) {
            if isMenuPresented {
                sideMenu
            }
        }
        #if os(iOS)
        .toolbar(.hidden, for: .navigationBar)
        #endif
    }

    // MARK: - Header
    private var header: some View {
        HStack {
            // Hamburger Menu
            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    isMenuPresented.toggle()
                }
            } label: {
                Image(systemName: "line.3.horizontal")
                    .font(.title)
                    .foregroundStyle(.white)
                    .frame(width: 44, height: 44)
            }
            .accessibilityLabel("Menu")

            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.top, 5) // Raised by another 10 points (15 - 10 = 5)
    }

    // MARK: - Main Content
    private var mainContent: some View {
        VStack(spacing: 60) {
            
            // Central Focus Area
            ZStack {
                // 1. Sushi Graphic (Bottom-most layer, behind rings)
                Image("home_sushi")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 323) // 1.05x from 308
                    .offset(x: -57, y: 30) // Shifted 3 right (-60 + 3 = -57)
                
                // 2. Background rings & Viewfinder (Middle/Top layers)
                ZStack {
                    ZStack {
                        // Outer ring 1 (white/washi)
                        Circle()
                            .stroke(Color.washiSurface, lineWidth: 17)
                            .frame(width: 320, height: 320)
                        
                        // Outer ring 2 (gold)
                        Circle()
                            .stroke(Color.brandGold, lineWidth: 4)
                            .frame(width: 334, height: 334)
                    }
                    .scaleEffect(1.07) // The 107% size increase from the latest request applies only to the rings
                    
                    // 3. Viewfinder bracketing (Centered within the rings)
                    VStack(spacing: 60) {
                        HStack(spacing: 60) {
                            CornerBracket(rotation: 0)
                            CornerBracket(rotation: 90)
                        }
                        HStack(spacing: 60) {
                            CornerBracket(rotation: -90)
                            CornerBracket(rotation: 180)
                        }
                    }
                    .foregroundStyle(.white)
                    .frame(width: 120, height: 120)
                }
                .scaleEffect(0.77) // 77% scale
                .offset(x: 40, y: -70) // Moved down by 10 (-80 -> -70)
            }
            .padding(.top, 20)
            .padding(.bottom, 20)
            
            // "SCAN MEAL" Button
            Button {
                router.navigate(to: .capture)
            } label: {
                Text("SCAN MEAL")
                    .font(.system(size: 26, weight: .bold)) // 90% of 29 is roughly 26
                    .foregroundStyle(Color.brandNavyDark)
                    .padding(.vertical, 14)
                    .frame(maxWidth: .infinity)
                    .background(Color.brandLightGray)
                    .clipShape(Capsule())
            }
            .buttonStyle(.plain)
            .padding(.horizontal, 50) // Increased padding by 10 on each side
            .offset(y: -35) // Move button up by another 15 (-20 -> -35)
            .accessibilityLabel("Scan meal with camera")
        }
    }
    
    // MARK: - Side Menu
    private var sideMenu: some View {
        ZStack(alignment: .leading) {
            Color.black.opacity(0.4)
                .ignoresSafeArea()
                .onTapGesture {
                    withAnimation { isMenuPresented = false }
                }
            
            VStack(alignment: .leading, spacing: 20) {
                Text("Menu")
                    .font(.title2.bold())
                    .foregroundStyle(Color.brandGold)
                    .padding(.top, 40)
                    .padding(.bottom, 20)
                
                MenuItem(icon: "play.circle.fill", title: "3-Minute Demo") {
                    state.isDemoMode = true
                    router.navigate(to: .guidedDemo)
                    isMenuPresented = false
                }
                
                MenuItem(icon: "bolt.fill", title: "60-sec Tour") {
                    state.isAutoplayMode = true
                    router.navigate(to: .quickTour)
                    isMenuPresented = false
                }
                
                MenuItem(icon: "photo.on.rectangle", title: "Try a Sample") {
                    loadSampleAndNavigate()
                    isMenuPresented = false
                }
                
                MenuItem(icon: "list.bullet.rectangle", title: "Manual Pick") {
                    router.navigate(to: .categoryPicker(source: .home))
                    isMenuPresented = false
                }
                
                Divider().background(.white.opacity(0.3))
                
                MenuItem(icon: "gearshape", title: "Settings") {
                    router.navigate(to: .accessibilityPreview)
                    isMenuPresented = false
                }
                
                MenuItem(icon: "info.circle", title: "About Washoku Lens") {
                    router.navigate(to: .about)
                    isMenuPresented = false
                }
                
                Spacer()
            }
            .padding(.horizontal, 24)
            .frame(width: 280, alignment: .leading)
            .background(Color.brandNavyDark)
            .ignoresSafeArea()
            .transition(.move(edge: .leading))
        }
    }



    // MARK: - Actions
    private func loadSampleAndNavigate() {
        let assetName = "IMG_1799"
        let predictions: [(label: String, confidence: Double)] = [("sushi", 0.95), ("sashimi", 0.04)]
        #if canImport(UIKit)
        state.selectedImage = UIImage(named: assetName)
        #endif
        state.topPredictions = predictions
        if let category = state.db?.categories.first(where: { $0.id == "sushi" }) {
            state.selectCategory(category.id)
        }
        router.navigate(to: .learn)
    }
}

// MARK: - Helper Views

/// A single item row in the side menu
struct MenuItem: View {
    let icon: String
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                Image(systemName: icon)
                    .font(.title3)
                    .foregroundStyle(Color.brandGold)
                    .frame(width: 24)
                Text(title)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(.white)
                Spacer()
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(.plain)
    }
}

/// A bracket shape `[ ` for the central viewfinder graphic
struct CornerBracket: View {
    let rotation: Double
    var body: some View {
        Path { path in
            path.move(to: CGPoint(x: 0, y: 20))
            path.addLine(to: CGPoint(x: 0, y: 0))
            path.addLine(to: CGPoint(x: 20, y: 0))
        }
        .stroke(style: StrokeStyle(lineWidth: 3, lineCap: .square, lineJoin: .miter))
        .frame(width: 20, height: 20)
        .rotationEffect(.degrees(rotation))
    }
}

#Preview {
    NavigationStack {
        HomeView()
            .environmentObject(AppState())
            .environmentObject(Router())
    }
}
