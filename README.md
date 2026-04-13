# 忘却の図書館（仮）

> 滅びた文明の記憶を辿る、ライブサービス型の放置×育成RPG。
> 深い世界観と、読者＝プレイヤーが物語を共に編む参加型コミュニティを核に据えた、個人開発モバイルゲーム。

![status](https://img.shields.io/badge/status-Phase%201%20prototype-c9a75a)
![engine](https://img.shields.io/badge/engine-Godot%204.4-1c1523)
![license](https://img.shields.io/badge/license-private-555)
![platform](https://img.shields.io/badge/platform-Android%20%7C%20iOS%20later-555)

## 一文コンセプト

> **「滅びた文明の物語が顕現するアーカイブ世界で、語られなくなった歴史を読み解く"最後の生き残り"の旅」**

## 設計の核

| | |
|---|---|
| ジャンル | 放置×育成RPG＋ロア考察ゲーム |
| トーン | 静謐なゴシック・黄昏（黒・金・豆色） |
| 主行動 | 放置で「物語の断片」収集 → 組み合わせて歴史復元 → 新キャラ・新エリア解放 |
| コミュニティ装置 | Discord考察チャンネル＋シーズン毎の集団解読イベント |
| 収益化 | シーズンパス（¥980/3ヶ月）＋ 動画リワード広告 ＋ 限定スキン買い切り。**ガチャ非搭載** |
| プラットフォーム | Android（先行）→ iOS |

## プロジェクト構成

```
forgotten-library/
├── docs/                      # 企画・世界観・脚本（Phase 0完了）
│   ├── world_setting.md
│   ├── characters.md          # 初期10名
│   ├── lore_fragments.md      # ロア断片100本
│   ├── monetization_plan.md
│   ├── season1_quest.md       # Season 1 メインクエスト骨子
│   ├── script_chapter01-07.md # Season 1 全7章脚本
│   ├── contest_terms.md       # 解読イベント投稿規約ドラフト
│   ├── phase1_godot_design.md # Phase 1 実装設計
│   └── lore_truth.md          # ⚠️ 作者専用真相メモ（.gitignore除外）
├── game/                      # Godot 4プロジェクト
│   ├── project.godot
│   ├── scenes/                # main, reading_view, fragment_list, chapter_select
│   ├── scripts/               # autoload (game_state/save/story_loader) + UI
│   ├── data/                  # chapters/*.json, fragments.json
│   ├── theme/                 # 黒×金トーン default_theme.tres
│   └── assets/                # fonts (DLは setup_font.sh)
└── tools/                     # md → JSON 変換、フォントDL
    ├── convert_chapters.py
    ├── convert_fragments.py
    └── setup_font.sh
```

## はじめかた

### 必要なもの

- macOS（開発確認済み）
- [Godot 4.4 LTS](https://godotengine.org/download/macos/)
- Python 3.9+（ツールスクリプト用）
- bash + curl

### セットアップ

```bash
# 1. Godot 4 をインストール
brew install --cask godot

# 2. リポジトリを取得
git clone https://github.com/aki-dev000/forgotten-library.git
cd forgotten-library

# 3. 日本語フォントをDL（OFL、商用可）
bash tools/setup_font.sh

# 4. 変換ツール（再生成が必要な場合のみ）
python3 tools/convert_chapters.py
python3 tools/convert_fragments.py

# 5. Godotで開く
godot --path game
# またはGodotエディタ → Import → game/project.godot を選択 → F5
```

### 操作

- ホーム画面：「物語を読む」「断片を見る」「断片を一つ拾う（仮）」
- 物語：章選択→シーンを「次へ」で順送り、選択肢出現時はボタンで決定
- セーブは `~/Library/Application Support/Godot/app_userdata/忘却の図書館/savefile.json` に自動保存

## ロードマップ

| Phase | 内容 | 状況 |
|---|---|---|
| 0 | 企画・世界観・脚本ドラフト | ✅ 完了 |
| 1 | Godotプロトタイプ（コアループ） | 🚧 進行中 |
| 2 | オンライン化（Nakama or Supabase）＋クローズドβ | ⏳ |
| 3 | Google Playリリース＋Season 1 解読イベント | ⏳ |
| 4 | Live Ops（3ヶ月毎にSeason更新） | ⏳ |

詳細は `docs/phase1_godot_design.md` を参照。

## 設計判断のハイライト

- **Godot 4採用**：OSS無料、Unity Runtime Fee問題回避、2D軽量
- **ガチャ非搭載**：個人運営の信頼性・景表法・継続性リスク回避。代替はシーズンパス＋スキン買い切り
- **テキスト中心**：個人開発の強み（執筆能力）を活かし、HoYoverse式の環境ストーリーテリングを再現
- **コミュニティ参加型ロア**：プレイヤー考察を月次で公式設定に昇格させる仕組み
- **メタ構造**：「読む行為が世界を救う」――プレイヤー＝〈読み手〉という設計が、課金圧ではなく没入で人を惹きつける

## 開発・運営

- **運営**：晴れ時々猫（[@aki-dev000](https://github.com/aki-dev000)）
- **Engine**：Godot 4.4 LTS / GDScript
- **ホスティング想定**：Vercel（LP）／Fly.io or Railway無料枠（バックエンド）
- **コミュニティ**：Discord（招待リンクは正式リリース時）

## ライセンス

- 本リポジトリのコード／脚本／設定資料は、現時点では**非公開ライセンス（All Rights Reserved）**
- 同梱の Noto Serif JP は [SIL Open Font License 1.1](https://scripts.sil.org/OFL)（再配布・商用可）
- 解読イベントへのプレイヤー投稿の権利取扱いは `docs/contest_terms.md` を参照

## Contributing

現時点では外部からのコード PR は受け付けていません。世界観考察・誤字脱字報告は Issue にて歓迎します。

---

🤖 開発支援：Claude Code（Anthropic）
