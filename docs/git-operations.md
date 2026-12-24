# Git運用手順

[Git運用規約](git-policy.md) に従う。コマンド例はfish/macOS向け。ブランチ名・バージョンは例示。各コマンドの成功を確認してから次へ進む。未コミット変更がある場合は退避または完了させてからブランチを切り替える。

## 1. 日常作業

Main-onlyはmain、業務システムはdevelopで作業する。変更目的ごとにステージングし、差分を確認する。

```fish
git status -sb
git diff
git add -p
git diff --cached --check
git diff --cached
czg
git push
```

新規ファイルは必要に応じて `git add <path>` で追加する。機密情報や不要な生成物がないことを確認する。Neovim/gitsigns/lazygitも利用可。通常のコミットはczgを基本とするが、定型メッセージを指定する `git commit -m` やリリース時の `git merge -m` も引き続き利用できる。

### czgによるコミットメッセージ入力

対象リポジトリのルートで差分をステージング・確認した後、`czg` を実行する。dotfilesのfish関数 `czg` が、共通環境のNode.jsとczgをAI機能なしで起動する。リポジトリの作業ディレクトリは変更しない。

共通設定の `skipQuestions` によりLonger descriptionの質問を省略する。fish関数で `GIT_EDITOR=nvim` を設定し、`--edit` を付与することで、最終確認後にNeovimを起動する。

| 入力項目              | 操作                                            |
| ----------------- | --------------------------------------------- |
| Type              | 変更内容に応じて選択する                                  |
| Scope             | 登録済み候補から1つ選択する。省略する場合は `empty` を選択する          |
| Short description | HeaderのDescriptionを日本語で簡潔に記述する                |
| Breaking Change   | 非互換変更の場合は `!` の付与を選択し、変更内容・影響を記述する            |
| Issues            | `Refs:`（参照）、`Closes:`（解決・終了）、または `skip` を選択する |
| 最終確認              | 生成されたメッセージを確認し、`y` を選択してNeovimを起動する           |

Neovimでは生成済みのHeaderと、Footerがあればその内容を確認し、必要に応じてBodyを記述する。Bodyを省略する場合もNeovimで最終的なメッセージを確認する。Header・Footerの修正が必要な場合はNeovim上で編集してよい。

- コミットを確定する場合は `:wq` で保存・終了する。
- コミットを中止する場合は `:cq` でエラー終了する。
- `:q!` はコミットの中止には使用しない。

書式・文体は [コミットメッセージリファレンス](commit-reference.md) に従う。Neovimでの編集後、共通の `commit-msg` Hookでcommitlintによる検証を行う。検証がエラーとなった場合はコミットは成立しない。エラーの内容を確認し、必要なScope定義やメッセージを修正してからやり直す。検証を回避する目的でHookを無効化しない。

対話入力だけを確認する場合は、次のコマンドを使用する。最終確認画面で中止し、検証用のコミットは作成しない。通常のコミットではこのオプションを使用しない。

```fish
czg --allow-empty --dry-run
```

`--dry-run` ではGitによるNeovimの起動・編集後の検証・コミットの確定までは確認できない。これらの動作確認は [開発環境メンテナンス手順書](maintenance.md) に従い、一時的な検証用リポジトリで行う。

### 共通設定とリポジトリ固有Scope

共通環境は `~/.config/git/commitlint/` に配置し、Hook本体は `~/.config/git/hooks/commit-msg` で管理する（実体はdotfiles）。新規環境での構築は `setup.sh`、依存パッケージの更新・復旧は [開発環境メンテナンス手順書](maintenance.md) に従う。

共通Hookは `core.hooksPath` のグローバル設定で有効化される。現在の設定を確認する場合は以下を実行する。

```fish
git config --show-origin --show-scope --get core.hooksPath
```

本環境の参照先は `$HOME/.config/git/hooks` とする。リポジトリ固有の `core.hooksPath` が設定されている場合を除き、他のリポジトリにも適用されるため、既存の独自Hookや規約との競合を確認する。Hookからmiseを起動できる環境が必要であり、GUIなどでPATHが異なる場合は実行環境を確認する。

czgが共通設定を自動探索・継承できるよう、各対象リポジトリのルートに次の `commitlint.config.mjs` を配置する。既存の設定ファイルがある場合は上書きせず、内容を確認する。共通Hookはこのファイルに依存せず共通設定を直接使用する。

```javascript
import { homedir } from "node:os";
import { join } from "node:path";

export default {
  extends: [join(homedir(), ".config/git/commitlint/commitlint.config.mjs")],
};
```

リポジトリ固有Scopeが必要な場合のみ、同じ場所に `commit-scopes.json` を配置する。以下は業務システムの定義例であり、実際の機能・構成に応じて定義する。

```json
{
  "scopes": ["store", "head-office"]
}
```

共通Scopeは重複して記載する必要はない。定義ファイルはJSON形式とし、Scope名は半角英小文字・数字を使用し、複数の語はハイフンで連結する。共通・固有Scopeは重複を除去して昇順に読み込む。固有Scope定義が存在しない場合は共通Scopeのみ利用できる。不正な定義は修正するまで設定読み込みに失敗する。

配置した設定ファイルと固有Scope定義は各リポジトリでGit管理する。Scopeの追加は履歴に残るよう、関連する変更と同時または事前に反映する。各リポジトリへのnpmパッケージの再インストールは不要。

### dotfilesの定期更新

既存のメンテナンス手順に従って更新・動作確認し、管理ツール単位でGit差分をコミットする。差分なしならコミット不要。GitのRevertは設定を戻すもので、インストール済みツールのダウングレードは別途行う。

## 2. 作業ブランチ

以下は業務システムの例。Main-onlyではdevelopをmainに置き換える。

```fish
git switch develop
git fetch origin
git merge --ff-only origin/develop
git switch -c feature/store-registration
```

開発、Atomic Commit、必要な検証を行う。統合先が更新された場合、自分専用の作業ブランチならRebaseできる。

```fish
git switch develop
git fetch origin
git merge --ff-only origin/develop
git switch feature/store-registration
git rebase develop
```

コンフリクト時は内容を確認し修正後 `git add <path>`、`git rebase --continue`。中止は `git rebase --abort`。共有ブランチは履歴を書き換えずMerge Commitを選択する。未完成コミットの整理が必要なら自分専用の作業ブランチで `git rebase -i develop`。統合後に実行される状態を検証する。

```fish
npm run check
npm run build:development
git switch develop
git merge --ff-only feature/store-registration
git push origin develop
git branch -d feature/store-registration
```

上記npmコマンドはv2/テンプレート用。dotfiles・v1では各環境に適した確認を実施する。リモート作業ブランチが不要になったら `git push origin --delete feature/store-registration`。削除前に統合済みか確認。Squashの場合は祖先関係だけでは統合を判定できないので差分を確認する。

## 3. 定期リリース

以下のnpmコマンドはkintone-v2を例とする。各プロジェクトの開発手順に従い、品質チェック・ビルドコマンドを適切に置き換える。
開発・テスト環境用の成果物と本番環境用の成果物は明確に区別する。本番リリースでは、必ず本番環境用の設定で生成した成果物を使用する。

### 3.1. 準備

本番の現行バージョン、直前の正常な成果物、アプリ設定・データのバックアップと復旧手順を確認する。作業ツリーがクリーンであることを確認する。リリース対象とバージョンを確定し、リリース完了までmainへの別の変更を避ける。

```fish
git fetch origin --tags
git switch main
git merge --ff-only origin/main
git switch develop
git merge --ff-only origin/develop
git log --oneline main..develop
git diff main develop
git tag --list
```

ローカル・リモートmainが一致していること、本番の状態と整合していることを確認する。ただし、v2の初回リリース前はmainを未リリースの基準点として扱い、現行稼働中のv1の成果物・設定・データの復旧手順を確認する。次期開発を継続する場合はdevelopから `release/v2.1.0` を作成して対象を固定する。リリース対象に未反映のhotfixがあれば取り込み、再検証する。

### 3.2. バージョン更新と検証

例：2.0.0 → 2.1.0。初回は2.0.0-dev.0 → 2.0.0。未使用番号であることを確認。

```fish
npm version 2.1.0 --no-git-tag-version

git diff --check
git diff -- package.json package-lock.json

npm ci
npm run check
npm run build:development

git add package.json package-lock.json
git diff --cached --check
git diff --cached
git commit -m 'chore(release): バージョンを2.1.0に更新'
```

開発環境で動作確認し、初回リリース前はv1とv2の機能同等性を検証する。v1では既存環境に合うコマンドに置き換える。バージョン変更前後の依存関係・差分も確認。

### 3.3. mainへの統合と成果物確定

```fish
git switch main
git merge --no-ff develop -m 'chore(release): v2.1.0をリリース'

npm ci
npm run check
npm run build:production

git status -sb
git rev-parse HEAD

node --version
npm --version
```

releaseブランチ利用時はマージ元をそのブランチに置き換える。コンフリクト解消を伴う場合は統合後の状態を改めて検証する。
プロジェクトが定義する本番用ビルドコマンドを使用し、クリーンな成果物出力先に本番用設定でビルドする。
kintone-v2では `npm run build` は `npm run build:development` の別名であり、開発環境向けビルドを行う。本番用成果物の生成には `npm run build:production` を使用する。
実際に本番へ反映するJS/CSSを保存し、コミットハッシュ、バージョン、対象アプリとの対応を記録する。開発・テスト環境向け設定や機密情報を混入させない。
本番へ反映する成果物とGitHub Releasesに保存する成果物は同一とする。必要に応じてZIP、manifest、SHA-256を作成する。

### 3.4. 本番反映と公開

本番環境への適用は手動。動作確認成功後、実際に反映したコミットを対象としてAnnotated Tagを作成する。成功前にリモートmainやタグを公開しない。

```fish
git tag -a v2.1.0 -m 'Release v2.1.0'
git push --atomic origin main v2.1.0
```

atomic pushが利用できない場合は個別Pushの結果を確認し、整合を取る。Push失敗時は本番反映済みの記録を維持し、原因を解消して公開する。タグの付け替えやForce Pushを行わない。

GitHub Releasesにタグ、同名のRelease、リリースノート、実際の本番成果物を登録する。自動生成のSource code ZIPはビルド済み成果物ではない。保存先はアクセス権・社内規程を確認する。

### 3.5. developへの同期

```fish
git switch develop
git merge --ff-only main
git push origin develop
```

Fast-forward不可の場合は状態を確認し `git merge --no-ff main -m 'chore(merge): 本番リリースの変更を反映'` を実施して検証後Pushする。releaseブランチ利用時は同期・本番確認後に削除する。

## 4. 緊急リリース

現行本番とmainが整合していることを確認する。

```fish
git fetch origin --tags
git switch main
git merge --ff-only origin/main
git switch -c hotfix/approval-error
```

修正・コミット・検証し、通常はPATCH更新（非互換変更等は影響に応じて判定）。バージョン更新手順は定期リリースと同じ。次期開発の変更は含めない。

```fish
git switch main
git merge --no-ff hotfix/approval-error -m 'chore(release): v2.1.1をリリース'
```

定期リリースと同様に、統合後のmainを基準として依存関係の再インストール、品質チェック、本番環境向けビルドを実施する。その後、本番反映、動作確認、タグ作成・Push、GitHub Releases登録を実施する。

mainをdevelopに同期する。別のreleaseブランチが進行中の場合はそこにも必要な修正を反映して検証する。バージョン情報が競合した場合は次のリリース予定番号と実際の稼働版を確認して解決する。全同期後にhotfixを削除する。

## 5. 障害復旧

- 本番反映前の失敗：タグ作成・Pushを行わない。マージ前のコミットを確認し、未公開のローカルmainだけを安全に戻す。未コミット変更・必要なコミットを退避する。公開済み履歴のReset・Force Pushは禁止。
- 本番反映中・直後の失敗：本番復旧を優先。正常版の保存成果物を再適用する。設定・データ変更が伴う場合は互換性とバックアップ、復旧手順を確認し、単純なJS差し替えで復旧可能とはみなさない。障害・復旧結果・現在稼働版を記録する。
- 公開済みリリースの不具合：旧成果物で緊急復旧可能な場合は適用し、稼働版を記録する。その後HotfixまたはRevertで新規リリースしmain/developを整合させる。タグは付け直さない。マージコミットのRevertは親の選択と再マージへの影響を確認する。

v1からv2への初回切替では、直前のv1本番成果物および設定・データ復旧手順を用意する。切替方法、v1保守終了時期は別途決定する。

## 6. リリースノートのテンプレート

```markdown
## リリース概要

## 変更内容

### Added（機能追加）

### Changed（変更・改善）

### Fixed（不具合修正）

### Breaking Changes（非互換変更）

## 本番反映情報

- 本番反映日時：
- 対象アプリ：
- 動作確認結果：
- kintoneアプリ設定の変更：
- データ移行：

## 成果物

- ビルド成果物：
- コミットハッシュ：
- Node.jsバージョン：
- npmバージョン：

## 注意事項・ロールバック
```

該当しない変更セクションは省略可。復旧で稼働版が変更された場合も、日時と結果を追記する。

## 7. コマンドリファレンス

| 操作         | コマンド                                            |
| ---------- | ----------------------------------------------- |
| 状態確認       | `git status -sb`                                |
| 未ステージ差分    | `git diff`                                      |
| ステージ済み差分   | `git diff --cached`                             |
| 差分の空白エラー確認 | `git diff --cached --check`                     |
| 部分ステージ     | `git add -p`                                    |
| コミット       | `czg`                                           |
| Hook設定確認   | `git config --show-origin --get core.hooksPath` |
| 履歴グラフ      | `git log --graph --oneline --decorate --all`    |
| リリース第一親履歴  | `git log --first-parent --oneline main`         |
| リリース間の変更   | `git diff v2.0.0 v2.1.0`                        |
| リリース間のコミット | `git log --oneline v2.0.0..v2.1.0`              |
| 過去版の確認     | `git switch --detach v2.0.0`                    |
| タグ一覧       | `git tag --list`                                |
| 公開済み変更の取消  | `git revert <commit>`                           |
| 通常のブランチ削除  | `git branch -d <branch>`                        |

履歴の書き換え、強制削除、Reset等は対象と影響を確認して実行する。作業ブランチが未統合でも upstream の関係によって削除可能な場合があるため、統合先への到達可能性を確認する。
