import Foundation

// MARK: - Root
struct WashokuData: Codable {
    let sources: [Source]
    let categories: [WashokuCategory]
}

struct Source: Codable, Identifiable {
    let id: String
    let citation: String
    let type: String  // "book", "article", "web"
}

struct WashokuCategory: Codable, Identifiable {
    let id: String
    let displayName: String
    let pronunciation: String
    let emoji: String
    let cards: Cards
}

struct Cards: Codable {
    let how: HowCard
    let story: StoryCard
    let tip: TipCard
}

// MARK: - How Card
struct HowCard: Codable {
    let title: String
    let culturalDisclaimer: String
    let sourceID: String
    let confidenceBadge: CulturalConfidence
    let steps: [HowStep]
    let doNot: String
}

struct HowStep: Codable {
    let instruction: String
    let why: String
}

// MARK: - Story Card
struct StoryCard: Codable {
    let title: String
    let body: String
    let confidenceBadge: CulturalConfidence?
    let symbolisms: [Symbolism]
}

struct Symbolism: Codable, Identifiable {
    let keyword: String
    let emoji: String
    let meaning: String
    let sourceID: String

    var id: String { keyword }
}

// MARK: - Tip Card
struct TipCard: Codable {
    let title: String
    let confidenceBadge: CulturalConfidence?
    let orderingTip: String
    let flavorTwist: String
    let phrases: [Phrase]
    let nextTimeTip: String
    let respectfulFallback: String
}

struct Phrase: Codable, Identifiable {
    let phrase: String
    let meaning: String

    var id: String { phrase }
}
