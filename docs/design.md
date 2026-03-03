# Washoku Lens — 詳細設計書 (Engineering Design Document)

> **Version:** 1.1  
> **Last Updated:** 2026-02-18  
> **対象仕様書:** specification.md v3.1  
> **Platform:** iOS 17+ / iPadOS (Swift Playground App)  
> **Architecture:** MVVM + Service Layer

---

## 1. アーキテクチャ概要

```mermaid
graph TB
    subgraph View Layer
        HV[HomeView]
        CV[CaptureView]
        LV[LearnView]
        PV[CategoryPickerView]
        AV[AboutView]
        DV[DemoCoachView]
        APV[AutoplayView]
        AcV[AccessibilityPreviewView]
    end

    subgraph ViewModel Layer
        AS[AppState]
        DC[DemoController]
        APC[AutoplayController]
    end

    subgraph Service Layer
        DS[DataService]
        IC[ImageClassifier]
        SE[SaliencyEngine]
        HM[HapticsManager]
    end

    subgraph Data Layer
        JSON[(WashokuData.json)]
        ML[(WashokuClassifier.mlmodel)]
        SA[(Sample Images)]
    end

    HV --> AS
    CV --> AS
    LV --> AS
    PV --> AS
    DV --> DC
    APV --> APC
    DC --> AS
    APC --> AS
    AS --> DS
    AS --> IC
    LV --> SE
    LV --> HM
    DS --> JSON
    IC --> ML
    DV --> SA
    APV --> SA
end
```

### 1.1 設計原則

| 原則 | 適用 |
|------|------|
| **Single Source of Truth** | `AppState` が全画面の状態を管理 |
| **Offline-first** | 全データをバンドル同梱、ネットワーク通信コード不在 |
| **Permissionless Demo** | Demo/Autoplay/Sample/Manual は権限ダイアログなし |
| **Fail-gracefully** | ML失敗時も Picker で学びに到達可能 |
| **Accessibility-by-design** | 色依存禁止、全要素に accessibilityLabel |

---

## 2. 画面遷移設計

```mermaid
stateDiagram-v2
    [*] --> Home

    Home --> StartMenu: Start
    Home --> Learn: Try a sample (Sushi)
    Home --> CategoryPicker: I'll choose manually
    Home --> GuidedDemo: 3-Minute Demo → Guided
    Home --> AutoplayDemo: 3-Minute Demo → Autoplay
    Home --> QuickTour: 60-sec Tour
    Home --> About: ⓘ

    StartMenu --> Capture: Camera / Photo Library
    StartMenu --> Learn: Sample (権限なしで確実)

    Capture --> Learn: Photo selected + ML
    Capture --> CategoryPicker: I'll choose manually

    Learn --> CategoryPicker: Not this dish?
    CategoryPicker --> Learn: Category selected

    GuidedDemo --> Learn: Coach-guided flow
    AutoplayDemo --> Learn: Auto-animated flow
    AutoplayDemo --> GuidedDemo: Tap to take over

    Learn --> Home: Try another
    Learn --> Capture: Try another (camera)
```

### 2.1 NavigationPath 設計

```swift
enum AppRoute: Hashable {
    case home
    case startMenu
    case capture
    case learn
    case about
    case guidedDemo
    case autoplayDemo
    case quickTour
}

// NavigationStack ベース（iOS 16+）
@MainActor
final class Router: ObservableObject {
    @Published var path = NavigationPath()

    func navigate(to route: AppRoute) {
        path.append(route)
    }

    func popToRoot() {
        path = NavigationPath()
    }
}
```

---

## 3. 状態管理設計（AppState）

```swift
@MainActor
final class AppState: ObservableObject {
    // ─── Image & ML ───
    @Published var selectedImage: UIImage? = nil
    @Published var topPredictions: [(label: String, confidence: Double)] = []

    // ─── User Override ───
    @Published var chosenCategoryID: String? = nil

    // ─── Data ───
    @Published var db: WashokuData? = nil

    // ─── Empathy Meter ───
    @Published var empathyScore: Int = 0
    @Published var empathyActions: Set<EmpathyAction> = []  // 重複加点防止
    @Published var respectfulBiteEarned: Bool = false

    // ─── Demo Mode ───
    @Published var isDemoMode: Bool = false
    @Published var isAutoplayMode: Bool = false

    // ─── Explainability ───
    @Published var saliencyImage: UIImage? = nil
    @Published var showExplainability: Bool = false

    // ─── Accessibility Preview ───
    @Published var simulateReduceTransparency: Bool = false
    @Published var simulateLargeType: Bool = false

    // ─── Derived Properties ───
    var predictedCategoryID: String? {
        topPredictions.first?.label
    }

    var confidence: Double {
        topPredictions.first?.confidence ?? 0.0
    }

    var confidenceLevel: ConfidenceLevel {
        if topPredictions.isEmpty { return .unidentified }
        return confidence >= 0.8 ? .confident : .notSure
    }

    var activeCategoryID: String? {
        chosenCategoryID ?? predictedCategoryID
    }

    var activeCategory: WashokuCategory? {
        guard let id = activeCategoryID else { return nil }
        return db?.categories.first { $0.id == id }
    }

    var empathyMaxScore: Int {
        // ▶ 修正 F: 全カテゴリで一定（5点）にして体験を公平に。
        //   3カード閲覧 + 2つの Symbolism Pop-up = 常に5点で100%到達
        return Constants.empathyMaxScore
    }

    var empathyPercentage: Double {
        guard empathyMaxScore > 0 else { return 0 }
        return Double(empathyScore) / Double(empathyMaxScore) * 100
    }

    var empathyMessage: String {
        switch empathyPercentage {
        case 0..<30:   return "Just eating"
        case 30..<70:  return "Getting curious"
        case 70..<100: return "Almost there!"
        default:       return "Tasting the culture!"
        }
    }
}

// ─── Supporting Types ───
enum ConfidenceLevel {
    case confident      // ≥ 0.8  → ✅
    case notSure        // < 0.8  → ⚠️
    case unidentified   // empty  → ❌

    var icon: String {
        switch self {
        case .confident:    return "✅"
        case .notSure:      return "⚠️"
        case .unidentified: return "❌"
        }
    }

    var label: String {
        switch self {
        case .confident:    return "Confident"
        case .notSure:      return "Not sure — choose a dish"
        case .unidentified: return "Couldn't identify this dish"
        }
    }
}

enum EmpathyAction: Hashable {
    case viewedHow
    case viewedStory
    case viewedTip
    case viewedSymbolism(keyword: String)
}
```

### 3.1 AppState アクション

```swift
extension AppState {
    func reset() {
        selectedImage = nil
        topPredictions = []
        chosenCategoryID = nil
        empathyScore = 0
        empathyActions = []
        respectfulBiteEarned = false
        isDemoMode = false
        isAutoplayMode = false
        saliencyImage = nil
        showExplainability = false
    }

    func recordEmpathy(_ action: EmpathyAction) {
        guard !empathyActions.contains(action) else { return }
        empathyActions.insert(action)
        empathyScore += 1
        if empathyScore >= empathyMaxScore {
            respectfulBiteEarned = true
        }
    }

    func selectCategory(_ id: String) {
        chosenCategoryID = id
        empathyScore = 0
        empathyActions = []
        respectfulBiteEarned = false
    }
}
```

---

## 4. Service Layer 設計

### 4.1 DataService

```swift
final class DataService {
    static let shared = DataService()

    func loadData() throws -> WashokuData {
        guard let url = Bundle.main.url(
            forResource: "WashokuData", withExtension: "json"
        ) else {
            throw DataError.fileNotFound
        }
        let data = try Data(contentsOf: url)
        return try JSONDecoder().decode(WashokuData.self, from: data)
    }

    /// コンテンツ品質バリデーション（Debug ビルドのみ）
    func validate(_ data: WashokuData) -> [ValidationError] {
        var errors: [ValidationError] = []
        for cat in data.categories {
            // How: 全ステップに why
            if !cat.cards.how.steps.allSatisfy({ !$0.why.isEmpty }) {
                errors.append(.missingWhy(category: cat.id))
            }
            // Story: symbolisms 1件以上 + sourceID
            if cat.cards.story.symbolisms.isEmpty {
                errors.append(.noSymbolisms(category: cat.id))
            }
            if !cat.cards.story.symbolisms.allSatisfy({ !$0.sourceID.isEmpty }) {
                errors.append(.missingSourceID(category: cat.id))
            }
            // How: sourceID
            if cat.cards.how.sourceID.isEmpty {
                errors.append(.missingHowSourceID(category: cat.id))
            }
            // Tip: nextTimeTip
            if cat.cards.tip.nextTimeTip.isEmpty {
                errors.append(.missingNextTimeTip(category: cat.id))
            }
        }
        return errors
    }
}
```

### 4.2 ImageClassifier（Top-2 対応 + キャンセル/最新反映ガード）

> [!CAUTION]
> **修正 D**: 推論の多重実行を防止。`requestID` で最新リクエストのみ反映し、前回Taskを自動キャンセル。

```swift
import Vision
import CoreML

final class ImageClassifier {
    private var model: VNCoreMLModel?
    private var currentTask: Task<Void, Never>?
    private var latestRequestID: UUID = UUID()

    init() {
        do {
            let config = MLModelConfiguration()
            let mlModel = try WashokuClassifier(configuration: config).model
            self.model = try VNCoreMLModel(for: mlModel)
        } catch {
            assertionFailure("Failed to load ML model: \(error)")
        }
    }

    /// Top-2 予測を返す。前回の推論が走っていればキャンセル。
    func classify(image: UIImage, into state: AppState) {
        currentTask?.cancel()
        let requestID = UUID()
        latestRequestID = requestID

        currentTask = Task { @MainActor in
            let results = await performClassification(image: image)
            // 最新リクエストのみ反映（古い結果は無視）
            guard requestID == latestRequestID, !Task.isCancelled else { return }
            state.topPredictions = results
        }
    }

    private func performClassification(image: UIImage) async -> [(label: String, confidence: Double)] {
        guard let model = model,
              let ciImage = CIImage(image: image) else { return [] }

        return await withCheckedContinuation { continuation in
            let request = VNCoreMLRequest(model: model) { request, error in
                guard let results = request.results as? [VNClassificationObservation] else {
                    continuation.resume(returning: [])
                    return
                }
                let top2 = results.prefix(2).map {
                    (label: $0.identifier, confidence: Double($0.confidence))
                }
                continuation.resume(returning: Array(top2))
            }
            request.imageCropAndScaleOption = .centerCrop
            let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(returning: [])
            }
        }
    }
}
```

### 4.3 SaliencyEngine（Explainability Overlay）

> [!CAUTION]
> **修正 A**: `CIColorThreshold` は iOS 標準フィルタに存在しない。
> Reduce Transparency 用の輪郭ハイライトは pixelBuffer を CPU で直接二値化する。

```swift
import Vision
import CoreVideo

final class SaliencyEngine {

    /// サリエンシーマップを生成（Vision Framework 標準機能）
    func generateSaliencyMap(from image: UIImage) async -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }

        return await withCheckedContinuation { continuation in
            let request = VNGenerateAttentionBasedSaliencyImageRequest { request, error in
                guard let observation = request.results?.first
                    as? VNSaliencyImageObservation,
                    let pixelBuffer = observation.pixelBuffer else {
                    continuation.resume(returning: nil)
                    return
                }
                let saliencyCIImage = CIImage(cvPixelBuffer: pixelBuffer)
                let context = CIContext()
                guard let cgImage = context.createCGImage(
                    saliencyCIImage, from: saliencyCIImage.extent
                ) else {
                    continuation.resume(returning: nil)
                    return
                }
                continuation.resume(returning: UIImage(cgImage: cgImage))
            }

            let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(returning: nil)
            }
        }
    }

    /// Reduce Transparency ON 時用：CPU で pixelBuffer を直接二値化 → 輪郭
    func generateOutlineHighlight(from image: UIImage) async -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }

        return await withCheckedContinuation { continuation in
            let request = VNGenerateAttentionBasedSaliencyImageRequest { request, _ in
                guard let observation = request.results?.first
                    as? VNSaliencyImageObservation,
                    let pixelBuffer = observation.pixelBuffer else {
                    continuation.resume(returning: nil)
                    return
                }
                // CPU で二値化（CIColorThreshold は iOS 非標準のため不使用）
                let result = Self.thresholdPixelBuffer(pixelBuffer, threshold: 0.3)
                continuation.resume(returning: result)
            }
            let handler = VNImageRequestHandler(ciImage: ciImage, options: [:])
            do {
                try handler.perform([request])
            } catch {
                continuation.resume(returning: nil)
            }
        }
    }

    /// pixelBuffer のグレースケール値を閾値で二値化し UIImage を返す
    private static func thresholdPixelBuffer(
        _ buffer: CVPixelBuffer, threshold: Float
    ) -> UIImage? {
        CVPixelBufferLockBaseAddress(buffer, .readOnly)
        defer { CVPixelBufferUnlockBaseAddress(buffer, .readOnly) }

        let width = CVPixelBufferGetWidth(buffer)
        let height = CVPixelBufferGetHeight(buffer)
        guard let baseAddress = CVPixelBufferGetBaseAddress(buffer) else { return nil }

        let floatBuffer = baseAddress.assumingMemoryBound(to: Float.self)
        let bytesPerRow = CVPixelBufferGetBytesPerRow(buffer) / MemoryLayout<Float>.size

        // RGBA 画像を生成
        var rgbaData = [UInt8](repeating: 0, count: width * height * 4)
        for y in 0..<height {
            for x in 0..<width {
                let val = floatBuffer[y * bytesPerRow + x]
                let idx = (y * width + x) * 4
                let on: UInt8 = val >= threshold ? 255 : 0
                rgbaData[idx]     = on  // R
                rgbaData[idx + 1] = on  // G
                rgbaData[idx + 2] = on  // B
                rgbaData[idx + 3] = on > 0 ? 180 : 0  // A (半透明)
            }
        }

        let colorSpace = CGColorSpaceCreateDeviceRGB()
        guard let context = CGContext(
            data: &rgbaData, width: width, height: height,
            bitsPerComponent: 8, bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ), let cgImage = context.makeImage() else { return nil }
        return UIImage(cgImage: cgImage)
    }
}
```

### 4.4 HapticsManager（クールダウン付き）

> [!NOTE]
> **改善**: 連打・タブ高速切替時の多重発火防止のため 150ms クールダウンを実装。

```swift
import UIKit

final class HapticsManager {
    static let shared = HapticsManager()
    private var lastFireTime: CFTimeInterval = 0
    private let cooldown: CFTimeInterval = 0.15  // 150ms

    private func throttled(_ block: () -> Void) {
        let now = CACurrentMediaTime()
        guard now - lastFireTime >= cooldown else { return }
        lastFireTime = now
        block()
    }

    func dishIdentified() {
        throttled { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    }

    func cardSwitched() {
        throttled { UISelectionFeedbackGenerator().selectionChanged() }
    }

    func identificationFailed() {
        throttled { UINotificationFeedbackGenerator().notificationOccurred(.error) }
    }

    func meaningPopup() {
        throttled { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    }

    func explainabilityShown() {
        throttled { UIImpactFeedbackGenerator(style: .light).impactOccurred() }
    }

    func empathyMilestone() {
        throttled { UINotificationFeedbackGenerator().notificationOccurred(.success) }
    }

    func respectfulBite() {
        throttled { UIImpactFeedbackGenerator(style: .heavy).impactOccurred() }
    }
}
```

---

## 5. データモデル詳細設計

### 5.1 核モデル + Cultural Confidence Badge

```swift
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
    let confidenceBadge: CulturalConfidence  // §18.4
    let steps: [HowStep]
    let doNot: String
}

enum CulturalConfidence: String, Codable {
    case common   // ✅ 全国共通
    case varies   // ⚠️ 地域差あり
    case askStaff // 🗣️ 店員に確認
}

struct HowStep: Codable {
    let instruction: String
    let why: String
}

// MARK: - Story Card (▶ 修正 G: confidenceBadge 追加)
struct StoryCard: Codable {
    let title: String
    let body: String
    let confidenceBadge: CulturalConfidence?  // nil の場合は非表示
    let symbolisms: [Symbolism]
}

struct Symbolism: Codable {
    let keyword: String
    let emoji: String
    let meaning: String
    let sourceID: String
}

// MARK: - Tip Card (▶ 修正 G: confidenceBadge 追加)
struct TipCard: Codable {
    let title: String
    let confidenceBadge: CulturalConfidence?  // nil の場合は非表示
    let orderingTip: String
    let flavorTwist: String
    let phrases: [Phrase]
    let nextTimeTip: String
    let respectfulFallback: String
}

struct Phrase: Codable {
    let phrase: String
    let meaning: String
}
```

### 5.2 JSON サンプル（Sushi エントリ）

```json
{
  "sources": [
    { "id": "src_01", "citation": "Corson, T. (2008). The Story of Sushi.", "type": "book" }
  ],
  "categories": [
    {
      "id": "sushi",
      "displayName": "Sushi",
      "pronunciation": "soo-shee",
      "emoji": "🍣",
      "cards": {
        "how": {
          "title": "How to Eat Sushi",
          "culturalDisclaimer": "This can vary by restaurant — when in doubt, follow the staff.",
          "sourceID": "src_01",
          "confidenceBadge": "common",
          "steps": [
            { "instruction": "Pick up the sushi with your fingers or chopsticks.", "why": "Using fingers is traditional and gives you better control." },
            { "instruction": "Dip the fish side into soy sauce.", "why": "The rice absorbs too much soy sauce and will fall apart." },
            { "instruction": "Eat it in one bite.", "why": "Biting it in half causes it to crumble." }
          ],
          "doNot": "Don't mix wasabi (wah-sah-bee) into soy sauce."
        },
        "story": {
          "title": "The Story of Sushi",
          "body": "Sushi originated as a preservation method called narezushi...",
          "symbolisms": [
            { "keyword": "Prosperity", "emoji": "🎏", "meaning": "Tai (tah-ee, sea bream) is served at celebrations.", "sourceID": "src_01" },
            { "keyword": "Longevity", "emoji": "🦐", "meaning": "Ebi (eh-bee, shrimp) symbolizes a long life.", "sourceID": "src_01" }
          ]
        },
        "tip": {
          "title": "Travel Tips for Sushi",
          "orderingTip": "Start with light-flavored fish, then move to rich.",
          "flavorTwist": "Ask for 'gari' (gah-ree, pickled ginger) to cleanse your palate.",
          "phrases": [
            { "phrase": "Omakase (oh-mah-kah-seh)", "meaning": "Chef's choice." }
          ],
          "nextTimeTip": "Start with light white fish and end with rich tuna.",
          "respectfulFallback": "Could you show me the best way to eat this?"
        }
      }
    }
  ]
}
```

---

## 6. View 設計

### 6.1 ファイル一覧と責務

| ファイル | 責務 | 主要 State 依存 |
|---------|------|----------------|
| `WashokuLensApp.swift` | Entry point, NavigationStack, 環境注入, `@Namespace` 保持 | `AppState`, `Router` |
| `HomeView.swift` | Start / Demo / Sample / Manual / 60-sec Tour / About | `Router` |
| `StartMenuView.swift` | ▶ 修正 E: Camera / Photo Library / Sample の3択覆い | `Router` |
| `CaptureView.swift` | カメラ + フォトライブラリ + Manual | `AppState.selectedImage` |
| `LearnView.swift` | 結果ヘッダー + One Sentence Value + カードタブ + Meter + Bite | `AppState.activeCategory`, `empathy*` |
| `CardView.swift` | How / Story / Tip の各カード描画 + Source表示 | `activeCategory.cards` |
| `MeaningPopup.swift` | Symbolism ポップアップ | `Symbolism` |
| `ExplainabilityView.swift` | サリエンシーマップ overlay + 免責文 | `AppState.saliencyImage` |
| `RespectfulBiteView.swift` | 🏅 バッジ + 行動提案 | `respectfulBiteEarned` |
| `ConfidenceGaugeView.swift` | 円形ゲージ + アイコン + 文言 | `confidence`, `confidenceLevel` |
| `EmpathyMeterView.swift` | 進捗バー + メッセージ | `empathyPercentage` |
| `CulturalBadgeView.swift` | ✅/⚠️/🗣️ バッジ（How/Story/Tip共通） | `CulturalConfidence` |
| `UnidentifiedHeaderView.swift` | ML完全失敗時の専用UI | `confidenceLevel == .unidentified` |
| `CardTabMenu.swift` | Dynamic Type 大文字時の Menu フォールバック | `selectedTab` |
| `SourceCitationView.swift` | カード内 Source 表示 (▶ 提案 ③) | `sourceID` → `Source` |
| `CategoryPickerView.swift` | Suggested + All dishes | `topPredictions` |
| `DemoCoachView.swift` | Guided Demo コーチマーク | `DemoController` |
| `AutoplayView.swift` | 60秒自動再生 | `AutoplayController` |
| `QuickTourView.swift` | ▶ 提案 ① 60-sec Tour（審査員最短導線） | `AutoplayController` |
| `AccessibilityPreviewView.swift` | Reduce Transparency / Large Type トグル | `AppState.simulate*` |
| `AboutView.swift` | Philosophy / Privacy / Sources + Cultural Note | `db.sources` |

### 6.2 LearnView 構造（コア画面）

> [!NOTE]
> **修正 B**: `@Namespace` は親 View（`NavigationStack` 直下）で保持し、子へ `environment` または `init` で注入する。
> static 共有は `@Namespace` のライフサイクルに反し、コンパイルエラーとなるため禁止。

```swift
// 親 View（WashokuLensApp または ContentView）で定義
struct ContentView: View {
    @Namespace private var heroNamespace  // ▶ ここでのみ宣言
    @EnvironmentObject var state: AppState

    var body: some View {
        NavigationStack(path: $router.path) {
            HomeView()
                .navigationDestination(for: AppRoute.self) { route in
                    switch route {
                    case .capture: CaptureView(namespace: heroNamespace)
                    case .learn:   LearnView(namespace: heroNamespace)
                    // ...
                    }
                }
        }
    }
}

// LearnView が Namespace を受け取る
struct LearnView: View {
    let namespace: Namespace.ID  // ▶ 親から注入
    @EnvironmentObject var state: AppState
    @Environment(\.accessibilityReduceMotion) var reduceMotion
    @Environment(\.accessibilityReduceTransparency) var reduceTransparency
    @State private var selectedTab: CardTab = .story
    @State private var showMeaning: Symbolism? = nil

    enum CardTab: String, CaseIterable {
        case how = "How"
        case story = "Story"
        case tip = "Tip"
    }

    var body: some View {
        ScrollView {
            // 0. One Sentence Value (▶ 提案 ②)
            Text("Turn eating into cultural understanding.")
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .accessibilityLabel("Turn eating into cultural understanding")

            // 1. Result Header (matchedGeometryEffect)
            ResultHeaderView(namespace: namespace)

            // 2. Confidence Gauge (色+文言+アイコン)
            ConfidenceGaugeView()

            // 3. "Why this guess?" + 免責 (▶ 修正 H)
            ExplainabilityButton()
            if state.showExplainability {
                Text("This highlights regions that influenced the guess — not a certainty.")
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }

            // 4. "Not this dish?" (confidence < 0.8)
            if state.confidenceLevel == .notSure {
                PickerPromptView()
            }
            // ML完全失敗時は専用ヘッダー
            if state.confidenceLevel == .unidentified {
                UnidentifiedHeaderView()  // ▶ 細かい改善: ML失敗専用UI
            }

            // 5. Card Tabs (▶ Dynamic Type 大文字対応: Menu fallback)
            if typeSize >= .accessibility1 {
                CardTabMenu(selected: $selectedTab)  // Menu フォールバック
            } else {
                CardTabBar(selected: $selectedTab)
            }

            // 6. Card Content + Source表示 (▶ 提案 ③)
            switch selectedTab {
            case .how:
                HowCardView()
                    .onAppear { state.recordEmpathy(.viewedHow) }
            case .story:
                StoryCardView(onMeaningTap: { symbolism in
                    showMeaning = symbolism
                })
                .onAppear { state.recordEmpathy(.viewedStory) }
            case .tip:
                TipCardView()
                    .onAppear { state.recordEmpathy(.viewedTip) }
            }

            // 7. Empathy Meter
            EmpathyMeterView()

            // 8. Respectful Bite (100%時)
            if state.respectfulBiteEarned {
                RespectfulBiteView()
            }

            // 9. Try Another (親指領域に配置)
            TryAnotherButton()
                .padding(.bottom, 32)
        }
        .sheet(item: $showMeaning) { symbolism in
            MeaningPopup(symbolism: symbolism)
        }
    }
}
```

### 6.3 VoiceOver 読み上げ順制御

```swift
// LearnView 内の各要素に sortPriority を設定
ResultHeaderView()
    .accessibilityElement(children: .combine)
    .accessibilitySortPriority(9)

ExplainabilityButton()
    .accessibilitySortPriority(8)

PickerPromptView()
    .accessibilitySortPriority(7)

CardTabBar()
    .accessibilitySortPriority(6)

// Card Content
cardContent
    .accessibilitySortPriority(5)

EmpathyMeterView()
    .accessibilitySortPriority(4)

RespectfulBiteView()
    .accessibilitySortPriority(3)

TryAnotherButton()
    .accessibilitySortPriority(2)
```

---

## 7. Demo / Autoplay 設計

### 7.1 DemoController（Guided Demo）

```swift
// ▶ 修正 C: DemoStep を DemoController の外に出して共有型に。
//   AutoplayController.takeOver() からも参照可能になる。
enum DemoStep: Int, CaseIterable {
    case start, storySushi, meaningPopup, explainability,
         howCard, tipCard, empathyComplete, respectfulBite,
         lowConfidence, pickerSuggested, matchaStory, complete
}

enum CoachTarget {
    case demoButton, storyTab, symbolismKeyword, whyGuess,
         howTab, tipTab, meter, badge, pickerLink, suggested,
         tryAnother
}

@MainActor
final class DemoController: ObservableObject {
    @Published var currentStep: DemoStep = .start
    @Published var coachMessage: String = ""
    @Published var coachTarget: CoachTarget? = nil

    func advance(state: AppState) {
        guard let next = DemoStep(rawValue: currentStep.rawValue + 1) else {
            currentStep = .complete
            return
        }
        currentStep = next
        updateCoach(for: next, state: state)
    }

    private func updateCoach(for step: DemoStep, state: AppState) {
        switch step {
        case .storySushi:
            coachMessage = "Tap 'Story' to discover the meaning behind sushi"
            coachTarget = .storyTab
            loadSampleImage(.sushi, into: state)
        case .meaningPopup:
            coachMessage = "Tap 'Longevity' to see its cultural symbolism"
            coachTarget = .symbolismKeyword
        case .explainability:
            coachMessage = "Tap 'Why this guess?' to see what AI focused on"
            coachTarget = .whyGuess
        // ... 各ステップ
        case .complete:
            coachMessage = "Now try it with your own dish!"
            coachTarget = nil
        default: break
        }
    }

    func loadSampleImage(_ sample: SampleImage, into state: AppState) {
        state.selectedImage = UIImage(named: sample.assetName)
        // サンプル画像はプリセットの予測結果を使用
        state.topPredictions = sample.presetPredictions
    }
}

enum SampleImage {
    case sushi, matcha, lowConfidence

    var assetName: String {
        switch self {
        case .sushi: return "sample_sushi"
        case .matcha: return "sample_matcha"
        case .lowConfidence: return "sample_low_confidence"
        }
    }

    var presetPredictions: [(label: String, confidence: Double)] {
        switch self {
        case .sushi: return [("sushi", 0.92), ("sashimi", 0.05)]
        case .matcha: return [("matcha", 0.88), ("soba", 0.04)]
        case .lowConfidence: return [("sushi", 0.45), ("onigiri", 0.38)]
        }
    }
}
```

### 7.2 AutoplayController（60秒自動再生）

```swift
@MainActor
final class AutoplayController: ObservableObject {
    @Published var currentStep: Int = 0
    @Published var isPlaying: Bool = false
    @Published var canTakeOver: Bool = true

    private var timer: Timer?

    struct AutoplayStep {
        let delay: TimeInterval  // 前ステップからの秒数
        let action: (AppState) -> Void
        let description: String
    }

    let steps: [AutoplayStep] = [
        AutoplayStep(delay: 0, action: { state in
            // 1. Sushi サンプル画像ロード
            state.selectedImage = UIImage(named: "sample_sushi")
            state.topPredictions = [("sushi", 0.92), ("sashimi", 0.05)]
        }, description: "Loading Sushi sample"),

        AutoplayStep(delay: 3, action: { state in
            // 2-3. Story タブ → Meaning Pop-up
            state.recordEmpathy(.viewedStory)
        }, description: "Opening Story + Meaning Pop-up"),

        AutoplayStep(delay: 8, action: { state in
            // 4. Explainability Overlay
            state.showExplainability = true
        }, description: "Showing AI focus area"),

        AutoplayStep(delay: 14, action: { state in
            // 5. How タブ
            state.showExplainability = false
            state.recordEmpathy(.viewedHow)
        }, description: "Showing How to Eat"),

        AutoplayStep(delay: 20, action: { state in
            // 6. Tip タブ
            state.recordEmpathy(.viewedTip)
        }, description: "Showing Travel Tips"),

        AutoplayStep(delay: 26, action: { state in
            // 7. Empathy 完了
            state.recordEmpathy(.viewedSymbolism(keyword: "Prosperity"))
            state.recordEmpathy(.viewedSymbolism(keyword: "Longevity"))
        }, description: "Empathy Meter completing"),

        AutoplayStep(delay: 32, action: { state in
            // 8-9. 低confidence サンプルに切替
            state.selectedImage = UIImage(named: "sample_low_confidence")
            state.topPredictions = [("sushi", 0.45), ("onigiri", 0.38)]
            state.chosenCategoryID = nil
            state.empathyScore = 0
            state.empathyActions = []
            state.respectfulBiteEarned = false
        }, description: "Switching to low-confidence sample"),

        AutoplayStep(delay: 40, action: { state in
            // 10-11. Matcha 選択
            state.selectCategory("matcha")
            state.selectedImage = UIImage(named: "sample_matcha")
            state.topPredictions = [("matcha", 0.88), ("soba", 0.04)]
        }, description: "Auto-selecting Matcha"),

        AutoplayStep(delay: 50, action: { state in
            // 12. Matcha Meaning Pop-up
            state.recordEmpathy(.viewedStory)
        }, description: "Matcha Meaning Pop-up"),

        AutoplayStep(delay: 58, action: { _ in
            // 13. 完了
        }, description: "Demo complete")
    ]

    func start(state: AppState) {
        isPlaying = true
        currentStep = 0
        executeStep(0, state: state)
    }

    func stop() {
        isPlaying = false
        timer?.invalidate()
    }

    /// ユーザーがタップして Guided に切替 (▶ 修正 C: DemoStep を共有型で参照)
    func takeOver() -> DemoController {
        stop()
        let guided = DemoController()
        let stepIndex = min(currentStep, DemoStep.allCases.count - 1)
        guided.currentStep = DemoStep(rawValue: stepIndex) ?? .start
        return guided
    }

    private func executeStep(_ index: Int, state: AppState) {
        guard index < steps.count, isPlaying else {
            isPlaying = false
            return
        }
        let step = steps[index]
        let delay = index == 0 ? 0 : step.delay - (index > 0 ? steps[index-1].delay : 0)
        timer = Timer.scheduledTimer(withTimeInterval: delay, repeats: false) { [weak self] _ in
            Task { @MainActor in
                step.action(state)
                self?.currentStep = index + 1
                self?.executeStep(index + 1, state: state)
            }
        }
    }
}
```

---

## 8. アクセシビリティ設計

### 8.1 accessibilityLabel / accessibilityHint 一覧

| 要素 | Label | Hint |
|------|-------|------|
| Home: Start | "Start learning washoku" | "Choose camera, photo library, or sample" |
| Home: Demo | "Three minute demo" | "Experience all features in a guided tour" |
| Home: 60-sec Tour | "Sixty second tour" | "Quick overview of key features" |
| Home: Sample | "Try a sample dish" | "Shows an example with sushi" |
| Home: Manual | "Choose a dish manually" | "Skip photo recognition and pick from the list" |
| Home: About | "About Washoku Lens" | "Learn about the app and its sources" |
| Home: Accessibility | "Accessibility preview" | "Toggle accessibility simulations" |
| Learn: Photo | "Identified dish: {name}" | — |
| Learn: Confidence | "Confidence: {n} percent, {status}" | — |
| Learn: Why | "Why this guess" | "Shows what the model focused on" |
| Learn: Picker link | "Not sure about this dish" | "Open dish picker to select manually" |
| Learn: Tab | "{type} card" | "Shows {description}" |
| Learn: Keyword | "{keyword}, tap to learn meaning" | "Shows cultural symbolism" |
| Learn: Meter | "Cultural understanding: {n} percent, {msg}" | — |
| Learn: Bite | "Respectful Bite earned" | "You've explored the full cultural depth" |
| Learn: Badge | "Cultural confidence: {badge}" | "{badge explanation}" |
| Learn: Try another | "Try another dish" | "Go back to capture a new photo" |
| Picker: Suggested | "Suggested: {name}, {n} percent" | "Top match from recognition" |
| Picker: Category | "{name}" | "Select this dish to learn about it" |

### 8.2 環境変数対応マトリクス

```swift
// 全 View で参照する環境変数
@Environment(\.accessibilityReduceMotion) var reduceMotion
@Environment(\.accessibilityReduceTransparency) var reduceTransparency
@Environment(\.dynamicTypeSize) var typeSize
@Environment(\.colorScheme) var colorScheme
```

| 環境変数 | 影響 | フォールバック |
|---------|------|-------------|
| `reduceMotion` | `matchedGeometryEffect`, `withAnimation` | クロスフェード |
| `reduceTransparency` | `.ultraThinMaterial`, `.blur` | 不透明背景 |
| `reduceTransparency` | Explainability ヒートマップ | 輪郭ハイライト |
| `dynamicTypeSize` | テキストサイズ | `ScrollView` + `lineLimit(nil)` |

### 8.3 Accessibility Preview（擬似環境切替）

```swift
struct AccessibilityPreviewView: View {
    @EnvironmentObject var state: AppState

    var body: some View {
        VStack(spacing: 16) {
            Toggle("Reduce Transparency", isOn: $state.simulateReduceTransparency)
                .accessibilityLabel("Simulate reduce transparency")
            Toggle("Large Type", isOn: $state.simulateLargeType)
                .accessibilityLabel("Simulate large type")
        }
        .padding()
    }
}

// View Modifier で適用
extension View {
    func applyAccessibilityPreview(_ state: AppState) -> some View {
        self
            .environment(\.dynamicTypeSize,
                state.simulateLargeType ? .accessibility3 : .large)
            // Reduce Transparency は各 View 内で state.simulateReduceTransparency を参照
    }
}
```

---

## 9. アニメーション / トランジション設計

### 9.1 @Namespace 注入パターン

> [!CAUTION]
> **修正 B**: `Namespace()` の static 共有は `@Namespace` の View ライフサイクルに反するため禁止。
> 親 View で `@Namespace` を保持し、`init` で子に渡す（§6.2 ContentView 参照）。

```swift
// CaptureView 内
struct CaptureView: View {
    let namespace: Namespace.ID  // 親から注入
    // ...
    Image(uiImage: selectedImage)
        .matchedGeometryEffect(id: Constants.heroAnimationID, in: namespace)
}

// LearnView 内（§6.2 参照）
Image(uiImage: state.selectedImage!)
    .matchedGeometryEffect(id: Constants.heroAnimationID, in: namespace)
```

### 9.2 Reduce Motion 対応パターン

```swift
func adaptiveAnimation<V: Equatable>(
    _ reduceMotion: Bool,
    value: V
) -> Animation {
    reduceMotion
        ? .easeInOut(duration: 0.15)
        : .spring(response: 0.4, dampingFraction: 0.8)
}
```

---

## 10. モジュール構成（最終版）

```
WashokuLens/
├── App/
│   ├── WashokuLensApp.swift
│   ├── AppState.swift
│   ├── Router.swift
│   └── Constants.swift
├── Data/
│   ├── Models/
│   │   ├── WashokuCategory.swift
│   │   ├── Source.swift
│   │   ├── CulturalConfidence.swift
│   │   └── EmpathyAction.swift
│   ├── DataService.swift
│   └── WashokuData.json
├── ML/
│   ├── ImageClassifier.swift
│   ├── SaliencyEngine.swift
│   └── WashokuClassifier.mlmodel
├── UI/
│   ├── Home/
│   │   ├── HomeView.swift
│   │   ├── StartMenuView.swift       // ▶ Camera / Photo / Sample 3択
│   │   └── AccessibilityPreviewView.swift
│   ├── Capture/
│   │   ├── CaptureView.swift
│   │   └── CameraPreview.swift
│   ├── Learn/
│   │   ├── LearnView.swift
│   │   ├── CardView.swift            // How / Story / Tip
│   │   ├── MeaningPopup.swift
│   │   ├── ExplainabilityView.swift
│   │   ├── RespectfulBiteView.swift
│   │   ├── CulturalBadgeView.swift
│   │   ├── UnidentifiedHeaderView.swift  // ML失敗専用UI
│   │   └── SourceCitationView.swift  // カード内Source表示
│   ├── Picker/
│   │   └── CategoryPickerView.swift
│   ├── Demo/
│   │   ├── DemoCoachView.swift
│   │   ├── DemoController.swift
│   │   ├── AutoplayView.swift
│   │   ├── AutoplayController.swift
│   │   ├── QuickTourView.swift       // ▶ 60-sec Tour
│   │   └── DemoStep.swift            // ▶ 共有型 DemoStep + CoachTarget
│   ├── Common/
│   │   ├── EmpathyMeterView.swift
│   │   ├── ConfidenceGaugeView.swift
│   │   ├── CardTabMenu.swift         // ▶ Dynamic Type Menu fallback
│   │   └── AdaptiveAnimation.swift
│   └── About/
│       └── AboutView.swift
├── UX/
│   ├── HapticsManager.swift
│   └── ViewModifiers.swift
├── Tests/
│   ├── DataServiceTests.swift
│   ├── ImageClassifierTests.swift
│   ├── AppStateTests.swift
│   └── EnglishLintTests.swift
└── Assets.xcassets/
    └── SampleImages/
        ├── sample_sushi.jpg
        ├── sample_matcha.jpg
        ├── sample_low_confidence.jpg
        ├── sample_sashimi.jpg
        ├── sample_ramen.jpg
        ├── sample_tempura.jpg
        ├── sample_soba.jpg
        ├── sample_okonomiyaki.jpg
        └── sample_onigiri.jpg
```

---

## 11. テスト戦略

### 11.1 ユニットテスト

| テスト対象 | テスト内容 |
|-----------|----------|
| `DataService` | JSON デコード成功、バリデーション（8カテゴリ完全性） |
| `AppState` | Empathy 重複防止、confidenceLevel 分岐、reset() |
| `ImageClassifier` | サンプル画像で Top-2 が返る（精度は問わない） |
| `SaliencyEngine` | サンプル画像で nil でない UIImage が返る |
| `English Lint` | JSON + SwiftUI文字列に日本語文字（かな/漢字）がゼロ |

### 11.2 English Lint テスト

```swift
final class EnglishLintTests: XCTestCase {
    let japanesePattern = try! NSRegularExpression(
        pattern: "[ぁ-んァ-ヴ一-龥]"
    )

    func testJSONContainsNoJapanese() throws {
        let url = Bundle.main.url(forResource: "WashokuData", withExtension: "json")!
        let content = try String(contentsOf: url)
        let matches = japanesePattern.matches(
            in: content, range: NSRange(content.startIndex..., in: content)
        )
        XCTAssertEqual(matches.count, 0, "JSON contains Japanese characters")
    }
}
```

### 11.3 UI テスト（手動チェック項目）

- [ ] VoiceOver ON で Learn 画面を 1→9 順で読み上げ
- [ ] Dynamic Type 最大で全カードが ScrollView 内で読める
- [ ] Reduce Motion ON で `matchedGeometryEffect` がフェードに切替
- [ ] Autoplay 60秒で全ステップ自動完走
- [ ] Guided Demo がタップのみで完走（権限ダイアログなし）

---

## 12. 定数管理

```swift
enum Constants {
    // ML
    static let confidenceThreshold: Double = 0.8
    static let topK: Int = 2
    static let inputResolution: Int = 224

    // UI
    static let minTapTarget: CGFloat = 44
    static let cardCornerRadius: CGFloat = 16
    static let heroAnimationID = "dishPhoto"

    // Empathy (▶ 修正 F: 固定スコア)
    static let empathyMaxScore = 5  // 3カード + 2 Symbolism = 全カテゴリ共通

    // Autoplay
    static let autoplayDuration: TimeInterval = 60

    // Size Budget (bytes)
    static let maxMLModelSize = 6 * 1024 * 1024      // 6 MB
    static let maxJSONSize = 512 * 1024               // 0.5 MB
    static let maxSampleImagesSize = 3 * 1024 * 1024  // 3 MB
    static let maxZIPSize = 25 * 1024 * 1024          // 25 MB
}
```

---

## 13. 開発フェーズと実装順序

| Phase | ファイル | 完了条件 |
|-------|---------|---------|
| **1: 骨格** | `AppState`, `Router`, `HomeView`, `StartMenuView`, `LearnView`, `CategoryPickerView`, `CaptureView`, `DataService`, `WashokuData.json`(8カテゴリ), `Constants`, `DemoStep` | 全画面遷移が動作、Sampleで学びに到達、Start 3択動作 |
| **2: ML** | `ImageClassifier`(キャンセル付き), `SaliencyEngine`(CPU二値化), `ExplainabilityView`(免責文付き), `ConfidenceGaugeView`, `UnidentifiedHeaderView` | 写真→Top-2判定→Explainability表示、ML失敗時専用UI |
| **3: コンテンツ** | JSON 全8カテゴリ完成、`CardView`, `MeaningPopup`, `CulturalBadgeView`(全カード対応), `SourceCitationView`, `AboutView` | 全カテゴリでカード表示 + sourceID + Cultural badge全カード |
| **4: ポリッシュ** | `HapticsManager`(クールダウン付き), `EmpathyMeterView`(固定5点), `RespectfulBiteView`, `AdaptiveAnimation`, `matchedGeometryEffect`(親注入) | Haptics 7パターン、Meter→Bite、アニメーション |
| **5: A11y** | VoiceOver sortPriority, `CardTabMenu`(Dynamic Type Menu fallback), `AccessibilityPreviewView`, `ViewModifiers` | VoiceOver 順序固定、全トグル動作、大文字崩れなし |
| **6: Demo & 提出** | `DemoCoachView`, `DemoController`, `AutoplayView`, `AutoplayController`, `QuickTourView`, `EnglishLintTests`, ZIP確認 | Guided/Autoplay/60-sec Tour完走、Lint全パス、≤25MB |

---

> **この設計書は specification.md v3.1 に基づいています。仕様変更時は本文書も同期してください。**

---

## 付録: v1.1 変更履歴

| ID | 種別 | 内容 | 影響範囲 |
|----|------|------|----------|
| **A** | 🔴 致命 | `CIColorThreshold` → CPU pixelBuffer 二値化 | §4.3 SaliencyEngine |
| **B** | 🔴 致命 | `@Namespace` static 共有禁止 → 親 View 注入 | §6.2, §9.1 |
| **C** | 🔴 致命 | `DemoStep` を共有型に抽出、`takeOver()` コンパイル修正 | §7.1, §7.2 |
| **D** | 🔴 致命 | ML推論の Task cancel + requestID 最新反映ガード | §4.2 ImageClassifier |
| **E** | 🟡 評価 | Start → Camera/Photo/Sample 3択メニュー | §2 画面遷移, §6.1 |
| **F** | 🟡 評価 | Empathy Meter 固定5点（カテゴリ不問） | §3 AppState, §12 定数 |
| **G** | 🟡 評価 | `CulturalConfidence` を Story/Tip にも拡張 | §5.1 データモデル |
| **H** | 🟡 評価 | Explainability 免責文固定表示 | §6.2 LearnView |
| **①** | 🟢 磨き | 60-sec Tour（審査員最短導線） | §2, §6.1, §7 |
| **②** | 🟢 磨き | One Sentence Value 固定表示 | §6.2 LearnView |
| **③** | 🟢 磨き | カード内 Source 表示 | §6.1, §10 モジュール |
| -- | 細 | Haptics クールダウン 150ms | §4.4 |
| -- | 細 | ML失敗専用 `UnidentifiedHeaderView` | §6.2 |
| -- | 細 | Dynamic Type 大文字時 `CardTabMenu` fallback | §6.2 |
