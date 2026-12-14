# コミットメッセージ リファレンス

[Git運用規約](git-policy.md) に従う。

| Type     | 用途                         | 記述例                                      |
| -------- | ---------------------------- | ------------------------------------------- |
| feat     | 新規機能・拡張               | feat(store): 入力チェックを追加             |
| fix      | 不具合修正                   | fix(store): 重複チェックを修正              |
| refactor | 外部仕様を変えない内部改善   | refactor(shared): 共通処理を整理            |
| perf     | 性能改善                     | perf(api): レコード取得処理を効率化         |
| style    | 動作に影響しない整形         | style(store): コード整形を適用              |
| docs     | 文書                         | docs: Git運用規約を追加                     |
| test     | テスト                       | test(validation): 境界値のテストを追加      |
| build    | ビルド・プロジェクト依存関係 | build(deps): npm依存パッケージを更新        |
| ci       | CI/CD                        | ci: 品質チェックのワークフローを追加        |
| chore    | 保守・環境整備               | chore(lazyvim): プラグインを更新            |
| revert   | 過去の変更の取消             | revert(store): 入力チェックの変更を取り消す |

## Scopeの例

| リポジトリ     | Scope候補                                                                                                         |
| -------------- | ----------------------------------------------------------------------------------------------------------------- |
| dotfiles       | nvim, lazyvim, gitsigns, snacks, blink, mason, treesitter, wezterm, fish, fisher, brew, mise, lazygit, yazi, deps |
| テンプレート   | esbuild, typescript, eslint, prettier, deps, config, scripts, types, shared, example-app                          |
| 業務システム   | store, head-office, shared, api, types, validation, config, deps                                                  |
| リリース・同期 | release, merge                                                                                                    |

Scopeは固定一覧ではない。ファイル名でなく機能・構成要素を表す。業務アプリは実際のディレクトリ名・識別子を優先。全体変更は省略可。

## 判断に迷う場合

- feat / fix：新機能と既存仕様の不具合修正を区別。
- refactor / fix：外部動作を変えない改善と不具合修正を区別。
- style：UI変更ではなく整形。
- build / chore：esbuild、tsconfig、プロジェクトNode/npm依存はbuild。Homebrew、LazyVim、Masonの保守はchore。
- hotfixブランチの修正もTypeはfix。ブランチ名とTypeは一致不要。
- v1の既存機能を同等のTS実装に移行する場合は原則refactor。ライブラリ導入はbuild、型生成はchore。新規業務機能はfeat。

## コミットメッセージの記述スタイル

Git運用規約で許容されているGit自動生成のMerge Commit・revertメッセージは、以下の書式の適用対象外とする。

### 書式

- Header・Body・FooterおよびBody内の各段落は、1行の空行で区切る。
- 各行に不要な行頭・行末の空白を含めない。空行には空白文字を含めない。
- 箇条書きは行頭に半角ハイフンと半角スペース（`- `）を付ける。
- 箇条書きのインデント、入れ子、その他の箇条書き記号は使用しない。
- 箇条書きの文末には句点を付けない。
- 表示幅や文字数に合わせた手動の折り返しは行わない。改行は段落や箇条書きなどの論理的な区切りに限る。

### 構成・文体

- Bodyは「変更理由（文章）→ 変更点（箇条書き）→ 補足（文章）」の順を基本とし、不要な部分は省略する。
- HeaderのDescriptionおよびBodyの箇条書きは、「〜を追加」「〜を変更」「〜を修正」などの体言止めを基本とし、簡潔に記述する。
- 体言止めによって意味が不明瞭または不自然になる場合は、その他の表現も許容する。
- 変更理由・補足などの文章には句点を付ける。
- 表現の統一よりも、変更内容の正確性と明瞭性を優先する。
- Bodyは、設計・技術選定・原因・対策などの変更理由や詳細の説明が必要な場合に記載し、軽微な変更では省略できる。
- 関連Issue・コミットを参照する場合は、`Refs: #123`、`Refs: kintone-v1@<commit-hash>` などの形式で記載する。

## 記述例

変更理由・変更点・補足・非互換変更を含む記述例：

```text
build(esbuild)!: ビルド方式と接続先環境の命名を明確に分離

ビルド方式を指定する引数と接続先環境の名称との混同を防ぎ、それぞれの責務を明確にする。

- 圧縮ビルド用のCLI引数を--productionから--buildへ変更
- ビルド方式の判定変数をproductionからisBuildへ変更
- 開発・本番環境向けのnpmスクリプトを更新
- 共通配置規約のesbuildに関する責務の説明を更新

既存のnpmコマンドとビルド仕様は維持する。

BREAKING CHANGE: esbuild.config.mjsのCLI引数--productionを廃止する。スクリプトを直接実行する場合は--buildへ変更する必要がある。
```
