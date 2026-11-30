# コミットメッセージ リファレンス

[Git運用規約](git-policy.md) に従う。

| Type | 用途 | 記述例 |
| --- | --- | --- |
| feat | 新規機能・拡張 | feat(store): 入力チェックを追加 |
| fix | 不具合修正 | fix(store): 重複チェックを修正 |
| refactor | 外部仕様を変えない内部改善 | refactor(shared): 共通処理を整理 |
| perf | 性能改善 | perf(api): レコード取得処理を効率化 |
| style | 動作に影響しない整形 | style(store): コード整形を適用 |
| docs | 文書 | docs: Git運用規約を追加 |
| test | テスト | test(validation): 境界値のテストを追加 |
| build | ビルド・プロジェクト依存関係 | build(deps): npm依存パッケージを更新 |
| ci | CI/CD | ci: 品質チェックのワークフローを追加 |
| chore | 保守・環境整備 | chore(lazyvim): プラグインを更新 |
| revert | 過去の変更の取消 | revert(store): 入力チェックの変更を取り消す |

## Scopeの例

| リポジトリ | Scope候補 |
| --- | --- |
| dotfiles | nvim, lazyvim, gitsigns, snacks, blink, mason, treesitter, wezterm, fish, fisher, brew, mise, lazygit, yazi, deps |
| テンプレート | esbuild, typescript, eslint, prettier, deps, config, scripts, types, shared, example-app |
| 業務システム | store, head-office, shared, api, types, validation, config, deps |
| リリース・同期 | release, merge |

Scopeは固定一覧ではない。ファイル名でなく機能・構成要素を表す。業務アプリは実際のディレクトリ名・識別子を優先。全体変更は省略可。

## 判断に迷う場合

- feat / fix：新機能と既存仕様の不具合修正を区別。
- refactor / fix：外部動作を変えない改善と不具合修正を区別。
- style：UI変更ではなく整形。
- build / chore：esbuild、tsconfig、プロジェクトNode/npm依存はbuild。Homebrew、LazyVim、Masonの保守はchore。
- hotfixブランチの修正もTypeはfix。ブランチ名とTypeは一致不要。
- v1の既存機能を同等のTS実装に移行する場合は原則refactor。ライブラリ導入はbuild、型生成はchore。新規業務機能はfeat。

## 記述例

```text
refactor(store): 店舗登録申請処理をTypeScriptへ移行

既存の業務仕様を維持したまま型安全性を向上させる。
```

```text
feat(shared)!: 共通データ形式を変更

BREAKING CHANGE: 旧データ形式との互換性を廃止する。
```

```text
fix(store): v1の重複チェック不具合を反映

Refs: kintone-v1@<commit-hash>
```

```text
chore(release): バージョンを2.0.0に更新
chore(release): v2.0.0をリリース
chore(merge): 本番緊急修正をdevelopへ反映
```

Bodyは設計・技術選定・原因・対策などの理由が必要な場合に記載する。関連Issueは任意で `Refs: #123`。Git自動生成のマージ・revertメッセージは許容。公開済み履歴は規約適用のために書き換えない。
