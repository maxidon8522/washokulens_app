# Washoku Lens — 仕様書 (Specification Document)

> **Version:** 3.1  
> **Last Updated:** 2026-02-18  
> **Target:** Swift Student Challenge 2026 入賞  
> **Platform:** iOS / iPadOS (Swift Playground App)

---

## 0. コンセプト

**"Eat it right. Feel the story."**

写真1枚から、外国人観光客が和食を「ただ食べる」から「文化を味わう」に変わる体験を提供する。

> [!IMPORTANT]
> このアプリは**完全オフライン・オンデバイス処理**で動作する。外部通信は一切行わない。

> [!CAUTION]
> **言語ポリシー (2026規約準拠): ユーザーに表示する全ての文言は英語のみ。**
> 日本語は固有名詞として英語文中に埋め込む形に限定する（例: "mottainai (mo-tah-ee-nai) means 'what a waste'"）。
> JSONデータに `ja` フィールドは持たない。

### 0.1 Why I built Washoku Lens（30-second origin story）

While living in a multicultural environment in Taiwan, I often shared meals and travel experiences with friends from different countries.
One day in Japan, I noticed something small but heartbreaking happen: a friend was eating a traditional dish incorrectly and quietly said,

> *"It wasn't as good as everyone said it would be."*

After I showed them the proper way to eat it — and explained the reason behind it — their reaction completely changed.
They smiled, said it was delicious, and told me the story behind it made the meal even more memorable.

In that moment, I felt a deep sense of **mottainai**.
Not because the food was bad — but because **the experience was lost** simply due to not knowing how.

Japanese cuisine is not only about flavor.
It is a combination of technique, culture, and the intentions passed down through generations.
When people eat it correctly and understand its background, food becomes more than a meal — **it becomes an experience**.

I realized that searching online doesn't work in real restaurants:
- It takes too long
- It's hard to search properly in English
- It rarely explains *how to eat*, the *cultural meaning*, and the *story* together

**That is why I built Washoku Lens** — a tool that lets people quietly, quickly, and respectfully transform food into cultural experience *in the moment it matters*.

### 0.2 English-first（Judge-friendly & Travel-ready）

Washoku Lens presents all user-facing content in English so that:
- **Judges** can experience the app immediately
- **International travelers** can use it without friction
- **Cultural explanations** remain clear and consistent

Japanese terms appear only as romanized proper nouns with brief pronunciation guides
(e.g., *mottainai — mo-tah-ee-nai*).

## 1. 審査軸マッピング（Judging Criteria Alignment）

> [!TIP]
> Apple は受賞基準として **Innovation / Creativity / Social Impact / Inclusivity** を明示している。
> 以下のマッピングにより、各軸で明確に加点を狙う。

| 審査軸 | Washoku Lens での体現 | 対応セクション |
|-------|---------------------|-------------|
| **Social Impact** | Respectful tourism（mottainai を解消し、食文化への敬意を促進）。Empathy Meter + Respectful Bite で「行動変容」を可視化。Cultural Accuracy Policy で押し付けを回避 | §7.3, §7.5, §18 |
| **Inclusivity** | VoiceOver 完全対応 / Dynamic Type / Reduce Motion / Reduce Transparency / **色依存禁止** / 発音ガイド / **キーボード操作** / **Voice Control** / **片手操作** 対応 | §9 |
| **Creativity** | Meaning Pop-up + Empathy Meter により「知識 → 体験」へ変換。"発見"の仕掛けで押し付けない学び | §7.2, §7.3 |
| **Innovation** | On-device recognition + offline-first + "AI can be wrong" 設計 + Top-2 推定 + **Explainability Overlay（"Why this guess?"）** で AI の判断根拠を可視化 | §11, §7.7 |

> 受賞者紹介で繰り返し強調される「**身近な体験・コミュニティに根ざした動機**」「**意味のある体験設計**」に合致。

---

## 2. 課題と提供価値

### 2.1 解決する課題（Problem）

外国人観光客は和食を楽しんでいるが、**食べ方（所作）・味の順序・背景の意味**を知らず、体験価値の大部分を取りこぼしている。これは "What a waste" ＝ **mottainai**。

### 2.2 提供価値（Value Proposition）

| カテゴリ | 提供内容 | 具体例 |
|---------|---------|--------|
| **How（正しい食べ方）** | 崩れない・失礼にならない・より美味しい食べ方 | "Dip the fish side—the rice absorbs too much soy sauce" |
| **Story（背景）** | 記憶に残る観光体験としての文化的意味 | "Shrimp symbolizes longevity" |
| **Travel Tip（即効ヒント）** | 注文フレーズ・味変・店での作法 | "Ajhen (ah-jen) = flavor twist" |

### 2.3 Restaurant Mode Constraints（実利用環境制約）

Washoku Lens is built specifically for **real restaurant environments**.

| 制約 | 仕様 |
|------|------|
| **片手操作** | 全主要アクションが親指で到達可能 |
| **サイレント** | 音声を一切必要としない（全てのインタラクションが無音で完結） |
| **10秒以内** | サンプル → 結果 → 最初の学びカード表示まで **10 秒以内** |
| **オフライン** | 完全オフライン設計（地下・混雑エリア対応） |
| **Respectful fallback phrase** | Tip カードに常設: *"Could you show me the best way to eat this?"* — 店や地域で作法が異なる場合の丁寧な切り札 |

## 3. ターゲットと利用シーン

### 3.1 ターゲットユーザー

- **日本旅行中の外国人観光客**（UI は英語で完結）
- 店内で**短時間に・静かに・すぐに**知りたい

### 3.2 利用シーン

- 回転寿司・ラーメン店・蕎麦店・抹茶カフェ等
- **通信が弱い環境**（地下・混雑）でも動作必須

---

## 4. 成功条件

### 4.1 体験の成功条件（3分審査で刺す）

| 時間 | 達成すべきこと |
|------|-------------|
| **30秒以内** | このアプリの価値が理解できる |
| **1分以内** | 「写真 → 料理判定 → 3カード」が完了する |
| **2分以内** | **Demo Mode で全機能を体験完了** |
| **任意** | 誤判定でも正しいカードに必ず辿り着ける（体験破壊ゼロ） |

### 4.2 技術の成功条件

- [ ] 完全オフライン（ネット不要）
- [ ] 端末内処理（オンデバイス）で完結
- [ ] **ZIP 25MB 以内**（§4.4 容量バジェットで管理）
- [ ] アクセシビリティが"本気"（VoiceOver / Dynamic Type / 操作導線 / 色依存禁止）
- [ ] **全てのUI/コンテンツが英語のみ**

### 4.3 容量バジェット表（ZIP 25MB 制限）

| アセット | 上限 | 備考 |
|---------|------|------|
| Core ML モデル | ≤ 6 MB | MobileNetV2 ベース、8クラス |
| JSON テキストデータ | ≤ 0.5 MB | 8カテゴリ × 3カード |
| サンプル画像 | ≤ 3 MB | 合計8〜12枚（各カテゴリ1〜2枚） |
| UI アセット（アイコン等） | ≤ 2 MB | SF Symbols 優先で最小化 |
| Swift ソースコード | ≤ 1 MB | — |
| **余白（安全マージン）** | **≥ 12.5 MB** | ZIP圧縮後の余裕 |
| **合計** | **≤ 25 MB** | — |

> [!WARNING]
> 開発の各フェーズ完了時に `zip -r` でサイズを確認すること。Phase 6 で最終チェックを行う。

---

## 5. スコープ定義

### 5.1 料理カテゴリ（固定8種）

| # | ID | Display Name | Emoji | Pronunciation |
|---|-----|-------------|-------|--------------|
| 1 | `sushi` | Sushi | 🍣 | soo-shee |
| 2 | `sashimi` | Sashimi | 🐟 | sah-shee-mee |
| 3 | `ramen` | Ramen | 🍜 | rah-men |
| 4 | `tempura` | Tempura | 🍤 | tem-poo-rah |
| 5 | `soba` | Soba | 🍝 | so-bah |
| 6 | `okonomiyaki` | Okonomiyaki | 🥘 | oh-koh-noh-mee-yah-kee |
| 7 | `matcha` | Matcha | 🍵 | mah-chah |
| 8 | `onigiri` | Onigiri | 🍙 | oh-nee-gee-ree |

> 日本語表示名 (`ja`) は廃止。固有名詞はローマ字表記 + 発音ガイドで英語表現として扱う。

### 5.2 1カテゴリあたりの学習情報（固定3カード）

| カード | 目的 | 必須要素 |
|-------|------|---------|
| **Card A: How to eat** | 所作＋NG理由 | 必ず「Why（理由）」を1つ含む + **sourceID** + **Cultural disclaimer** |
| **Card B: Story** | 文化 / 象徴 / 由来（観光ガイド調） | 必ず「Symbolism（象徴）」を1つ含む + **sourceID** |
| **Card C: Travel tip** | 注文フレーズ / 味変 / 店での作法 | 必ず「フレーズ（英語+ローマ字読み）」or「味変」を1つ含む |

> [!NOTE]
> **Cultural disclaimer**: How カードの末尾には常に "This can vary by restaurant — when in doubt, follow the staff." を表示する（§18 Cultural Accuracy Policy 参照）。

### 5.3 スコープ外

- レストラン検索 / 地図 / SNS共有 / アカウント
- 履歴保存 / ランキング / クラウド同期
- 外部API / 生成AIによるオンライン生成

---

## 6. 画面設計

### 6.1 画面構成

```mermaid
flowchart TD
    A["Home"] --> B["Capture"]
    A --> C["About / Sources"]
    A -->|"Try a sample"| D["Learn"]
    A -->|"3-Minute Demo"| DM["Demo Mode (Guided)"]
    B -->|"Photo selected"| D
    D -->|"Not this dish?"| E["Category Picker (Sheet)"]
    E -->|"Selected"| D
    DM -->|"Auto-guided"| D
```

| # | 画面名 | 主要要素 | 遷移 |
|---|-------|---------|------|
| 1 | **Home** | Start / Try a sample / **3-Minute Demo** / About | → Capture, Learn, Demo, About |
| 2 | **Capture** | Take photo / Choose from library | → Learn |
| 3 | **Learn** | Result header + 3 card tabs (How/Story/Tip) + Empathy Meter + Respectful Bite | → Category Picker |
| 4 | **Category Picker** | 8カテゴリリスト（Sheet）+ **Suggested 表示** | → Learn |
| 5 | **About / Sources** | Privacy / Philosophy / Sourced references | ← Home |

### 6.2 画面詳細

#### 6.2.1 Home

```
┌─────────────────────────────┐
│                             │
│      🍣 WASHOKU Lens        │
│   "Eat it right.            │
│    Feel the story."         │
│                             │
│   ┌───────────────────┐     │
│   │   ▶  Start        │     │  → Capture
│   └───────────────────┘     │
│                             │
│   ┌───────────────────┐     │
│   │  🎬 3-Minute Demo │     │  → Guided Demo
│   └───────────────────┘     │
│                             │
│   ┌───────────────────┐     │
│   │  🎯 Try a sample  │     │  → Learn (Sushi sample)
│   └───────────────────┘     │
│                             │
│   ┌───────────────────┐     │
│   │  🤚 I'll choose   │     │  → Category Picker (ML不使用)
│   │     manually      │     │
│   └───────────────────┘     │
│                             │
│       ⓘ About               │  → About
│                             │
└─────────────────────────────┘
```

- **Start**: Capture 画面に遷移
- **3-Minute Demo**: ガイド付きデモで全機能を体験（§6.6 参照）
- **Try a sample**: Sushi サンプル画像で即座に Learn 表示
- **I'll choose manually**: ML推定をスキップして Category Picker へ（推定不調時の保険）
- **About**: アプリの哲学・出典・プライバシーを表示

#### 6.2.2 Capture

```
┌─────────────────────────────┐
│  ← Back                     │
│                             │
│   ┌─────────────────────┐   │
│   │                     │   │
│   │    Camera Preview   │   │
│   │    or               │   │
│   │    Placeholder      │   │
│   │                     │   │
│   └─────────────────────┘   │
│                             │
│   ┌──────────┐ ┌──────────┐ │
│   │ 📷 Take  │ │ 🖼 Choose│ │
│   └──────────┘ └──────────┘ │
│                             │
│   "I'll choose manually →"  │  → Picker (MLスキップ)
│                             │
└─────────────────────────────┘
```

- **Take**: カメラで撮影（`PhotosUI`）
- **Choose**: フォトライブラリから選択
- **I'll choose manually**: ML推定を使わず手動選択へ
- 画像選択後 → 自動でML推定 → Learn 画面へ遷移

#### 6.2.3 Learn（コア画面）

```
┌─────────────────────────────┐
│  ← Back          🔄 Retry   │
│                             │
│  ┌─────────────────────┐    │
│  │   [Photo]           │    │  ← Matched Geometry Effect
│  │                     │    │
│  │   "Sushi"           │    │
│  │   ○○○○○●●● 82%     │    │  ← Confidence Gauge
│  │   ✅ Confident       │    │  ← 色+文言+アイコン
│  │   [Not this? Pick →]│    │  ← Picker link
│  │   [🔍 Why this guess?]│    │  ← Explainability Overlay
│  └─────────────────────┘    │
│                             │
│  ┌─────┐┌──────┐┌──────┐   │
│  │ How ││Story ││ Tip  │   │  ← Tab switch
│  └─────┘└──────┘└──────┘   │
│                             │
│  ┌─────────────────────┐    │
│  │                     │    │
│  │  Card content       │    │
│  │                     │    │
│  │  [Longevity] ← tap  │    │  ← Meaning Pop-up target
│  │                     │    │
│  └─────────────────────┘    │
│                             │
│  ═══════════════ 80%        │  ← Empathy Meter
│  "Almost there!"            │
│                             │
│  ┌───────────────────┐      │
│  │ 🏅 Respectful Bite│      │  ← 100%到達時のみ表示
│  │ "You're ready to  │      │
│  │  truly taste the   │      │
│  │  culture!"         │      │
│  └───────────────────┘      │
│                             │
│  💡 "Next time: Start       │  ← 行動提案（1行）
│   with light fish…"         │
│                             │
│  ┌───────────────────┐      │
│  │  🔁 Try another   │      │  → Home or Capture
│  └───────────────────┘      │
└─────────────────────────────┘
```

- **Confidence 表示**: 円形ゲージ + パーセンテージ + **文言 + アイコン**（色依存禁止）
  - `≥ 0.8`: ✅ "Confident" (green)
  - `< 0.8`: ⚠️ "Not sure—choose a dish" (yellow, アニメーション付き)
  - 判定不能: ❌ "Couldn't identify" (red, Picker自動表示)
- **"Why this guess?"**: タップで Explainability Overlay を表示（§7.7 参照）
- **Respectful Bite**: Empathy Meter 100% 到達時にバッジ表示（§7.5 参照）
- **行動提案**: 1行の "Next time, try this" メッセージ
- **Cultural disclaimer**: How カード末尾に "This can vary by restaurant" を常表示

#### 6.2.4 Category Picker（Sheet）— Top-2 Suggested 対応

```
┌─────────────────────────────┐
│  ━━━━━ (Drag handle)        │
│                             │
│  "Choose a dish"            │
│                             │
│  ── Suggested ──            │  ← ML Top-2 候補
│  🍣 Sushi        (82%)     │
│  🍤 Tempura      (12%)     │
│                             │
│  ── All dishes ──           │
│  🐟 Sashimi                 │
│  🍜 Ramen                   │
│  🍝 Soba                    │
│  🥘 Okonomiyaki             │
│  🍵 Matcha                  │
│  🍙 Onigiri                 │
│                             │
│  [✕ Close]                  │
└─────────────────────────────┘
```

- **Suggested セクション**: ML推定の Top-2 候補を confidence 付きで上部表示
- **All dishes**: 残りのカテゴリをアルファベット順で表示
- `.sheet` + ドラッグハンドル + 明示的「Close」ボタン

#### 6.2.5 About / Sources — sourceID 対応

```
┌─────────────────────────────┐
│  ← Back                     │
│                             │
│  ## About Washoku Lens      │
│                             │
│  Philosophy:                │
│  "AI can be wrong—but       │
│   learning should never     │
│   stop."                    │
│                             │
│  ## Privacy                 │
│  🔒 No data is uploaded.    │
│  All processing is on your  │
│  device.                    │
│                             │
│  ## Sources                 │
│  [1] "The Story of Sushi"   │  ← sourceID で紐づけ
│      - Corson, T. (2008)    │
│  [2] "Japanese Tea Culture" │
│      - Okakura, K. (1906)   │
│  ...                        │
│                             │
└─────────────────────────────┘
```

- **sourceID 紐づけ**: JSON の `story.symbolisms[].sourceID` → About の出典リストと対応
- 「どの文章がどの出典に基づくか」が追跡可能

---

## 7. UXポリッシュ仕様（"魔法"ポイント）

### 7.1 A. Seamless Transition（シームレス遷移）

| 項目 | 仕様 |
|------|------|
| **技術** | SwiftUI `matchedGeometryEffect` |
| **動作** | Capture で選んだ写真 → Learn 上部のカードヘッダーに「吸い込まれる」ように遷移 |
| **目的** | 体験がぶつ切りにならず「Appleらしい滑らかさ」を実現 |
| **注意** | `@Namespace` を使い、Capture 画面と Learn 画面間で共有 |
| **Reduce Motion** | `accessibilityReduceMotion` ON → フェードに切替 |

### 7.2 B. Meaning Pop-up（意味の視覚化）

| 項目 | 仕様 |
|------|------|
| **対象** | Story カード内のキーワード（例: Longevity, Prosperity, Gratitude） |
| **表示方法** | キーワードを下線 + **ボールドウェイト**で強調（色だけに依存しない）。タップでポップアップ |
| **ポップアップ内容** | emoji + 1文 + 発音ガイド（例: 🦐 "Ebi (eh-bee) — Shrimp symbolizes longevity in Japanese culture"） |
| **データソース** | `categories[].cards.story.symbolisms[]` から取得 |
| **最低実装** | Sushi, Matcha の2カテゴリ |
| **挙動** | 押し付けず「発見」として体験を作る。タップしなくてもストーリーは読める |

### 7.3 C. Empathy Meter（体験の深さゲージ）

| 項目 | 仕様 |
|------|------|
| **表示位置** | Learn 画面下部 |
| **ゲージ進行条件** | 各アクションで +1 ポイント |
| **加点対象** | How カードを開く (+1) / Story カードを開く (+1) / Tip カードを開く (+1) / Meaning Pop-up を見る (+1 per popup) |
| **最大値** | カテゴリごとに動的（3 + symbolisms 数） |
| **メッセージ** | 0-30%: "Just eating" / 30-70%: "Getting curious" / 70-99%: "Almost there!" / **100%: "Tasting the culture!"** |
| **リセット** | カテゴリ変更時にリセット |
| **アクセシビリティ** | ゲージ色 + パーセンテージテキスト + VoiceOver読み上げ（色依存禁止） |

### 7.4 D. Confidence UI（信頼度表示）— 色依存禁止

| 項目 | 仕様 |
|------|------|
| **表示** | 円形ゲージ + パーセンテージ + **文言 + アイコン** |
| **≥ 0.8** | ✅ "Confident" + 緑ゲージ |
| **< 0.8** | ⚠️ "Not sure—choose a dish" + 黄ゲージ + Picker アニメーション誘導 |
| **判定不能** | ❌ "Couldn't identify" + 赤ゲージ + Picker 自動表示 |
| **色依存禁止** | 全状態が **色 + 文言 + アイコン** の3要素で区別可能 |
| **哲学** | 誤判定 = 体験破壊をゼロにする設計 |

### 7.5 E. Respectful Bite（行動変容の到達点）— Social Impact の締め

| 項目 | 仕様 |
|------|------|
| **トリガー** | Empathy Meter が 100% に到達 |
| **表示** | 🏅 バッジ + "You earned a Respectful Bite!" メッセージ |
| **行動提案** | カテゴリに応じた1行アドバイス（例: Sushi → "Next time: Start with light fish, end with rich tuna"） |
| **Haptic** | `notificationOccurred(.success)` |
| **保存** | 不要（セッション内のみ） |
| **目的** | 審査の3分体験で**感情のピーク**を作る。「学んだ→変われる」を可視化 |

### 7.6 F. 3-Minute Demo Mode — Dual Route（Guided + Autoplay）⚠️ Permissionless 保証

> [!CAUTION]
> **Permissionless Demo Guarantee**: 審査環境でカメラ/写真権限が許可されない可能性がある。
> Demo Mode は権限ダイアログを一切出さない導線にすること。詳細は §19 参照。

#### 7.6.1 Guided Demo（ユーザー操作型）

| 項目 | 仕様 |
|------|------|
| **起動** | Home の "3-Minute Demo" ボタン |
| **方式** | 各画面にコーチマーク（吹き出し）を表示し、操作を誘導 |
| **自動 vs 手動** | ユーザー操作が必要だが、次の操作を吹き出しで明示する（半自動） |
| **成功条件** | **2分以内に完走可能** |
| **⚠️ 権限ゼロ保証** | **カメラ/フォトライブラリ権限を一切要求しない**。全て Assets 同梱のサンプル画像で動作 |
| **低confidence再現** | サンプル画像セットに「意図的に低confidence」の画像を含め、誤判定デモも権限不要で100%再現 |

**Guided Demo 台本（3分体験ストーリーボード）：**

| 時間 | 画面 | 操作 | 体験ポイント |
|------|------|------|-----------|
| 0:00 | Home | "3-Minute Demo" タップ | コーチマーク開始 |
| 0:10 | Learn (Sushi) | Story カード → "Longevity" タップ | **Meaning Pop-up** 体験 |
| 0:25 | Learn (Sushi) | "Why this guess?" タップ | **Explainability Overlay** 体験 |
| 0:35 | Learn (Sushi) | How カード → Cultural disclaimer 確認 | **Cultural Accuracy** 表示 |
| 0:45 | Learn (Sushi) | Tip 切替 | **Haptics** + フレーズ確認 |
| 0:55 | Learn (Sushi) | Empathy Meter が進行 | **Meter 可視化** |
| 1:05 | Learn (Sushi) | Meter 100% → Respectful Bite 表示 | **🏅 感情のピーク** |
| 1:20 | Learn | 低confidence サンプル画像に切替 | — |
| 1:25 | Learn (低confidence) | ⚠️ "Not sure" 表示 → Picker 誘導 | **誤判定デモ（サンプル画像で再現）** |
| 1:35 | Picker | Suggested セクション確認 → Matcha 選択 | **Top-2 Suggested + "AI can be wrong"** |
| 1:50 | Learn (Matcha) | Story → Meaning Pop-up | 2つ目のカテゴリ体験 |
| 2:10 | — | デモ完了メッセージ | "Now try it with your own dish!" |

#### 7.6.2 Autoplay Demo（60秒・操作不要）

> [!IMPORTANT]
> **審査員がタップしなくても完全な体験アークを60秒で自動再生する。**
> Goal: Meaning → Explainability → Respectful Eating → "AI can be wrong" recovery を操作ゼロで見せる。

| 項目 | 仕様 |
|------|------|
| **起動** | Home の Demo ボタン内サブ選択、または Guided Demo 開始画面で "▶ Watch autoplay" |
| **操作** | **一切のタップ不要**（60秒で自動完走） |
| **権限** | カメラ/フォト権限なし（サンプル画像のみ） |
| **中断** | フッターに "Tap to take over anytime" — タップで Guided モードに切替可能 |

**Autoplay シーケンス（60秒）：**

| # | 自動アクション | 加点ポイント |
|---|--------------|------------|
| 1 | サンプル画像 Sushi をロード | — |
| 2 | Story タブを自動オープン | — |
| 3 | Symbolism キーワードをハイライト → **Meaning Pop-up 自動表示** | Creativity |
| 4 | **"Why this guess?" → Explainability Overlay 自動表示** | Innovation |
| 5 | How タブに切替 → Respectful eating ステップ + Cultural disclaimer 表示 | Social Impact |
| 6 | Tip タブに切替 → Travel phrase + Haptic フィードバック | UX Polish |
| 7 | **Empathy Meter 完了 → "Tasting the culture!" メッセージ** | Creativity |
| 8 | 低confidence サンプル画像に切替（Onigiri ≈ Sushi roll 境界ケース） | — |
| 9 | Confidence 低下 → ⚠️ "Not sure — choose a dish" 強調表示 | "AI can be wrong" |
| 10 | **Category Picker 自動オープン → Sushi / Onigiri Suggested** | Innovation |
| 11 | Matcha を自動選択（2つ目の学習例） | — |
| 12 | もう1つの Meaning Pop-up を表示 | — |
| 13 | デモ完了メッセージ | — |

> フッター常時表示: **"Tap to take over anytime"**

> [!TIP]
> Autoplay は「審査員がアプリを触る時間すらない最悪ケース」への保険。60秒で全ての加点ポイントを見せきる。

### 7.7 G. Explainability Overlay（"Why this guess?" — AI判断根拠の可視化）

| 項目 | 仕様 |
|------|------|
| **起動** | Learn 画面の結果ヘッダーにある "🔍 Why this guess?" ボタンをタップ |
| **表示** | 写真の上にサリエンシー/注目領域のオーバーレイ（ヒートマップ風）を表示 |
| **技術** | Vision Framework の `VNGenerateAttentionBasedSaliencyImageRequest` を使用（モデル追加不要） |
| **説明文** | "This is what the model focused on. If it looks off, choose manually." を同時表示 |
| **Reduce Transparency 対応** | ON 時はヒートマップの代わりに単純な輪郭ハイライトにフォールバック |
| **Haptic** | `UIImpactFeedbackGenerator(style: .light).impactOccurred()` |
| **目的** | "AI can be wrong" を**思想から体験に変換**。Innovation + Technical accomplishment の加点 |
| **容量影響** | Vision Framework 標準機能のため、モデル追加なし。**容量バジェットを崩さない** |

---

## 8. Haptics 仕様

| イベント | Haptic | API |
|---------|--------|-----|
| 料理判定成功 | 成功 | `UINotificationFeedbackGenerator().notificationOccurred(.success)` |
| カード切替 (How/Story/Tip) | 選択 | `UISelectionFeedbackGenerator().selectionChanged()` |
| 推定失敗 / 画像なし | エラー | `UINotificationFeedbackGenerator().notificationOccurred(.error)` |
| Meaning Pop-up 表示 | 軽いインパクト | `UIImpactFeedbackGenerator(style: .light).impactOccurred()` |
| Explainability Overlay 表示 | 軽いインパクト | `UIImpactFeedbackGenerator(style: .light).impactOccurred()` |
| Empathy Meter 区間達成 | 成功 | `UINotificationFeedbackGenerator().notificationOccurred(.success)` |
| Respectful Bite 表示 | 重いインパクト | `UIImpactFeedbackGenerator(style: .heavy).impactOccurred()` |

---

## 9. アクセシビリティ仕様（Inclusivity の本気）

> [!IMPORTANT]
> "やってる感"ではなく**"配慮の設計思想"**を見せる。色・音・動きの全てに代替表現を用意する。

### 9.1 設計思想（Design Philosophy）

| 原則 | 実装 |
|------|------|
| **色依存禁止** | 全状態を **色 + 文言 + アイコン** の3要素で表現。Confidence (✅⚠️❌) / Empathy Meter (テキスト%) |
| **Reduce Transparency** | `@Environment(\.accessibilityReduceTransparency)` に対応。ガラス表現・ブラーを無効化。Explainability ヒートマップ→輪郭ハイライトにフォールバック |
| **Reduce Motion** | `@Environment(\.accessibilityReduceMotion)` に対応。アニメーション → フェード |
| **発音ガイド** | 日本語固有名詞にローマ字発音表記を付与（例: "matcha (mah-chah)"） |
| **タップ領域** | 全インタラクティブ要素は 44pt × 44pt 以上 |
| **キーボード操作** | iPad 外付けキーボードでタブ移動可能（`.focusable()` + `accessibilityFocused`） |
| **Voice Control** | 主要ボタンに `accessibilityLabel` があるため Voice Control で音声指示可能 |
| **片手操作** | Learn 下部の主要CTA（Try another / Picker）を親指領域に寄せる（大画面での到達性） |

### 9.2 VoiceOver

| 画面 / 要素 | accessibilityLabel | accessibilityHint |
|-------------|-------------------|-------------------|
| Home: Start | "Start learning washoku" | "Opens camera to identify a dish" |
| Home: Demo | "Three minute demo" | "Experience all features in a guided tour" |
| Home: Try a sample | "Try a sample dish" | "Shows an example with sushi" |
| Home: I'll choose manually | "Choose a dish manually" | "Skip photo recognition and pick from the list" |
| Home: About | "About Washoku Lens" | "Learn about the app and its sources" |
| Capture: Take | "Take a photo" | "Opens camera to capture your dish" |
| Capture: Choose | "Choose from library" | "Select a photo from your library" |
| Learn: Photo | "Identified dish: {dishName}" | — |
| Learn: Confidence | "Confidence: {value} percent, {status}" | — |
| Learn: Picker link | "Not sure about this dish" | "Open dish picker to select manually" |
| Learn: Card Tab | "{cardType} card" | "Shows {description}" |
| Learn: Meaning keyword | "{keyword}, tap to learn meaning" | "Shows cultural symbolism" |
| Learn: Why this guess | "Why this guess" | "Shows what the model focused on" |
| Learn: Empathy Meter | "Cultural understanding: {percent} percent, {message}" | — |
| Learn: Respectful Bite | "Respectful Bite earned" | "You've explored the full cultural depth" |
| Learn: Try another | "Try another dish" | "Go back to capture a new photo" |
| Picker: Suggested | "Suggested: {dishName}, {confidence} percent" | "Top match from recognition" |
| Picker: Category | "{dishName}" | "Select this dish to learn about it" |

### 9.3 VoiceOver 読み上げ順（Learn 画面）

```
1. Identified dish name + confidence status
2. "Why this guess?" button
3. "Not sure" link (confidence低時)
4. Card tabs (How / Story / Tip)
5. Card content + Cultural disclaimer (Howカード末尾)
6. Meaning Pop-up keywords (Story内)
7. Empathy Meter
8. Respectful Bite (100%時)
9. Try another button
```

> `accessibilityElement` の `sortPriority` で順序を制御。

### 9.4 Dynamic Type

| ルール | 実装方法 |
|-------|---------|
| 最大フォントサイズでもレイアウトが崩れない | 全カードを `ScrollView` 内に配置 |
| テキストの折り返し・余白を確保 | `lineLimit(nil)` + 適切な `padding` |
| 画像サイズは固定しすぎない | `frame(maxHeight:)` + `scaledToFit()` |
| ロングテキストの読みやすさ | `minimumScaleFactor` は使わず、折り返し優先 |

### 9.5 操作導線

| ルール | 実装 |
|-------|------|
| Try a sample / Try another が常に迷わず押せる | 画面下部に固定配置、44pt 以上のタップ領域 |
| Picker は Sheet で簡単に戻れる | `.sheet` + ドラッグハンドル + 明示的「Close」ボタン |
| I'll choose manually が常にアクセス可能 | Home + Capture の両方に配置 |
| **Meaning Pop-up の代替導線** | タップだけでなく**長押し / キーボード Enter** でも開ける |
| **片手操作最適化** | Learn 下部の主要CTAを親指領域に配置（大画面での到達性） |

### 9.6 Accessibility Preview（審査员向けアクセシビリティ 即時体験）

> [!TIP]
> 審査員が端末のシステム設定を変更せずに **Inclusivity を即座に体験できる**。
> "Accessibility is demonstrated as a design philosophy — not just a compliance checklist."

| 項目 | 仕様 |
|------|------|
| **配置** | Home 画面または Settings アイコンからアクセス |
| **Reduce Transparency シミュレーション** | トグル ON → ガラス/ブラー効果が即座に無効化、Explainability が輪郭ハイライトに切替 |
| **Large Type シミュレーション** | トグル ON → Dynamic Type 最大サイズでのレイアウトを即座に確認 |
| **目的** | 端末設定を変えずに **設計思想としてのアクセシビリティ** を審査員に見せる |

---

## 10. データ仕様（JSON）— 英語のみ + sourceID 対応

### 10.1 言語ポリシー

| ルール | 説明 |
|-------|------|
| **全テキストは英語** | `ja` フィールドは持たない |
| **日本語固有名詞** | 英文中に埋め込み + 発音ガイド（例: "gari (gah-ree), pickled ginger"） |
| **フレーズ（Tip内）** | 英語 + ローマ字読み + 意味（例: `"Omakase (oh-mah-kah-seh) — Chef's choice"`） |

### 10.2 データモデル

```json
{
  "sources": [
    {
      "id": "src_01",
      "citation": "Corson, T. (2008). The Story of Sushi. Harper Perennial.",
      "type": "book"
    },
    {
      "id": "src_02",
      "citation": "Okakura, K. (1906). The Book of Tea. Fox Duffield & Company.",
      "type": "book"
    }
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
          "steps": [
            {
              "instruction": "Pick up the sushi with your fingers or chopsticks.",
              "why": "Using fingers is traditional and gives you better control."
            },
            {
              "instruction": "Dip the fish side (not the rice) into soy sauce.",
              "why": "The rice absorbs too much soy sauce and will fall apart."
            },
            {
              "instruction": "Eat it in one bite.",
              "why": "Biting it in half causes it to crumble and changes the intended flavor balance."
            }
          ],
          "doNot": "Don't mix wasabi (wah-sah-bee) into soy sauce—place it directly on the fish if desired."
        },
        "story": {
          "title": "The Story of Sushi",
          "body": "Sushi originated as a preservation method called narezushi (nah-reh-zoo-shee)...",
          "symbolisms": [
            {
              "keyword": "Prosperity",
              "emoji": "🎏",
              "meaning": "Tai (tah-ee, sea bream) is served at celebrations as a symbol of 'medetai' (meh-deh-tah-ee) — auspicious.",
              "sourceID": "src_01"
            },
            {
              "keyword": "Longevity",
              "emoji": "🦐",
              "meaning": "Ebi (eh-bee, shrimp) — its curved shape resembles an elderly person's back, symbolizing a long life.",
              "sourceID": "src_01"
            }
          ]
        },
        "tip": {
          "title": "Travel Tips for Sushi",
          "orderingTip": "Start with light-flavored fish (white), then move to rich (fatty tuna).",
          "flavorTwist": "Ask for 'gari' (gah-ree, pickled ginger) to cleanse your palate between pieces.",
          "phrases": [
            {
              "phrase": "Omakase (oh-mah-kah-seh)",
              "meaning": "Chef's choice — let the chef decide the best course for you."
            },
            {
              "phrase": "Okonomi (oh-koh-noh-mee)",
              "meaning": "Your choice — order individual pieces as you like."
            },
            {
              "phrase": "Wasabi-nuki (wah-sah-bee noo-kee)",
              "meaning": "No wasabi, please."
            }
          ],
          "nextTimeTip": "Start with light white fish and end with rich tuna for the best flavor journey."
        }
      }
    }
  ]
}
```

### 10.3 Swift データモデル

```swift
// MARK: - Source (出典追跡)
struct Source: Codable, Identifiable {
    let id: String          // "src_01"
    let citation: String    // 書籍名・著者等
    let type: String        // "book", "article", "web"
}

// MARK: - Category
struct WashokuCategory: Codable, Identifiable {
    let id: String              // MLラベルと一致（例: "sushi"）
    let displayName: String     // 英語表示名
    let pronunciation: String   // 発音ガイド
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
    let culturalDisclaimer: String  // §18 Cultural Accuracy Policy
    let sourceID: String            // About/Sources と紐づけ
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
    let symbolisms: [Symbolism]
}

struct Symbolism: Codable {
    let keyword: String
    let emoji: String
    let meaning: String
    let sourceID: String    // About/Sources と紐づけ
}

// MARK: - Tip Card
struct TipCard: Codable {
    let title: String
    let orderingTip: String
    let flavorTwist: String
    let phrases: [Phrase]
    let nextTimeTip: String // Respectful Bite 時の行動提案
}

struct Phrase: Codable {
    let phrase: String      // ローマ字読み付き（例: "Omakase (oh-mah-kah-seh)"）
    let meaning: String     // 英語での意味
}

// MARK: - Root
struct WashokuData: Codable {
    let sources: [Source]
    let categories: [WashokuCategory]
}
```

### 10.4 コンテンツ品質ルール

| カード | 必須要素 | チェック方法 |
|-------|---------|-----------|
| How | 全ステップに `why` が存在 | `steps.allSatisfy { !$0.why.isEmpty }` |
| Story | `symbolisms` が1件以上 + 全て `sourceID` あり | `symbolisms.allSatisfy { !$0.sourceID.isEmpty }` |
| Tip | `phrases` 1件以上 OR `flavorTwist` 非空 | 条件チェック |
| Tip | `nextTimeTip` が非空 | Respectful Bite 用 |
| 全体 | **日本語テキストが含まれていない** | 正規表現チェック `[ぁ-ん ァ-ヴ 一-龥]` でゼロ件 |

---

## 11. 機械学習・推定仕様 — Top-2 対応

### 11.1 アーキテクチャ

| 項目 | 仕様 |
|------|------|
| **フレームワーク** | Vision + Core ML |
| **方式** | 画像分類 (Image Classification) |
| **クラス数** | 8 固定（§5.1 と一致） |
| **バックボーン** | MobileNetV2 ベース（軽量） |
| **入力解像度** | 224 × 224 |
| **出力** | **Top-2**: `[(label: String, confidence: Double)]` |

### 11.2 推定フロー

```mermaid
flowchart TD
    A["User selects image"] --> B["UIImage → CIImage"]
    B --> C["VNClassificationRequest"]
    C --> D{"Results?"}
    D -->|"Yes"| E["Store Top-2 predictions"]
    D -->|"No"| F["'Couldn't identify'\n❌ + Picker auto-open"]
    E --> G{"Top-1 confidence ≥ 0.8?"}
    G -->|"Yes"| H["Show result\n✅ Confident\n(Haptic: success)"]
    G -->|"No"| I["Show result\n⚠️ Not sure\n+ Picker emphasis\n(Haptic: error)"]
    H --> J["Picker shows Top-2\nas 'Suggested'"]
    I --> J
```

### 11.3 失敗設計

| 状態 | アイコン + 文言 | 動作 |
|------|---------------|------|
| 推定ラベルなし | ❌ "Couldn't identify this dish" | Picker を自動表示 |
| confidence < 0.8 | ⚠️ "Not sure—choose a dish" | Picker 誘導をアニメーション付きで強調 |
| confidence ≥ 0.8 | ✅ "Confident" | Picker リンクは控えめに配置 |

### 11.4 Top-2 Suggested Picker

- 推定結果の上位2件を保持
- Category Picker の上部に "Suggested" セクションとして confidence 付きで表示
- 残りカテゴリは "All dishes" セクションにアルファベット順で配置
- **オフライン・軽量のまま「体験が賢く見える」**

### 11.5 "推定しないモード"（審査環境の保険）

| 項目 | 仕様 |
|------|------|
| **起動** | Home の "I'll choose manually" ボタン / Capture 画面の "I'll choose manually" リンク |
| **動作** | ML推定をスキップし、即座に Category Picker を表示 |
| **目的** | モデルが不調でも体験が壊れない保険。"AI can be wrong" 哲学とも一致 |
| **Picker表示** | Suggested セクションなし、全カテゴリをフラットに表示 |

> [!IMPORTANT]
> **「AIが間違えることはある」を前提に、学びの機会を奪わない設計。** About / Essay に明記する。

### 11.6 モデル軽量化方針

- クラス数は増やさない（8固定）
- 入力解像度を 224×224 に抑える
- MobileNetV2 系の軽量バックボーンを採用
- **モデルファイルサイズ目標**: ≤ 6MB（容量バジェット準拠）
- サンプル画像は少数（各カテゴリ1〜2枚、合計 ≤ 3MB）

---

## 12. 状態管理アーキテクチャ

### 12.1 AppState

```swift
@MainActor
final class AppState: ObservableObject {
    // --- Image & ML ---
    @Published var selectedImage: UIImage? = nil
    @Published var topPredictions: [(label: String, confidence: Double)] = []  // Top-2
    
    // --- User Override ---
    @Published var chosenCategoryID: String? = nil
    
    // --- Data ---
    @Published var db: WashokuData? = nil
    
    // --- Empathy Meter ---
    @Published var empathyScore: Int = 0
    @Published var respectfulBiteEarned: Bool = false
    
    // --- Demo Mode ---
    @Published var isDemoMode: Bool = false
    
    // --- Derived ---
    var predictedCategoryID: String? {
        topPredictions.first?.label
    }
    
    var confidence: Double {
        topPredictions.first?.confidence ?? 0.0
    }
    
    var activeCategoryID: String? {
        chosenCategoryID ?? predictedCategoryID
    }
    
    var activeCategory: WashokuCategory? {
        guard let id = activeCategoryID else { return nil }
        return db?.categories.first { $0.id == id }
    }
    
    // --- Actions ---
    func reset() {
        selectedImage = nil
        topPredictions = []
        chosenCategoryID = nil
        empathyScore = 0
        respectfulBiteEarned = false
        isDemoMode = false
    }
    
    func incrementEmpathy(maxScore: Int) {
        empathyScore += 1
        if empathyScore >= maxScore {
            respectfulBiteEarned = true
        }
    }
}
```

### 12.2 表示カテゴリ優先ロジック

```
activeCategoryID = chosenCategoryID ?? topPredictions.first?.label
```

---

## 13. モジュール構成

```
WashokuLens/
├── App/
│   ├── WashokuLensApp.swift         // Entry point
│   ├── AppState.swift               // @ObservableObject
│   └── Constants.swift              // 閾値・定数
├── Data/
│   ├── Models/
│   │   ├── WashokuCategory.swift    // Codable モデル群
│   │   ├── Source.swift             // 出典モデル
│   │   └── WashokuData.json         // 8カテゴリ × 3カード + Sources
│   └── DataService.swift            // JSON デコード
├── ML/
│   ├── ImageClassifier.swift        // Vision + Core ML (Top-2 対応)
│   └── WashokuClassifier.mlmodel    // Core ML モデル (≤ 6MB)
├── UI/
│   ├── Home/
│   │   └── HomeView.swift           // Start / Demo / Sample / Manual / About
│   ├── Capture/
│   │   ├── CaptureView.swift
│   │   └── CameraPreview.swift
│   ├── Learn/
│   │   ├── LearnView.swift          // コア画面
│   │   ├── CardView.swift           // How / Story / Tip
│   │   ├── MeaningPopup.swift       // キーワード説明
│   │   ├── ExplainabilityView.swift  // "Why this guess?" オーバーレイ
│   │   └── RespectfulBiteView.swift // 🏅 到達バッジ
│   ├── Picker/
│   │   └── CategoryPickerView.swift // Suggested + All dishes
│   ├── Demo/
│   │   └── DemoCoachView.swift      // コーチマーク吹き出し
│   ├── Common/
│   │   ├── EmpathyMeterView.swift
│   │   └── ConfidenceGaugeView.swift
│   └── About/
│       └── AboutView.swift          // Sources (sourceID対応)
├── UX/
│   ├── HapticsManager.swift
│   └── TransitionHelpers.swift
└── Assets.xcassets/
    └── SampleImages/                // ≤ 3MB
```

---

## 14. 非機能要件

### 14.1 パフォーマンス

| 指標 | 目標 |
|------|------|
| 画像選択 → 結果表示 | 体感 **5秒以内** |
| UI操作 | 常に **60fps** |
| 重い処理 | `Task { }` で非同期化 |
| Demo Mode 完走 | **2分以内** |

### 14.2 プライバシー

| ルール | 実装 |
|-------|------|
| 写真は端末外へ送信しない | ネットワーク通信のコード自体が存在しない |
| トラッキング・ログ送信なし | Analytics SDK 不使用 |
| About に明記 | "**No data is uploaded.** All processing happens on your device." |

### 14.3 オフライン保証

| 項目 | 方法 |
|------|------|
| 料理説明データ | `WashokuData.json` をバンドル同梱 |
| サンプル画像 | `Assets.xcassets` に同梱 |
| MLモデル | `.mlmodel` をバンドル同梱 |
| 外部リンク | 体験導線には配置しない（About の参考URLのみ許容） |

### 14.4 サイズ確認手順

> [!WARNING]
> 各 Phase 完了時に以下を実行してサイズを確認すること。

```bash
# プロジェクトディレクトリで実行
zip -r WashokuLens_check.zip WashokuLens/ -x "*.DS_Store" "*/.*"
ls -lh WashokuLens_check.zip
# → 25MB 以下であることを確認
rm WashokuLens_check.zip
```

---

## 15. 受け入れ基準（Acceptance Criteria）

### 15.1 機能

- [ ] サンプル導線で **1分以内** に学び画面へ到達できる
- [ ] **Demo Mode で2分以内** に全機能を体験できる
- [ ] **Demo Mode がカメラ/フォト権限なしで完走** できる（Permissionless）
- [ ] **Autoplay Demo が 60秒以内にタップなしで完全再生** される
- [ ] **8カテゴリすべて** に3カード (How / Story / Tip) が存在する
- [ ] 推定が外れても **Picker で必ず** 解説に到達できる
- [ ] **"I'll choose manually" で ML をスキップ** して学習に到達できる
- [ ] Meaning Pop-up が **最低2カテゴリ** (Sushi, Matcha) に実装されている
- [ ] Empathy Meter がカード閲覧・Pop-up 操作で進行する
- [ ] **Respectful Bite** が Meter 100% 到達時に表示される
- [ ] Picker に **Suggested セクション**（Top-2）が表示される
- [ ] **Explainability Overlay** が "Why this guess?" タップで表示される
- [ ] **How カード末尾に Cultural disclaimer** が表示される
- [ ] **How カードに Cultural Confidence Badge** (Common/Varies/Ask staff) が表示される
- [ ] サンプル → 結果 → 最初の学びカードまで **10秒以内**（Restaurant Mode）

### 15.2 言語・コンテンツ

- [ ] **UI / コンテンツに日本語表示が一切ない**
- [ ] **アプリ全体の英語 Lint パス**（§20 参照: SwiftUI文字列 + accessibilityLabel/hint + Demoコーチ文言 + JSON 全てをスキャン）
- [ ] 日本語固有名詞には **発音ガイド** が付いている
- [ ] Story の symbolisms に **sourceID** が紐づいている
- [ ] **How カードにも sourceID** が紐づいている
- [ ] About/Sources に出典リストが表示されている

### 15.3 アクセシビリティ

- [ ] VoiceOver で **全主要ボタンが操作** できる
- [ ] **VoiceOver 読み上げ順** が Learn 画面で固定されている
- [ ] Dynamic Type 最大でも主要UIが読める
- [ ] Reduce Motion ON 時にアニメーションがフェードに切り替わる
- [ ] **Reduce Transparency ON 時にブラー/ガラス・ヒートマップが無効化** される
- [ ] **Confidence 状態が色+文言+アイコンの3要素** で表現されている
- [ ] **キーボードタブ移動** で主要UIを操作できる
- [ ] **Meaning Pop-up が長押し / キーボード Enter** でも開ける
- [ ] **Accessibility Preview トグル** でUIが目に見えて変化する

### 15.4 非機能

- [ ] ネットなしで全機能が動作する
- [ ] **ZIP サイズが 25MB 以下**
- [ ] About / Sources が存在し、プライバシーポリシーが記載されている
- [ ] 画像選択から結果表示まで 5秒以内

### 15.5 UXポリッシュ

- [ ] Capture → Learn の遷移が `matchedGeometryEffect` でスムーズ
- [ ] Confidence 低時に Picker 誘導が視覚的に強調される
- [ ] Haptics が **7パターン** で動作する（Explainability含む）
- [ ] Respectful Bite の行動提案が表示される

### 15.6 提出物

- [ ] **Written Responses (4項目)** が仕様通りに記述されている（§17 参照）
- [ ] How カードに Cultural disclaimer が全カテゴリで表示される（§18 参照）

---

## 16. 開発優先順位

| フェーズ | タスク | 理由 | サイズチェック |
|---------|--------|------|-------------|
| **Phase 1: 骨格** | Home / Capture / Learn / Picker + JSON + Manual Mode | 審査官がフローを体験できる | ✅ |
| **Phase 2: ML** | Core ML 統合 + Top-2 + 失敗ハンドリング + Explainability Overlay | コア機能が動作する | ✅ |
| **Phase 3: コンテンツ** | 8カテゴリ × 3カード JSON + sourceID + 発音ガイド + Cultural disclaimer | 全カテゴリで学びが提供される | ✅ |
| **Phase 4: ポリッシュ** | Matched Geometry / Haptics / Empathy Meter / Meaning Pop-up / Respectful Bite | 入賞レベルのUX品質 | ✅ |
| **Phase 5: アクセシビリティ** | VoiceOver / Dynamic Type / Reduce Motion / Reduce Transparency / 色依存排除 / キーボード / 片手 | 加点の最大化 | ✅ |
| **Phase 6: Demo & 提出** | 3-Minute Demo Mode (Permissionless) / About / Written Responses / 英語 Lint / **ZIP サイズ最終確認** | 提出品質の担保 | ✅ **最終** |

---

## 付録A: コンテンツデータ対応表（英語のみ）

| カテゴリ | Symbolism 例 | Ordering Tip 例 | Phrase 例 (ローマ字+英語) |
|---------|-------------|----------------|-------------------------|
| Sushi | 🦐 Longevity, 🎏 Prosperity | Light → Rich | "Omakase (oh-mah-kah-seh) — Chef's choice" |
| Sashimi | 🐟 Freshness, 🏔 Purity | White → Red | "Otsukuri (oh-tsoo-koo-ree) — Arranged sashimi platter" |
| Ramen | 🍜 Comfort, 🔥 Craftsmanship | — | "Kaedama (kah-eh-dah-mah) — Extra noodles, please" |
| Tempura | 🌸 Seasonal beauty | Light → Heavy | "Tentsuyu (ten-tsoo-yoo) — Dipping sauce for tempura" |
| Soba | 🧵 Longevity (long noodles) | Cold → Hot | "Mori soba (moh-ree so-bah) — Cold soba on a bamboo tray" |
| Okonomiyaki | 🤝 Community, 📐 Patience | — | "Jibun de yaitemo ii? (jee-boon deh yah-ee-teh-mo ee) — Can I grill it myself?" |
| Matcha | 🍃 Harmony (Wa), ☯️ Mindfulness | — | "Otemae choudai shimasu (oh-teh-mah-eh cho-dah-ee shee-mah-soo) — I'll receive the tea" |
| Onigiri | 🏠 Home, ❤️ Mother's love | — | "Onigiri futatsu kudasai (oh-nee-gee-ree foo-tah-tsoo koo-dah-sah-ee) — Two onigiri please" |

---

## 付録B: 技術スタック

| 領域 | 技術 |
|------|------|
| UI | SwiftUI (iOS 17+) |
| 状態管理 | `@Observable` / `ObservableObject` |
| 画像分類 | Vision Framework + Core ML |
| Explainability | Vision `VNGenerateAttentionBasedSaliencyImageRequest` |
| アニメーション | `matchedGeometryEffect` / `withAnimation(.spring)` |
| Haptics | `UINotificationFeedbackGenerator` / `UISelectionFeedbackGenerator` / `UIImpactFeedbackGenerator` |
| データ | Bundle JSON + `JSONDecoder` |
| テスト | XCTest |

---

## 付録C: 3分体験ストーリーボード（審査用台本）

```mermaid
gantt
    title 3-Minute Demo Timeline (v3.0 Permissionless)
    dateFormat mm:ss
    axisFormat %M:%S
    section Demo Flow
    Home → Demo tap           :a1, 00:00, 10s
    Learn Sushi + Story       :a2, 00:10, 15s
    Explainability Overlay    :a3, 00:25, 10s
    How + Cultural disclaimer :a4, 00:35, 10s
    Tip + Haptics             :a5, 00:45, 10s
    Empathy Meter progress    :a6, 00:55, 10s
    Respectful Bite 🏅        :a7, 01:05, 15s
    Low-confidence sample     :a8, 01:20, 5s
    Not sure + Picker         :a9, 01:25, 10s
    Select Matcha             :a10, 01:35, 15s
    Matcha Meaning Pop-up     :a11, 01:50, 20s
    Demo complete message     :a12, 02:10, 10s
```

| 時間 | 画面 | 操作 | 体験ポイント |
|------|------|------|-----------|
| 0:00 | Home | "3-Minute Demo" タップ | コーチマーク開始（**権限ダイアログなし**） |
| 0:10 | Learn (Sushi) | Story カード → "Longevity" タップ | **Meaning Pop-up** 体験 |
| 0:25 | Learn (Sushi) | "Why this guess?" タップ | **Explainability Overlay** — AI判断根拠 |
| 0:35 | Learn (Sushi) | How カード → 末尾 disclaimer 確認 | **Cultural Accuracy** 表示 |
| 0:45 | Learn (Sushi) | Tip カード切替 | **Haptics** + フレーズ確認 |
| 0:55 | Learn (Sushi) | Empathy Meter 進行を確認 | **Meter 可視化** |
| 1:05 | Learn (Sushi) | Meter 100% → バッジ表示 | **🏅 Respectful Bite — 感情のピーク** |
| 1:20 | Learn | 低confidence サンプル画像に自動切替 | **サンプル画像で再現（権限不要）** |
| 1:25 | Learn (低confidence) | ⚠️ "Not sure" 表示 → Picker 誘導 | **誤判定デモ** |
| 1:35 | Picker | Suggested セクション確認 → Matcha 選択 | **Top-2 + "AI can be wrong"** |
| 1:50 | Learn (Matcha) | Story → Meaning Pop-up | 2つ目のカテゴリ体験 |
| 2:10 | — | デモ完了メッセージ | "Now try it with your own dish!" |

---

## §17. Submission Package — Written Responses 仕様

> [!CAUTION]
> Swift Student Challenge は**アプリだけでなく提出フォームの記述（Written Responses）が評価に直結する**。
> 入賞者ストーリーで繰り返されるのは「**個人の動機**」「**誰かの役に立つ**」「**丁寧な作り込み**」。

### 17.1 Response A: Motivation（動機）

| 要素 | 内容ガイドライン |
|------|----------------|
| **テーマ** | なぜ自分がこれを作る必然があるか |
| **核となるエピソード** | 旅行中に和食を食べたが食べ方が分からず恥をかいた / 地元の人の所作を見て「文化を味わう」という体験に感動した等の**実体験** |
| **キーメッセージ** | 「調べるのではなく、体験として自然に学べるツールが欲しい」→ 自分で作った |
| **注意** | 借り物でないストーリー。審査員が「この人だからこそ作った」と思えること |

### 17.2 Response B: Impact（社会的影響）

| 要素 | 内容ガイドライン |
|------|----------------|
| **テーマ** | 行動変容が起きる設計 |
| **構造** | 知識→体験→行動変容 の3段構造を説明 |
| **具体要素** | Empathy Meter が「学習の深さ」を可視化し、Respectful Bite が「行動変容の到達」を祝う |
| **mottainai 文脈** | 「食文化の価値を取りこぼすのは mottainai」→ このアプリがそれを解消する |
| **キーフレーズ** | "Not just eating — tasting the culture" |

### 17.3 Response C: Inclusivity（包括性）

| 要素 | 内容ガイドライン |
|------|----------------|
| **テーマ** | 「やってる感」ではなく設計思想としての Inclusivity |
| **色依存禁止** | 全状態を色+文言+アイコンの3要素で表現する理由 |
| **VoiceOver 読み上げ順** | なぜ順序を制御するか（文脈の一貫性） |
| **Reduce Motion / Transparency** | アニメーション・ブラーの代替が「設計から」組み込まれている |
| **キーボード / Voice Control / 片手操作** | iPad外付けキーボード、音声操作、親指領域への配慮 |
| **キーフレーズ** | "Accessibility is not a checklist — it's a design philosophy" |

### 17.4 Response D: Technical（技術的達成）

| 要素 | 内容ガイドライン |
|------|----------------|
| **テーマ** | 技術選択の意図と「失敗設計」の思想 |
| **オンデバイス / オフライン** | プライバシーと実用性（通信弱い店内環境）のための選択 |
| **Top-2 推定** | 「AI は間違える」前提で、Suggested Picker により学びが止まらない |
| **Explainability Overlay** | `VNGenerateAttentionBasedSaliencyImageRequest` で AI の判断根拠を可視化。モデル追加なしで容量バジェットを崩さない |
| **"AI can be wrong" 設計** | Manual Mode + Picker + Explainability のトライアドで、誤判定が体験破壊にならない |
| **キーフレーズ** | "AI can be wrong — but learning should never stop" |

---

## §18. Cultural Accuracy & Respect Policy

> [!WARNING]
> 和食マナーは店や地域で差がある。断定口調が強いと**誤情報・ステレオタイプ化のリスク**がある。
> 丁寧に設計していること自体が**評価対象**になる。

### 18.1 設計原則

| 原則 | 実装 |
|------|------|
| **"Rules" ではなく "Respectful suggestions"** | アプリ内で「ルール」「マナー」と断定しない。"Here's a respectful way to enjoy..." 等の表現を使う |
| **"This can vary"** | How カードの末尾に常に "This can vary by restaurant — when in doubt, follow the staff." を表示 |
| **"When in doubt, follow the staff"** | Tip カードに "When in doubt, follow the staff or ask!" を含める |
| **出典の明確化** | HowカードにもsourceIDを持たせ、「どの記述がどの出典に基づくか」を追跡可能にする |
| **地域差の明示** | 特に差が大きい項目（例: 蕎麦の音、ラーメンの食べ方）には "Customs may differ by region" を付記 |

### 18.2 JSON データへの反映

```json
{
  "how": {
    "title": "How to Eat Sushi",
    "culturalDisclaimer": "This can vary by restaurant — when in doubt, follow the staff.",
    "sourceID": "src_01",
    "steps": [...]
  }
}
```

### 18.3 About 画面での明示

About 画面に以下を追加:
> **Cultural Note**: The suggestions in this app are based on common customs and published references.
> Practices may vary by restaurant, region, and personal preference.
> When in doubt, follow the staff — they're always happy to help!

### 18.4 Cultural Custom Confidence Badge

食事の作法は店や地域で差があるため、How カードには **信頼度バッジ** を表示する。

| バッジ | アイコン | 意味 |
|------|------|------|
| **Common** | ✅ | 日本全国で広く行われている |
| **Varies** | ⚠️ | 地域や店により異なる |
| **Ask staff** | 🗣️ | 店員に確認するのがベスト |

> [!NOTE]
> バッジは **アイコン + テキスト** で表現（色だけに依存しない）。
> Design philosophy: **Teach respectfully — never prescribe rigid rules.**

---

## §19. Permissionless Demo Guarantee（デモ確実性）

> [!CAUTION]
> **審査環境でカメラ/写真権限が許可されない可能性がある。** Demo が詰むのが最も危険。

### 19.1 設計ルール

| ルール | 実装 |
|-------|------|
| **Demo Mode は撮影なしで完走** | 全て Assets 同梱のサンプル画像を使用 |
| **権限ダイアログを一切出さない** | Demo Mode 中は `PhotosUI` / `AVCaptureSession` を呼ばない |
| **低confidence サンプルも同梱** | 意図的に低 confidence になるサンプル画像を Assets に含め、誤判定デモを100%再現可能にする |
| **"Try a sample" も権限不要** | Home の "Try a sample" もサンプル画像なので権限不要 |

### 19.2 権限が必要な導線

| 導線 | 権限 | タイミング |
|------|------|-----------|
| **Start → Capture → Take** | カメラ権限 | ユーザーの自発的操作時のみ要求 |
| **Start → Capture → Choose** | フォトライブラリ権限 | ユーザーの自発的操作時のみ要求 |
| **3-Minute Demo** | **なし** | 権限ダイアログなし |
| **Try a sample** | **なし** | 権限ダイアログなし |
| **I'll choose manually** | **なし** | 権限ダイアログなし |

### 19.3 サンプル画像仕様

| カテゴリ | 高confidence用 | 低confidence用 | 備考 |
|---------|---------------|---------------|------|
| Sushi | 1枚 | — | Demo メイン |
| Matcha | 1枚 | — | Demo セカンド |
| 低confidence | — | 1枚 | 意図的にカテゴリ境界をまたぐ画像（例: 巻き寿司風おにぎり） |
| その他 | 各1枚 | — | 全カテゴリ対応 |

---

## §20. Global English-only Lint（英語のみ保証 — 事故防止）

> [!IMPORTANT]
> **英語のみ要件は公式に明記されている。** 提出直前に日本語が混入していると即失格リスク。

### 20.1 スキャン対象

| 対象 | チェック方法 |
|------|------------|
| **JSON データ** | 正規表現 `[ぁ-ん ァ-ヴ 一-龥]` でゼロ件 |
| **SwiftUI 文字列リテラル** | ソースコード内の `Text("...")`, `Label("...")` 等を正規表現スキャン |
| **accessibilityLabel / accessibilityHint** | 同上 |
| **Demo コーチマーク文言** | `DemoCoachView.swift` 内の全文字列 |
| **About / Privacy テキスト** | `AboutView.swift` 内の全文字列 |
| **コメント** | 日本語コメントは許容（ユーザー非表示） |

### 20.2 例外

| 許容 | 例 | 理由 |
|------|------|------|
| ローマ字表記の固有名詞 | "sushi", "mottainai", "gari" | **日本語文字（かな/漢字）を含まない** |
| 発音ガイド | "mah-chah" | アルファベットとハイフンのみ |
| ソースコード内コメント | `// 料理カテゴリ` | ユーザーに表示されない |

### 20.3 自動チェックコマンド

```bash
# JSON の日本語チェック
grep -Pn '[ぁ-んァ-ヴ一-龥]' WashokuLens/Data/WashokuData.json && echo "❌ FAIL" || echo "✅ PASS"

# SwiftUI 文字列の日本語チェック（コメント行を除外）
grep -rn --include="*.swift" '[ぁ-んァ-ヴ一-龥]' WashokuLens/UI/ WashokuLens/UX/ | grep -v "^\s*//" && echo "❌ FAIL" || echo "✅ PASS"

# accessibilityLabel/Hint の日本語チェック
grep -rn --include="*.swift" 'accessibility' WashokuLens/ | grep '[ぁ-んァ-ヴ一-龥]' && echo "❌ FAIL" || echo "✅ PASS"
```

---

## §21. Judge Proof Checklist（10-minute pre-submit）

> [!CAUTION]
> 提出前の最終確認。このチェックリストが全て✅にならない限り提出しない。

- [ ] **Guided Demo** が権限ダイアログなしで完走する
- [ ] **Autoplay Demo** が **60秒以内** にタップなしで完全再生される
- [ ] **Meaning → Explainability → Respectful Eating → Low confidence → Picker recovery** が3分以内に全て見える
- [ ] **Accessibility Preview** トグルでUIが目に見えて変化する
- [ ] **VoiceOver** が同じナラティブ順序で読み上げる
- [ ] **オフラインのみ** で全機能が動作することを確認
- [ ] **ZIP サイズが 25MB 以下**
- [ ] **全サンプルフローが片手で操作可能**
- [ ] **英語 Lint パス**（§20 のコマンド実行）
- [ ] **Written Responses** 4項目が記入済み（§17 参照）

---

> **この仕様書は開発の指針であり、実装中に詳細が調整される可能性があります。変更がある場合はこのドキュメントを更新してください。**
