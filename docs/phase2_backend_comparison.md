# Phase 2 バックエンド比較調査：Nakama vs Supabase

> v0.1 — Phase 2（オンライン化＋クローズドβ、4–6週間）に向けた選定資料。
> 目的：忘却の図書館 のバックエンドに最適な選択肢を、個人開発・予算ゼロ近い前提で評価する。

## 求める要件

優先度順：

1. **クラウドセーブ**：プレイヤーの進行・断片所持・選択履歴を端末を跨いで保持
2. **アカウント認証**：匿名ID（端末ID）→ 後にメール/SNS連携への昇格
3. **リーダーボード**：解読イベント参加・コレクション率等のランキング
4. **IAP レシート検証**：Google Play Billing の購入を二重防止
5. **プッシュ通知 / イベント告知配信**：解読イベント開始等のサーバー発信
6. **コミュニティ機能**：ゲーム内お知らせ、Discord連携Botの裏側
7. **将来の拡張**：チャット、マッチメイキング、PvP（必要性は低い）

**不要**：
- リアルタイム多人数同期（放置RPGのため）
- マッチメイキング（PvP予定なし）

## 候補比較

| 項目 | Nakama (Heroic Labs) | Supabase |
|---|---|---|
| 種別 | オープンソース・ゲーム特化サーバー | オープンソース BaaS（汎用） |
| 言語 | Go 製、サーバーロジックは Go/TypeScript/Lua | TypeScript/SQL、Edge Functions は Deno |
| データストア | 内蔵 KV + Postgres | Postgres ネイティブ |
| 認証 | Email、SNS、デバイスID、カスタム | Email、Magic Link、SNS、Phone、匿名 |
| リーダーボード | **公式機能あり** | 自前テーブル＋RLS で実装 |
| ストレージ | KVストア | S3互換 Object Storage |
| リアルタイム | WebSocket、ルーム/チャット/マッチ | Realtime（Postgres変更購読）、Broadcast |
| IAP検証 | **公式モジュール（Google/Apple）** | Edge Function で自前実装 |
| プッシュ | Heroic Cloud 経由 | サードパーティ（Expo/OneSignal等）連携 |
| Godot SDK | **公式 SDK あり**（GDScript） | コミュニティHTTP wrapper（自前実装が現実的） |
| デプロイ | Docker / Kubernetes / Heroic Cloud | Supabase Cloud / Self-hosted |
| 無料運用 | セルフホスト時のみ無料（Fly.io/Railway） | Supabase Cloud 無料枠あり（500MB DB / 50k MAU / 1GB Storage） |
| Heroic Cloud 料金 | $25/月〜（Indie プラン） | N/A |
| 学習コスト | やや高（ゲームサーバー固有の概念） | 低（Postgres/SQL 知識で大半カバー） |
| 運用負荷 | 中〜高（セルフホスト時） | 低（Cloud 利用時） |
| 強み | ゲーム特化機能の充実、SDK完備 | DB中心の柔軟性、Cloud無料枠の手厚さ |
| 弱み | ゲーム以外の汎用APIは弱い、SDK更新ペース不安定 | ゲーム特化機能なし、リーダーボード等は自前 |

## 採点（本プロジェクト要件への適合度・10点満点）

| 要件 | Nakama | Supabase |
|---|---|---|
| クラウドセーブ | 9 | 9 |
| 認証（匿名→昇格） | 8 | 9 |
| リーダーボード | **10** | 6（自前実装） |
| IAP検証 | **9** | 6（自前実装） |
| プッシュ | 7 | 6（外部サービス必要） |
| 個人運用の手軽さ | 5 | **9** |
| 無料枠の余裕 | 6 | **9** |
| Godot 連携の容易さ | **8** | 6 |
| 学習コスト | 5 | **8** |
| 将来拡張（チャット等） | **9** | 7 |
| **合計** | 76 | 75 |

→ **数値上はほぼ互角**。ただし「個人開発・最短でPhase 2完走・予算ゼロ」を最重視するなら、**Supabase優位**。

## 推奨：Supabase スタートアップ（Phase 2）→ 必要になれば Nakama 移行検討（Phase 4以降）

### 理由

1. **無料枠が手厚い**：500MB DB と 50k MAU は DAU 1,000 規模なら十分。Phase 2のクローズドβ（50–100人）には完全に余裕
2. **学習コスト低**：SQL とREST の組み合わせ。GDScript からは HTTPRequest で素直に叩ける
3. **インフラ運用ゼロ**：自前でDocker起動・更新の必要なし
4. **Auth が強力**：匿名→Email/Apple/Google 昇格フローが標準で揃っている
5. **リーダーボード/IAP は自前実装が必要だが、要件規模が小さい**：放置RPGの単一スコアランキング、シーズンパスのみのIAP検証なら Edge Function 数本で完結

### 将来 Nakama に乗り換えるべきタイミング

- DAU 5,000 を超えてリーダーボードクエリが Postgres を圧迫し始めた時
- リアルタイムチャット・PvP・マッチメイキングを実装する時
- 月額¥25,000以上の運営収益が安定し、Heroic Cloud Indie プランが許容できる時

## Phase 2 実装計画（Supabase採用前提）

### Week 1：基盤構築

- Supabase プロジェクト作成（Tokyo リージョン）
- スキーマ設計：
  - `players` テーブル（id, nickname, created_at, current_chapter, ending_choice, total_fragments）
  - `fragments_owned` テーブル（player_id, fragment_id, acquired_at）
  - `leaderboard_entries` テーブル（player_id, score, season, updated_at）
  - `iap_receipts` テーブル（player_id, product_id, transaction_id, verified_at）
- Row Level Security ポリシー設定（player_id == auth.uid()）

### Week 2：Godot クライアント連携

- `scripts/network/supabase_client.gd` 実装（HTTPRequest ラッパー）
- `save_manager` の Storage Interface 抽象化（ローカル/クラウド切替）
- 匿名認証フロー（端末初回起動時に匿名ユーザー作成）

### Week 3：機能実装

- クラウドセーブ（既存 SaveManager を Supabase 経由に切替）
- リーダーボード画面（コレクション率順）
- お知らせ機能（`announcements` テーブル＋ホーム画面表示）

### Week 4：IAP連携準備

- Google Play Billing プラグイン（Godot）統合
- Edge Function で Google Play API のレシート検証
- シーズンパス購入フロー（テスト用）

### Week 5：クローズドβ準備

- Discord 連携 Bot（新規プレイヤー通知、ランキング自動投稿）
- フィードバック収集チャンネル設置
- TestFlight/Internal Testing 配布

### Week 6：β実施＆改善

- 50–100人にβ配布
- 1週間プレイデータ収集
- バグ修正・UX改善

## ホスティング詳細（Supabase Cloud 無料枠）

| 項目 | 無料枠 | 想定利用 |
|---|---|---|
| Database | 500 MB | プレイヤー1,000人で約 50MB 想定 → 余裕 |
| Auth ユーザー | 50,000 MAU | クローズドβは100以下、α/β/正式リリース通算でも数千レベル |
| Storage | 1 GB | スキン画像等は APK同梱、Storage 利用は最小 |
| Edge Functions | 500K invocations/月 | IAP検証中心、十分 |
| Realtime メッセージ | 200万件/月 | 利用最小 |
| Bandwidth | 2 GB/月 | 軽量JSON通信のみ、十分 |

→ DAU 1,000 程度までは確実に無料。超え始めたら Pro プラン（$25/月）にアップグレード可。

## 検討した代替案

### A. Firebase（Google）
- ✗ 価格モデルが従量課金で読みにくい
- ✗ Godot SDK が公式にない（コミュニティのみ）
- ✗ ベンダーロックイン懸念
- 採用見送り

### B. PlayFab（Microsoft）
- ✗ 個人開発者の事例少、ドキュメントの日本語化が薄い
- ✗ Godot SDK なし（HTTPで自前）
- 採用見送り

### C. AWS（Amplify / GameLift）
- ✗ 学習コスト高、無料枠の制限が厳しい
- 採用見送り

### D. 自前 Express + Postgres on Fly.io
- ✓ 完全な自由度
- ✗ 認証・RLS・Realtime を自前構築する負担が大きい
- ✗ Phase 2 の4–6週間で完走困難
- 採用見送り

## 即着手リスト

1. https://supabase.com でアカウント作成
2. プロジェクト作成（リージョン：Northeast Asia (Tokyo) ap-northeast-1）
3. 上記スキーマ設計を SQL Editor で実装
4. `forgotten-library` リポジトリに `backend/supabase/` ディレクトリを作成
5. `supabase` CLI を導入し、マイグレーション管理を Git 連動

```bash
brew install supabase/tap/supabase
cd ~/ai-management/forgotten-library
mkdir -p backend/supabase
cd backend/supabase
supabase init
```

## リスク・要再評価事項

- **Godot 4 用 Supabase クライアント**：公式SDKがないため自前実装が必要。HTTP+JWT認証は素直に書けるが、Realtime（WebSocket）対応はやや工数増
- **IAPレシート検証**：Google Play Developer API のサービスアカウント設定が初回ハードル高め
- **データプライバシー**：Supabase Cloud は AWS リージョン依存。プライバシーポリシー第8項「国外移転」の整合確認必要
- **Supabase の障害対応**：個人開発者は SLA 補償なし。Phase 4 で DAU 規模が大きくなったら Pro プラン（または Nakama 移行）検討
