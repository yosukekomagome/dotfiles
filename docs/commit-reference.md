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

## Scopeの管理と例

| 対象 | Scope候補 |
| ---- | --------- |
| 共通 | config, deps, merge, release |
| dotfiles固有 | blink, brew, claude-code, commitlint, fish, fisher, git, gitsigns, lazygit, lazyvim, mason, mise, nvim, snacks, treesitter, wezterm, yazi |
| テンプレート固有（定義例） | esbuild, typescript, eslint, prettier, scripts, types, shared, example-app |
| 業務システム固有（定義例） | store, head-office, shared, api, types, validation |

使用できるScopeは共通の `common-scopes.json` と、対象リポジトリの `commit-scopes.json` に登録されたScopeに限る。上表は参考であり、実際の登録状況は定義ファイルを確認する。新しいScopeが必要な場合は事前に定義へ追加する。ファイル名でなく機能・構成要素を表し、業務アプリは実際のディレクトリ名・識別子を優先する。

Scopeは1つまでとし、全体変更などで省略する場合は括弧を書かない。例えば、`docs: Git運用規約を更新` は許容するが、`docs(): Git運用規約を更新` や `docs(nvim,wezterm): 設定を更新` は運用規約上使用しない。設定手順は [Git運用手順](git-operations.md) を参照する。

## 判断に迷う場合

- feat / fix：新機能と既存仕様の不具合修正を区別。
- refactor / fix：外部動作を変えない改善と不具合修正を区別。
- style：UI変更ではなく整形。
- build / chore：esbuild、tsconfig、プロジェクトNode/npm依存はbuild。Homebrew、LazyVim、Mason、共通commitlint・czgの保守はchore。
- hotfixブランチの修正もTypeはfix。ブランチ名とTypeは一致不要。
- v1の既存機能を同等のTS実装に移行する場合は原則refactor。ライブラリ導入はbuild、型生成はchore。新規業務機能はfeat。

## コミットメッセージの記述スタイル

Git運用規約で許容されているGit自動生成のMerge Commit・revertメッセージは、以下の書式の適用対象外とする。

### 書式

- Headerは80文字以内を目安とし、末尾に句点（`。`・`.`）を付けない。
- Header・Body・FooterおよびBody内の各段落は、1行の空行で区切る。
- 各行に不要な行頭・行末の空白を含めない。空行には空白文字を含めない。
- 箇条書きは行頭に半角ハイフンと半角スペース（`- `）を付ける。
- 箇条書きのインデント、入れ子、その他の箇条書き記号は使用しない。
- 箇条書きの文末には句点を付けない。
- 表示幅や文字数に合わせた手動の折り返しは行わない。改行は段落や箇条書きなどの論理的な区切りに限る。ただし、czgによるBreaking Changeの自動折り返し（100文字を目安）は許容する。

### 構成・文体

- Bodyは「変更理由（文章）→ 変更点（箇条書き）→ 補足（文章）」の順を基本とし、不要な部分は省略する。
- HeaderのDescriptionおよびBodyの箇条書きは、「〜を追加」「〜を変更」「〜を修正」などの体言止めを基本とし、簡潔に記述する。
- 体言止めによって意味が不明瞭または不自然になる場合は、その他の表現も許容する。
- 変更理由・補足などの文章には句点を付ける。
- 表現の統一よりも、変更内容の正確性と明瞭性を優先する。
- Bodyは、設計・技術選定・原因・対策などの変更理由や詳細の説明が必要な場合に記載し、軽微な変更では省略できる。

### Footer

| 項目 | 記述例 | 用途 |
| ---- | ------ | ---- |
| 関連Issueの参照 | `Refs: #123` | 関連する課題を参照する |
| 関連コミットの参照 | `Refs: kintone-v1@<commit-hash>` | 移行元などの関連コミットを記録する |
| Issueの終了 | `Closes: #123` | この変更で課題を解決・終了する |
| 非互換変更 | `BREAKING CHANGE: 旧ビルドコマンドを廃止` | Headerの `!` と併用して変更内容・影響を説明する |

GitHubでは `Closes:` で指定したIssueは、そのコミットが既定ブランチへ取り込まれると自動的に終了する。参照だけの場合は `Refs:` を使用する。関連する課題やコミットがなければFooterを省略できる。非互換変更に該当する場合は、Issue参照の有無にかかわらず `!` と `BREAKING CHANGE:` の両方を記載する。

### 機械的な検証と運用規約

commitlintはType・Scopeの登録状況、Headerの前後空白や末尾の記号、Descriptionの有無と末尾の句点、Body・Footer前の空行、`!` と `BREAKING CHANGE:` の整合性などを標準ルールで検証する。Headerの80文字超過は警告とする。

単一Scopeの使用、空括弧の禁止、空行の正確な数、箇条書きの形式、体言止め、日本語表現などは運用規約で統一する。検証に通ったメッセージであっても、これらの規約を守る。通常はczgの対話入力によって基本構成を揃え、Neovimで必要に応じてBodyの記述とメッセージ全体の編集を行う。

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
