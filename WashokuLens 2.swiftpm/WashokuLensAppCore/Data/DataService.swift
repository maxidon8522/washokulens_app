import Foundation

// MARK: - Errors

enum DataError: Error, LocalizedError {
    case fileNotFound

    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "WashokuData.json not found in Bundle"
        }
    }
}

enum ValidationError: Error, CustomStringConvertible {
    case missingWhy(category: String)
    case noSymbolisms(category: String)
    case missingSourceID(category: String)
    case missingHowSourceID(category: String)
    case missingNextTimeTip(category: String)

    var description: String {
        switch self {
        case .missingWhy(let cat):
            return "[\(cat)] How card: some steps are missing 'why'"
        case .noSymbolisms(let cat):
            return "[\(cat)] Story card: no symbolisms found"
        case .missingSourceID(let cat):
            return "[\(cat)] Story card: some symbolisms are missing 'sourceID'"
        case .missingHowSourceID(let cat):
            return "[\(cat)] How card: missing 'sourceID'"
        case .missingNextTimeTip(let cat):
            return "[\(cat)] Tip card: missing 'nextTimeTip'"
        }
    }
}

// MARK: - DataService

final class DataService {

    /// Bundle から WashokuData.json を読み込みデコードする
    func loadData() throws -> WashokuData {
        guard let url = Bundle.main.url(
            forResource: "WashokuData", withExtension: "json"
        ) else {
            throw DataError.fileNotFound
        }
        let data = try Data(contentsOf: url)
        let decoder = JSONDecoder()
        return try decoder.decode(WashokuData.self, from: data)
    }

    /// コンテンツ品質バリデーション（Debug ビルドで実行推奨）
    func validate(_ data: WashokuData) -> [ValidationError] {
        var errors: [ValidationError] = []

        for cat in data.categories {
            // How: 全ステップに why が存在するか
            if !cat.cards.how.steps.allSatisfy({ !$0.why.isEmpty }) {
                errors.append(.missingWhy(category: cat.id))
            }

            // How: sourceID が存在するか
            if cat.cards.how.sourceID.isEmpty {
                errors.append(.missingHowSourceID(category: cat.id))
            }

            // Story: symbolisms が1件以上あるか
            if cat.cards.story.symbolisms.isEmpty {
                errors.append(.noSymbolisms(category: cat.id))
            }

            // Story: 全 symbolism に sourceID があるか
            if !cat.cards.story.symbolisms.allSatisfy({ !$0.sourceID.isEmpty }) {
                errors.append(.missingSourceID(category: cat.id))
            }

            // Tip: nextTimeTip が存在するか
            if cat.cards.tip.nextTimeTip.isEmpty {
                errors.append(.missingNextTimeTip(category: cat.id))
            }
        }

        return errors
    }
}
