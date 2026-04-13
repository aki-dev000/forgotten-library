# Phase 1：Godot 4 プロトタイプ設計

> v0.1 — Phase 1（4–6週間）の実装設計ドキュメント。
> 目的：放置RPGコアループ＋テキストアドベンチャー型物語表示の最小動作版を完成させる。
> バックエンドなし。ローカル動作のみ。Phase 2でNakama統合。

## ゴール

**「ノクトとして図書館を訪れ、第1章のテキストを読み、放置で断片を集め、戻ってきたら断片量が増えている」**――この体験を実機（Android）で再現すること。

## 採用技術

| 層 | 採用 | 備考 |
|---|---|---|
| エンジン | **Godot 4.4 LTS** | 2D特化、無料、モバイル書き出し対応 |
| 言語 | **GDScript**（型注釈付き） | 学習コスト最低、Godot公式 |
| データ保存 | **Resource (.tres)** ＋ ローカルJSONセーブ | バックエンド前段階 |
| テキスト管理 | **CSV → Dictionary読み込み** | ローカライズ準備込み |
| UI | Godot標準Control + Theme | カスタムシェーダーは最小 |
| ビルド | Android（API 33+）／macOS（開発時） | iOSはPhase 3 |

## Godot 4 インストール（macOS）

```bash
# Homebrew経由（推奨）
brew install --cask godot

# またはmise/asdfで管理する場合
brew install godot

# 起動確認
godot --version
# 期待出力: 4.4.x.stable.official
```

または公式サイトから `.dmg` をDL：https://godotengine.org/download/macos/

### Android書き出しの追加要件

- Android Studio（最新版）— SDKとデバッグキー生成用
- Java JDK 17+
- Godot のエクスポートテンプレート（エディタ内で自動DL可）

## プロジェクト構造

```
~/ai-management/forgotten-library/game/
├── project.godot               # Godot プロジェクト設定
├── icon.svg                    # 仮アイコン
├── scenes/
│   ├── main.tscn               # 起動シーン
│   ├── ui/
│   │   ├── reading_view.tscn   # 物語表示UI
│   │   ├── idle_view.tscn      # 放置画面
│   │   └── fragment_list.tscn  # 断片コレクション
│   └── overlays/
│       └── system_message.tscn # システムメッセージ枠（金縁演出）
├── scripts/
│   ├── autoload/
│   │   ├── game_state.gd       # グローバル状態（断片所持・進行・時刻）
│   │   ├── story_loader.gd     # チャプターMD/CSV読込
│   │   └── save_manager.gd     # JSONセーブ/ロード
│   ├── ui/
│   │   ├── reading_view.gd
│   │   ├── idle_view.gd
│   │   └── fragment_list.gd
│   └── core/
│       ├── fragment.gd         # 断片データResource
│       └── chapter.gd          # 章データResource
├── data/
│   ├── fragments/              # lore_fragments.md → CSVに変換して配置
│   │   └── fragments.csv
│   └── chapters/               # script_chapter01.md → JSON/Resourceに変換
│       └── chapter01.tres
├── assets/
│   ├── fonts/                  # 日本語フォント（Noto Serif JP想定）
│   ├── bgm/                    # 仮BGM（フリー素材）
│   └── images/                 # 仮背景・キャラ立ち絵
└── theme/
    └── default_theme.tres      # 黄昏トーンUI共通設定
```

## コアループ（最小実装）

```
[起動]
  ↓
[ホーム画面 (idle_view)]
  ├─ 「物語を読む」 → reading_view（章選択 → 第1章テキスト表示）
  ├─ 「断片を見る」 → fragment_list（収集済み断片の閲覧）
  └─ 放置タイマー    → 一定時間ごとに断片獲得（バックグラウンド/復帰時計算）
  ↓
[アプリ終了 → 復帰時]
  └─ save_manager が経過秒数から断片獲得量を計算し、game_state に反映
```

### オフライン報酬計算（簡略版）

```gdscript
# scripts/autoload/game_state.gd（抜粋イメージ）
const FRAGMENTS_PER_HOUR := 6
const MAX_OFFLINE_HOURS := 12

func calculate_offline_reward(seconds_elapsed: int) -> int:
    var hours = min(float(seconds_elapsed) / 3600.0, MAX_OFFLINE_HOURS)
    return int(hours * FRAGMENTS_PER_HOUR)
```

## テキスト表示UI仕様

- 1画面1〜3段落（スマホ縦持ち想定）
- タップで次の段落へ進む
- 話者名表示エリア＋本文エリアの2層構成
- 選択肢出現時は中央モーダルで2〜4択表示
- システムメッセージは金縁・羊皮紙背景の専用ノードで差別化
- フォント：Noto Serif JP（日本語）を default_theme で全体適用

## セーブデータ（JSON）

```json
{
  "version": 1,
  "current_chapter": 1,
  "current_scene": "1-3",
  "last_play_time_unix": 1764999999,
  "fragments_owned": [1, 8, 51],
  "fragment_total_count": 12,
  "ending_choice": null,
  "settings": {
    "bgm_volume": 0.7,
    "text_speed": 1.0
  }
}
```

保存先：`user://savefile.json`（Godot のユーザーディレクトリAPI使用）

## Phase 1 マイルストーン（4–6週間）

| Week | タスク |
|---|---|
| 1 | Godot 4インストール、プロジェクト雛形作成、ハローワールド表示 |
| 2 | reading_view 実装、第1章テキスト表示完成 |
| 3 | game_state autoload、断片所持の永続化、fragment_list 実装 |
| 4 | idle_view、オフライン報酬計算、復帰時演出 |
| 5 | システムメッセージ演出、テーマ整備、フォント設定 |
| 6 | Android実機書き出し、自分＋友人2〜3名でテストプレイ |

### 完了判定（Phase 1 DoD）

- [ ] Godotエディタで `main.tscn` を起動 → ホーム画面が表示される
- [ ] 「物語を読む」→ 第1章を最後まで読了できる
- [ ] アプリを閉じて1時間経過 → 起動時に断片獲得量が画面表示される
- [ ] 「断片を見る」→ 取得した断片の本文がリスト表示される
- [ ] Android APKをビルドし、実機で同じ動作が再現できる

## Phase 2への橋渡し

- Phase 1で `save_manager` を **Storage Interface 抽象化** しておくと、Phase 2でNakamaクラウドセーブに切替が容易
- 断片IDの命名規則を Phase 1段階で確定（lore_fragments.md の番号に対応）

## 即着手リスト

1. `brew install --cask godot` でGodot 4をインストール
2. `~/ai-management/forgotten-library/game/` に Godot プロジェクトを新規作成
3. `lore_fragments.md` を `data/fragments/fragments.csv` へ変換するスクリプトを書く（Python or Node、別途）
4. `script_chapter01.md` をシーン分割可能な `chapter01.tres` Resource形式に変換するパーサを準備

## 既知のリスク・要検討事項

- **日本語フォントのライセンス**：Noto Serif JPはOFLで商用可、APKに同梱可
- **Godot Android Billing**：公式プラグインは未成熟、Phase 3で `godot-android-plugins` 系のサードパーティを評価
- **AdMob統合**：Godot Android用の `Poing AdMob` プラグインを Phase 3で評価
- **テキスト量の肥大化**：第7章のフル原稿で約4500字、Season 1合計約3万字。`.tres` への変換時にメモリ・起動速度を計測
