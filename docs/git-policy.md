# Git運用規約

制定日：2026-11-30
適用開始日：2026-12-01

## 1. 目的・適用範囲

変更履歴の追跡性、保守性、復旧可能性を確保し、単独開発での運用負担を抑える。dotfiles、kintone-ts-template、kintone-v1、kintone-v2に適用する。既存履歴は遡及的に変更しない。v1の品質管理は既存環境に従う。

## 2. ブランチ戦略

| 対象                | 方式           | 常設ブランチ  | 通常作業                                    |
| ------------------- | -------------- | ------------- | ------------------------------------------- |
| dotfiles            | Main-only      | main          | mainに直接コミット                          |
| kintone-ts-template | Main-only      | main          | mainに直接コミット                          |
| kintone-v1 / v2     | 簡略化Git Flow | main、develop | developに直接コミット、必要時に作業ブランチ |

大規模変更、試験導入、並行開発では一時ブランチを利用する。業務システムのmainは本番リリース専用とし、通常開発の直接コミットは禁止する。リリース成功時にmainを公開する。障害復旧中は本番稼働版とmainが一時的に異なることを許容し、記録して整合させる。v2初回リリース前のmainは未リリースの基準点であり、本番稼働版ではない。

## 3. ブランチ命名

`<type>/<description>`。英語、小文字、ケバブケース。担当者名・日付・課題番号は原則不要。releaseのみ `release/vMAJOR.MINOR.PATCH`。

| Type     | 用途           | 例                         |
| -------- | -------------- | -------------------------- |
| feature  | 機能追加・拡張 | feature/store-registration |
| fix      | 通常修正       | fix/validation-error       |
| hotfix   | 本番緊急修正   | hotfix/approval-error      |
| refactor | 内部構造改善   | refactor/api-client        |
| chore    | 保守・環境整備 | chore/update-dependencies  |
| docs     | 文書           | docs/development-guide     |
| spike    | 技術調査・試験 | spike/lazyvim-migration    |
| release  | リリース準備   | release/v2.1.0             |

Main-onlyの作業ブランチはmainから分岐しmainへ統合。業務システムの通常作業はdevelopから分岐しdevelopへ統合。hotfixはmainから、releaseはdevelopから分岐しmainへ統合後、mainをdevelopへ同期する。spikeは採用時のみ統合する。作業ブランチは統合・検証完了後に削除する。

## 4. コミットメッセージ

Conventional Commits 1.0.0を採用する。Type必須、Scope推奨（全体変更などは省略可）、Description必須。Type・Scopeは英語小文字、Scopeはケバブケース。Description・Bodyは日本語、Headerは80文字以内を目安とし、末尾に句点（`。`・`.`）を付けない。Bodyは理由・詳細、Footerは関連情報を記載。各部は空行で区切る。

```text
<type>[(<scope>)][!]: <description>

[body]

[footer]
```

Scopeの記述例：`feat(store): 店舗登録機能を追加`。非互換変更は `!` と `BREAKING CHANGE:` の両方を記述する。Git自動生成のMerge Commit、revertは許容する。fixup!/squash!は作業中のみ許容し統合前に整理する。過去の履歴は変更しない。

### 4.1 Scope管理

- 共通Scopeはdotfilesの `.config/git/commitlint/common-scopes.json` で管理する。
- リポジトリ固有Scopeは各リポジトリのルートに `commit-scopes.json` を配置して管理する。固有Scopeがなければ配置不要とする。
- 共通Scopeと固有Scopeを統合した登録済みの候補から選択する。未登録Scopeは使用しない。新規Scopeが必要な場合は定義を追加し、関連する変更と同時または事前にGit管理へ反映する。
- Scopeを指定する場合は1つとし、省略時は括弧自体を記述しない。

### 4.2 入力・検証

通常のコミットメッセージはczgによる対話入力とNeovimによる編集を基本とする。czgでHeaderおよび必要に応じてFooterを生成し、Neovimで必要に応じてBodyの記述とメッセージ全体の編集を行う。定型操作などでは `git commit -m`、Gitのエディタやlazygit等による入力も許容する。いずれも共通の `commit-msg` Hookでcommitlintによる検証を行う。

commitlintは標準ルールのみを使用する。エラー時はコミットを拒否し、Headerの80文字超過は警告とする。単一Scope、空括弧の禁止、空行の数、箇条書き・文体など、機械的に強制しない事項は運用規約として守る。Git自動生成メッセージ等についてはcommitlintの標準の除外設定を維持する。通常運用では `--no-verify` による検証の回避は行わない。

書式・文体・Footerの詳細は [コミットリファレンス](commit-reference.md)、入力・設定方法は [運用手順](git-operations.md) を参照する。

## 5. Atomic Commit

1コミット・1論理的変更。ファイル数や行数に上限を設けない。単一目的、独立性、完結性、正常性、可逆性を判断基準とする。無関係な変更を分離し、依存する変更は一体で扱う。

- dotfiles：設定・機能・管理ツール単位。週次更新は管理ツール単位を基本とし、Git管理対象に差分がなければコミット不要。プラグイン設定と関連するlazy-lock.jsonは必要に応じて同時に変更する。
- テンプレート：開発環境の機能・構成要素単位。package.jsonとpackage-lock.json、依存更新に必須のコード修正は一体で扱う。
- 業務システム：業務機能・仕様変更単位。複数アプリ間の整合性に必要な変更はまとめる。
- 機能と対応するテスト・仕様書は原則同一コミット。独立した文書・テスト改善は別コミット。
- 文書やコードの変更に付随する軽微な整形は、主たる変更と同じコミットに含める。例えば、一覧への項目追加に伴う既存行の桁揃えや、変更したコードのインデント調整が該当する。整形自体が目的の変更や、主たる変更と無関係な箇所の整形は別コミットとする。

同一ファイル・同一Hunk内であっても、独立した変更は原則として分離する。必要に応じてHunk単位・行単位の部分ステージングを利用し、変更箇所の近接性やステージング操作の容易さを理由に無関係な変更をまとめない。ただし、分割によって各コミットの完結性・正常性が損なわれる場合は一体で扱う。

常設ブランチは正常性を維持する。作業ブランチの未完成コミットは許容するが統合前に整理・検証する。部分ステージング時は作業ツリー全体のテスト結果がコミット単体の正常性を保証しないことに注意する。

## 6. マージ・履歴管理

| 統合方向                          | 基本方式                           |
| --------------------------------- | ---------------------------------- |
| 作業 → main（Main-only）          | Fast-forward (`--ff-only`)         |
| 作業 → develop                    | Fast-forward (`--ff-only`)         |
| develop / hotfix / release → main | Merge Commit (`--no-ff`)           |
| main → develop                    | Fast-forward、不可ならMerge Commit |

分岐した場合は自分専用の作業ブランチをRebaseしてから再検証する。共有作業ブランチや分岐履歴を残す大規模変更にはMerge Commitを利用できる。Squashは試行錯誤の整理に限定し、常設ブランチ間では使用しない。Pull Requestは任意（共同開発・大規模変更では推奨）。

公開済みmain/developの履歴書き換え・Force Pushは禁止。未公開履歴のAmendは必要時のみ。自分専用の作業ブランチの公開済み履歴を変更する場合は利用者・リモート状態を確認し、通常の--forceではなく--force-with-leaseを使用する。公開済み変更の取消は原則Revert。

リリースマージ：`chore(release): v2.1.0をリリース`。同期マージ：`chore(merge): 本番リリースの変更を反映`。通常マージはGit自動生成形式を許容。

## 7. リリース管理

| 対象                    | 方針                                                             |
| ----------------------- | ---------------------------------------------------------------- |
| dotfiles / テンプレート | コミット履歴。タグは任意。SemVer原則不要                         |
| 業務システム            | SemVer、Annotated Tag、GitHub Releases、成果物保存、本番反映記録 |

業務システムでは機能、データ形式、アプリ間・外部連携、業務プロセスを互換性の判断対象とする。初回基準以降、非互換変更はMAJOR、互換性ある機能追加はMINOR、互換性ある不具合修正・本番反映を伴う内部改善・依存更新はPATCH。複数変更は最大の影響を採用。docs/style/test/ci等の非本番変更のみなら原則リリースしない。実際に新規本番リリースする場合は未使用の番号を割り当てる。コミットTypeは判断材料であり最終判断は手動。

package.json / package-lock.jsonのバージョンをリリース番号と同期する（npm利用プロジェクト）。タグ `vMAJOR.MINOR.PATCH` は本番反映・確認後に該当mainコミットへ作成しPushする。公開タグの変更・削除・番号再利用は禁止（削除は例外的な管理事故対応を除く）。GitHub Release名はタグと同一。CHANGELOG.mdは原則作らずリリースノートで代替。ビルド済みJS/CSS等を保存し、通常の生成物はGit管理しない。機密情報や保存先のアクセス権を確認する。

### 7.1. v1からv2への移行

v1は現行稼働システム（JavaScript）。v2はTypeScript、esbuild、kintone-dts-gen、REST API Client、共通処理、品質・Git管理を刷新する後継システム。移行中は `2.0.0-dev.0` に固定し、プレリリースタグは原則不要。v2.0.0は既存機能の移植・リファクタリングと同等性検証を完了した最初の本番リリース。新規業務機能・仕様変更は原則その後。世代番号として2.0.0を起点とする（内部刷新自体がSemVerの非互換変更を意味するわけではない）。以後SemVerを適用する。v1は既存番号を尊重し、未設定なら確認済み稼働版を1.0.0の基準候補とする。過去のリリースに根拠のないタグを付けない。

移行期間中のv1修正は記録し、v2への影響を確認して必要な変更をTSで実装する。機械的なマージ/Cherry-pickは前提としない。必要時に `Refs: kintone-v1@<commit-hash>` を記載する。初回本番切替前に反映漏れと既存機能の同等性を確認する。

## 8. 品質管理・自動化

v2・テンプレートはTypeScript/vtsls、ESLint、Prettier、esbuild、mise/npm、Neovimの編集中診断・保存時整形を継続する。

コミット・Push前は変更内容に応じて必要な確認を実施する。作業ブランチの統合前には `npm run check` とプロジェクトが定義する開発・テスト環境向けビルドを必須とする。

本番リリース前は `npm ci`、`npm run check` およびプロジェクトが定義する本番環境向けビルドを実施する。ビルドコマンド・成果物の出力先は各プロジェクトの開発手順に従う。開発・テスト環境向けの成果物を本番環境へ反映しない。

開発環境と本番環境で必要な動作確認を実施する。v2の初回リリースではv1との機能同等性テストを必須とする。

dotfilesは対象ツールの起動・動作・バージョン等を確認する。v1には既存環境に適したチェックを適用する。

| 状態           | 対象                                                                                                 |
| -------------- | ---------------------------------------------------------------------------------------------------- |
| 採用・継続     | Git CLI、lazygit、gitsigns、既存npmスクリプト、czg、commitlint、Git標準のHooks、npm version、Git Tag、GitHub Releases |
| 任意           | Gitのコミットテンプレート                                                                                              |
| 保留           | GitHub Actions（優先候補）、Vitest、git-cliff、gh、リリース用スクリプト                                                  |
| 現時点で不採用 | Commitizen、Husky、lint-staged、semantic-release、release-please、自動本番デプロイ                                    |

czg・commitlint・Git Hooksはdotfilesの共通環境に集約し、miseで管理するNode.jsを使用する。`core.hooksPath` はグローバル設定とし、リポジトリごとのHook複製や専用管理ツールは導入しない。グローバル設定は規約の適用範囲外のリポジトリにも影響するため、独自のHookや規約を持つリポジトリは競合に注意する。

規約違反・チェック漏れ・環境依存・デグレード・共同開発・リリース負荷が生じた際に再検討する。詳細は [運用手順](git-operations.md)。

## 9. 参考

- https://www.conventionalcommits.org/ja/v1.0.0/
- https://semver.org/lang/ja/
- https://git-scm.com/docs/git-merge
- https://git-scm.com/docs/git-rebase
- https://git-scm.com/docs/git-tag
- https://git-scm.com/docs/githooks
- https://commitlint.js.org/
- https://cz-git.qbb.sh/cli/
- https://docs.github.com/ja/repositories/releasing-projects-on-github/about-releases
