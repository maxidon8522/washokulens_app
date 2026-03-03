import SwiftUI
import Combine

/// 画面遷移先の定義
enum AppRoute: Hashable {
    case home
    case startMenu
    case capture
    case learn
    case about
    case guidedDemo
    case autoplayDemo
    case quickTour
    case categoryPicker(source: PickerSource)
    case accessibilityPreview
}

enum PickerSource: Hashable {
    case home
    case learn
}

/// NavigationStack ベースの画面遷移管理
@MainActor
final class Router: ObservableObject {
    @Published var path = NavigationPath()

    /// 指定画面に遷移
    func navigate(to route: AppRoute) {
        path.append(route)
    }

    /// Home まで一気に戻る
    func popToRoot() {
        path = NavigationPath()
    }

    /// 一つ前の画面に戻る
    func pop() {
        guard !path.isEmpty else { return }
        path.removeLast()
    }
}
