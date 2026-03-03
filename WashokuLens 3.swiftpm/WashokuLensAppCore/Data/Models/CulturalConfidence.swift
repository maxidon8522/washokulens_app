import Foundation

/// 食文化情報の確信度バッジ
/// How / Story / Tip カードに表示し、地域差への敬意を示す
enum CulturalConfidence: String, Codable {
    case common   // ✅ 全国共通の作法
    case varies   // ⚠️ 地域・店舗による差あり
    case askStaff // 🗣️ 店員に確認推奨

    var icon: String {
        switch self {
        case .common:   return "✅"
        case .varies:   return "⚠️"
        case .askStaff: return "🗣️"
        }
    }

    var label: String {
        switch self {
        case .common:   return "Common"
        case .varies:   return "Varies"
        case .askStaff: return "Ask staff"
        }
    }

    var explanation: String {
        switch self {
        case .common:   return "Widely practiced across Japan"
        case .varies:   return "Depends on region or restaurant"
        case .askStaff: return "Best confirmed politely on-site"
        }
    }
}
