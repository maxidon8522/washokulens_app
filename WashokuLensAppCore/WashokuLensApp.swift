import SwiftUI

@main
struct WashokuLensApp: App {
    @StateObject private var state = AppState()
    @StateObject private var router = Router()
    @Namespace private var heroNamespace

    var body: some Scene {
        WindowGroup {
            NavigationStack(path: $router.path) {
                HomeView()
                    .navigationDestination(for: AppRoute.self) { route in
                        switch route {
                        case .home:
                            HomeView()
                        case .startMenu:
                            StartMenuView()
                        case .capture:
                            CaptureView(namespace: heroNamespace)
                        case .learn:
                            LearnView(namespace: heroNamespace)
                        case .about:
                            AboutView()
                        case .guidedDemo:
                            // Step 19 で実装
                            GuidedDemoView()
                        case .autoplayDemo:
                            GuidedDemoView() // Autoplay uses same GuidedDemoView
                        case .quickTour:
                            QuickTourView()
                        case .categoryPicker(let source):
                            CategoryPickerView(source: source)
                        case .accessibilityPreview:
                            AccessibilityPreviewView()
                        }
                    }
            }
            .environmentObject(state)
            .environmentObject(router)
            .applyAccessibilityPreview(state)
            .task {
                // 起動時にデータを読み込む
                do {
                    let service = DataService()
                    let data = try service.loadData()
                    state.db = data

                    #if DEBUG
                    let errors = service.validate(data)
                    for error in errors {
                        print("⚠️ Validation: \(error)")
                    }
                    #endif
                } catch {
                    print("❌ Data load failed: \(error)")
                }
            }
        }
    }
}

// MARK: - Placeholder（未実装画面用の仮View）
struct PlaceholderView: View {
    let title: String

    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: "hammer.fill")
                .font(.largeTitle)
                .foregroundStyle(.secondary)
            Text(title)
                .font(.title2.bold())
            Text("Coming soon")
                .foregroundStyle(.secondary)
        }
        .navigationTitle(title)
    }
}
