# 開発環境メンテナンス手順書

> 定期アップデートの初回実動作検証結果および障害対応・復旧方針を反映済み。

## 定期アップデート早見表

週1回を目安に、上から順に実施する。確認・コミットの詳細は第3章を参照する。

| 順序 | 対象                 | 主な操作                                                                                                                                  |
| ---- | -------------------- | ----------------------------------------------------------------------------------------------------------------------------------------- |
| 0    | 事前確認             | `cd ~/dotfiles`、`git status -sb`                                                                                                         |
| 1    | Homebrew             | `brew update`、WezTermのMultiplexer終了・残存確認、`brew upgrade --cask --greedy-latest`、WezTerm起動・接続確認、`brew upgrade --formula` |
| 2    | mise                 | `mise upgrade --global --bump`                                                                                                            |
| 3    | commitlint・czg      | `npm outdated`、必要に応じてバージョン指定で更新、`npm audit`、`npm test`                                                                 |
| 4    | LazyVim・Tree-sitter | `:Lazy check`、`:Lazy update`、再起動                                                                                                     |
| 5    | Mason                | `:MasonUpdate`、`:Mason` → `C` → `U`、再起動                                                                                              |
| 6    | Fisher               | `fisher update`                                                                                                                           |
| 7    | Yazi                 | `ya pkg upgrade`                                                                                                                          |
| 8    | 最終確認             | `git status -sb`、`git push`                                                                                                              |

早見表は更新順序を確認するためのものであり、動作確認を省略して連続実行するためのものではない。Claude Codeを含むCaskの更新可否は3.2に従って事前に判断し、更新保留中のCaskがある場合は一括更新を行わない。

## 1. 概要

### 1.1 目的

macOS上の共通開発環境を継続的に更新し、正常動作を維持する。各管理ツールの標準機能を利用し、更新作業と設定管理を簡潔に保つ。

### 1.2 対象範囲

| 管理ツール                | 更新対象                                                                       |
| ------------------------- | ------------------------------------------------------------------------------ |
| Homebrew                  | Formula・Cask、mise、fish、Tree-sitter CLI、WezTerm、Claude Code、Yazi・Yaなど |
| Claude Code CLI           | termaid（Claude Codeプラグイン。個別更新は4.4を参照）                          |
| mise                      | グローバルのNeovim・Node.js（付属npmを含む）                                   |
| lazy.nvim                 | LazyVim・関連プラグイン、Tree-sitterパーサーのビルド処理                       |
| Mason                     | Registry、LSPサーバー、Formatterなど                                           |
| Fisher                    | Fisher本体、fishプラグイン                                                     |
| Ya                        | Yaziプラグイン・テーマ                                                         |
| npm（共通ツール専用環境） | commitlint・czgおよびその依存パッケージ                                        |

macOS本体、業務システム固有のNode.jsバージョン、業務プロジェクトのnpm依存パッケージは対象外とする。共通開発ツール専用のnpm環境は更新対象とするが、npmグローバルパッケージの独立した更新工程は設けない。

## 2. 運用方針

### 2.1 更新頻度・実施条件

- 週1回を目安に手動で実施する。曜日・日時は固定しない。
- 業務状況を優先し、動作確認の時間が確保できるときに実施する。
- セキュリティ修正、不具合修正、必要な新機能などは臨時更新で対応する。
- 独自の自動更新・通知・一括実行スクリプトは導入しない。各ツールの既存の標準機能は維持する。

### 2.2 バージョン管理方針

| 対象            | 方針                                                                                                          |
| --------------- | ------------------------------------------------------------------------------------------------------------- |
| Homebrew        | Formula・Caskが提供するバージョンを利用                                                                       |
| termaid         | Marketplaceの自動更新を無効にし、差分を確認して手動更新する。バージョンは固定しない                           |
| mise            | Neovim・Node.jsを完全固定し、更新時に `--bump` を指定                                                         |
| npm             | Node.js付属版を利用                                                                                           |
| LazyVim         | 原則として対象ブランチの最新コミット。LazyVim内部の互換性制約は維持し、個別制約は明確な理由がある場合のみ設定 |
| Mason           | Registryが提供するバージョンを利用                                                                            |
| Fisher          | 自己管理。tideの `@v6` 指定を維持                                                                             |
| Yazi            | `package.toml` にリビジョン・ハッシュを記録し、原則として更新可能な状態を維持                                 |
| commitlint・czg | 直接依存パッケージのバージョンを完全固定し、package-lock.json で依存関係を管理                                |

### 2.3 Git管理方針

Git運用の基本方針、コミットメッセージ、コミット粒度などについては、[Git運用規約](git-policy.md) に従う。コミットメッセージの具体的な記述方法は、[コミットメッセージリファレンス](commit-reference.md) を参照する。

| 管理ファイル                               | 更新時の扱い                               |
| ------------------------------------------ | ------------------------------------------ |
| `Brewfile`                                 | 通常の更新では変更しない                   |
| `.claude/settings.json`                    | 設定を変更した場合のみコミット             |
| `.claude/rules/termaid.md`                 | 出力規則を変更した場合のみコミット         |
| `.config/mise/config.toml`                 | バージョン変更時にコミット                 |
| `.config/nvim/lazy-lock.json`              | プラグイン更新時にコミット                 |
| `.config/fish/fish_plugins`                | 管理対象の変更時にコミット                 |
| `.config/yazi/package.toml`                | パッケージ更新時にコミット                 |
| `.config/git/commitlint/package.json`      | 依存パッケージのバージョン変更時にコミット |
| `.config/git/commitlint/package-lock.json` | 依存関係の変更時にコミット                 |

外部ツールやプラグインの実体は各管理ツールに任せる。Fisher本体およびFisherのインストール記録（`fisher_records`）もGit管理外とする。設定ファイルは引き続きGit管理する。

動作確認後、管理対象ごとに差分をコミットする。miseとLazyVimはMason更新後の総合動作確認を終えてから個別にコミットする。更新に直接伴う設定の互換性対応は、関連する更新と同一コミットに含めてもよい。独立した設定変更は分けてコミットする。pushは最終工程でまとめて行う。

commitlint・czgの依存パッケージの実体（`node_modules/`）はGit管理外とする。設定・Scope定義・読み込み処理・テスト・Git HooksはGit管理する。

### 2.4 バックアップ・クリーンアップ方針

定期更新時の追加バックアップは原則行わない。Homebrewの自動クリーンアップは標準動作のままとし、`HOMEBREW_NO_INSTALL_CLEANUP` は設定しない。

miseの自動クリーンアップも標準動作のままとする。更新前のバージョンは標準で24時間の猶予期間を経て自動削除の対象となるため、長期保持は保証されない（3.3参照）。

不要なパッケージや旧バージョンの明示的な削除は通常の更新と分離する。復旧が必要になった場合は状況に応じて個別対応する。Git管理情報だけでは外部ツールの完全な復元は保証されない。

## 3. 定期アップデート手順

### 3.1 事前確認

iTerm2またはmacOS標準のターミナルを起動し、WezTermのすべてのタブ・ペインで作業中のファイルを保存し、実行中の作業を終了してからWezTerm GUIを終了する。Multiplexerサーバーは3.2で終了する。サーバーの終了により保持されているタブ・ペイン・シェルセッションが失われるため、必要な作業を残さない。Caskの更新後にWezTermへ切り替え、以降の作業はWezTermで実施する。

プロジェクト固有のmise設定の影響を避けるため、以降のシェル操作は原則としてdotfilesディレクトリで実施する。

```fish
cd ~/dotfiles
git status -sb
```

- [ ] 作業ツリーがクリーンである。
- [ ] Multiplexer内を含むすべての作業を保存・終了し、Neovim・YaziおよびWezTerm GUIを終了した。
- [ ] Claude Codeの作業セッションを終了した。
- [ ] 業務上重要な作業の途中ではない。
- [ ] 更新後の動作確認を行う時間が確保できる。

未コミットの変更がある場合は先に内容を整理する。以降のコマンドは1行ずつ実行し、結果を確認する（コードブロックをまとめて貼り付けない）。エラーが発生した場合は残りの操作を続行せず、原則として次の工程に進む前に原因を調査する。

### 3.2 Homebrew

#### 更新対象の確認

```fish
brew update
brew outdated --cask --greedy-latest
brew outdated --formula
```

#### Caskのアップデート

iTerm2またはmacOS標準のターミナルで実行する。WezTerm Nightlyのような `latest` 指定のCaskも更新対象に含める。Caskによっては自動更新型など、通常の更新対象外になるものがある。

Claude Code（`claude-code@latest`）もCaskで管理する。更新前に[公式リリース情報](https://github.com/anthropics/claude-code/releases)を確認し、権限・Sandbox・設定の互換性に影響する変更を確認する。更新するかどうかは人間が判断する。

WezTerm GUIを終了してもローカルMultiplexerサーバーが残る場合がある。旧サーバーと更新後のGUIの通信プロトコルの不一致を防ぐため、現在のユーザーのサーバーを終了する。

```fish
pkill -TERM -u (id -u) -x wezterm-mux-server
ps -axo pid,ppid,etime,command | grep '[w]ezterm'
```

終了対象が存在しない場合、`pkill` は終了ステータス1を返すことがある。残存確認で何も表示されないことを確認する（`grep` の終了ステータス1は正常）。プロセスが残る場合や終了処理で異常が発生した場合は原因を確認し、Caskの更新へ進まない。

更新を保留するCaskがない場合は、従来どおり一括更新する。

```fish
brew upgrade --cask --greedy-latest
```

Claude Codeなどの更新を保留する場合は、この一括更新を実行しない。`brew outdated --cask --greedy-latest` の結果を確認し、更新するCaskだけを明示して実行する。例えばWezTerm Nightlyのみを更新する場合は次のとおり。

```fish
brew upgrade --cask --greedy-latest wezterm@nightly
```

その他のCaskも必要に応じて個別に指定する。Claude Codeの更新を保留している間は `claude-code@latest` を指定しない。

更新処理の完了後、WezTermを起動する。

```fish
open -a WezTerm
```

WezTerm内で確認する。

```fish
wezterm --version
wezterm cli list
```

設定の読み込み、ターミナル操作、Multiplexerへの接続に問題がないことを確認する。正常であれば別のターミナルを終了し、以降はWezTermで作業する。

#### Formulaのアップデート

WezTerm内で実行する。

```fish
cd ~/dotfiles
brew upgrade --formula
```

#### 更新結果・動作確認

```fish
brew outdated --cask --greedy-latest
brew outdated --formula
brew bundle check --no-upgrade --file="$HOME/dotfiles/Brewfile"
brew doctor
```

```fish
brew --version
mise --version
fish --version
tree-sitter --version
yazi --version
wezterm --version
claude --version
```

- [ ] 更新処理にエラーがない。
- [ ] Brewfileの必要なパッケージが導入されている。
- [ ] `brew doctor` の警告を確認した（実害のない警告は許容する）。
- [ ] WezTermなど主要ツールが正常に起動する。

Claude Codeの更新を保留した場合は、バージョンが意図せず変わっていないことを確認する。保留中のCaskが更新候補に残ることは異常としない。

Formulaの更新後、新しいWezTermタブでfishセッションを開き、`cd ~/dotfiles` で作業を継続する。通常はBrewfileの変更・コミットは不要。

#### Claude Codeの更新後の動作確認

Claude Codeを更新した場合は、検証用リポジトリ `~/develop/workspace/claude-code-sandbox` で起動し、次の項目を確認する。

- [ ] `claude --version` と正常起動・ログイン状態（`/status`）。
- [ ] ユーザー設定、共通開発規約（`/memory`）、Permission Rules（`/permissions`）、Sandbox（`/sandbox`）の状態。
- [ ] 変更内容に応じた代表的な読み取り・編集承認・Git更新拒否・ダミー機密ファイルの保護。
- [ ] ルールの読み込みやフックの動作に影響する変更がある場合は、[termaidの動作確認](claude-code.md#54-termaidによる図解表示)を行う。
- [ ] 保留していたSandbox内HTTPSの問題を再確認する。

必要に応じて検証用リポジトリの既存テストを利用する。全項目の網羅的な回帰テストを毎回実施する必要はなく、更新内容とリスクに応じて確認範囲を判断する。未解決の問題は成功と扱わず、制限を緩和して回避しない。詳細は [Claude Codeの導入・設定・運用](claude-code.md) を参照する。設定・規約に実際の変更がある場合のみ差分を確認し、Gitに反映する。

### 3.3 mise・Neovim・Node.js

#### 更新対象の確認

```fish
mise outdated --global --bump
```

#### アップデート

```fish
mise upgrade --global --bump
```

グローバル設定の固定バージョンを更新する。プロジェクト固有の設定・ロックファイルは更新対象外とする。`--inactive` は指定しない。なお、現在の公式仕様では `--global` はシステム設定も対象に含むため、そのような設定を追加した場合は更新対象を確認する。

#### バージョン範囲を制限したアップデート

互換性の問題や既知の不具合などにより最新版への更新を見送る場合は、メジャーまたはマイナーバージョンを指定して更新範囲を制限する。

##### 更新先の確認

```fish
mise latest node@26
mise latest neovim@0.12
```

##### 更新内容の事前確認

```fish
mise upgrade --global --bump --pin --dry-run node@26 neovim@0.12
```

##### アップデート

事前確認で意図した更新先になっていることを確認した後、実行する。

```fish
mise upgrade --global --bump --pin node@26 neovim@0.12
```

- `--bump`: 設定ファイルのバージョン指定を更新する。
- `--pin`: 解決されたバージョンを完全固定形式で記録する。
- `--dry-run`: 実際の更新を行わず、更新内容を確認する。

バージョン指定は例示であり、更新時点の利用バージョンと互換性情報に応じて決定する。Node.jsはメジャーバージョンを維持し、Neovimはマイナーバージョンまで維持する例である。更新対象を限定する場合は、対象ツールのみを指定する。

更新後もconfig.tomlの完全固定指定を維持する。

#### 更新結果・動作確認

```fish
mise ls
nvim --version
node --version
npm --version
mise which nvim
mise which node
git diff -- .config/mise/config.toml
```

- [ ] Neovim・Node.jsのバージョンが意図どおり更新された。
- [ ] config.tomlの完全固定指定が維持されている。
- [ ] Neovimが起動する。

npm本体の独立した更新は行わない。旧バージョンの保持はmiseの標準動作に任せる。標準設定では更新前のバージョンは24時間の猶予期間を経て、その後のmise実行時に自動削除の対象となる。追跡済みの他の設定で必要とされるバージョンは削除対象から除外される。`upgrade.auto_prune` や保持期間の設定は変更せず、通常更新で `mise prune` は実行しない。業務プロジェクトで必要なバージョンが利用できることを確認する。詳細な互換性確認とGitコミットは3.6で実施する。

### 3.4 commitlint・czg

#### 更新対象の確認

```fish
cd ~/dotfiles/.config/git/commitlint
npm ls --depth=0
npm outdated --depth=0
```

直接依存パッケージのバージョンは完全固定しているため、`Latest` 列を基準に更新候補を確認する。更新候補がある場合、`npm outdated` が終了ステータス1を返すことは異常としない。

公式リリース情報を確認し、Node.jsの対応バージョン、設定形式、検証ルール、対話入力への影響を確認する。更新可否は人間が判断する。

#### アップデート

更新するパッケージとバージョンを明示して実行する。commitlintのCLIと設定パッケージは、互換性を確認した上で原則として同時に更新する。

以下の `X.Y.Z` は採用する実際のバージョンに置き換える。

```fish
npm install --save-dev --save-exact --ignore-scripts \
    '@commitlint/cli@X.Y.Z' \
    '@commitlint/config-conventional@X.Y.Z'
```

czgを更新する場合：

```fish
npm install --save-dev --save-exact --ignore-scripts 'czg@X.Y.Z'
```

更新時は完全固定指定を維持し、インストールスクリプトを実行しない。更新候補がない場合や更新を保留する場合は、インストール操作を省略する。

#### 更新結果・動作確認

```fish
npm ls --depth=0
npm audit
npm install-scripts ls
npm test
npm run --silent commitlint -- --version
czg --version
```

- [ ] 依存パッケージのバージョンが意図どおりである。
- [ ] 脆弱性の検出結果を確認した。
- [ ] 未確認のインストールスクリプトがない。
- [ ] Scope読み込み処理のテストがすべて成功する。
- [ ] commitlint・czgが正常に起動する。

Node.jsまたはcommitlintを更新した場合は、共通Git Hookの動作も確認する。

```fish
cd ~/dotfiles
set -l message_file (mktemp -t commitlint-hook)
printf '%s\n' 'chore(commitlint): 動作確認' > "$message_file"
git hook run commit-msg -- "$message_file"
echo $status
rm -f "$message_file"
```

終了ステータス0であることを確認する。

czgを更新した場合は、対話入力とNeovimとの連携を確認する。Node.js・Neovimや関連設定の変更時も、影響範囲に応じて確認する。

対話入力だけを確認する場合は、dotfilesのルートで次のコマンドを実行する。

```fish
cd ~/dotfiles
czg --allow-empty --dry-run
```

Scope候補の表示、Longer descriptionの質問の省略、コミットメッセージの生成結果を確認する。最終確認画面で中止し、検証用のコミットは作成しない。

`--dry-run` ではNeovimの自動起動や編集後の検証を確認できない。コミットの確定・中止を含む一連の動作を確認する場合は、一時的なGitリポジトリを使用する。

```fish
set -g czg_test_dir (mktemp -d)
git init -q -b main "$czg_test_dir"
cp ~/dotfiles/commitlint.config.mjs ~/dotfiles/commit-scopes.json "$czg_test_dir/"
cd "$czg_test_dir"
git rev-parse --show-toplevel
git status -sb
```

一時的なGitリポジトリに移動していることを確認してから、`czg --allow-empty` を実行する。Typeに `chore`、Scopeに `commitlint` を選択し、正常なメッセージの作成・編集・確定を確認する。必要に応じて異常系も確認する。

- [ ] Longer descriptionの質問が省略される。
- [ ] 最終確認で `y` を選択するとNeovimが起動する。
- [ ] Header・Footerが正しく引き継がれる。
- [ ] Bodyの入力・編集が正常に行える。
- [ ] `:wq` で正常なコミットが成立し、編集内容を `git log -1 --format=%B` で確認できる。
- [ ] Neovim上でHeaderの末尾に句点（`。`）を追加した場合、commitlintの検証でコミットが拒否される。
- [ ] `:cq` でコミットを中止できる。
- [ ] 規約違反や中止の場合、HEADが変化しない。

全項目の詳細な回帰テストを毎回実施する必要はなく、更新内容と影響範囲に応じて確認する。検証終了後はdotfilesへ戻り、作成した一時ディレクトリのパスを確認して削除し、`czg_test_dir` を解除する。

#### Gitコミット

```fish
cd ~/dotfiles
git diff --check
git diff -- .config/git/commitlint/package.json .config/git/commitlint/package-lock.json
```

依存関係に差分があり、正常動作を確認できた場合のみ実行する。

```fish
git add .config/git/commitlint/package.json .config/git/commitlint/package-lock.json
git diff --cached --check
git diff --cached --stat
czg
```

コミットメッセージの例：

`chore(commitlint): commitlintとczgのバージョンを更新`

更新に伴う互換性対応がある場合は、関連する設定変更を同一コミットに含めてもよい。

### 3.5 LazyVim・Tree-sitter

#### 更新対象の確認

Neovim内で実行する。

```vim
:Lazy check
```

更新候補を確認する。重要な変更や互換性への影響が疑われる場合は、変更履歴や公式リリース情報も確認する。

#### アップデート

```vim
:Lazy update
```

更新およびビルド処理の完了を確認し、Neovimを再起動する。

nvim-treesitterの更新時はLazyVimのビルド処理によるパーサー更新を利用する。通常は `:TSUpdate` を別途実行しない。必要な場合は4.3を参照する。

#### 更新結果・動作確認

- [ ] プラグインの更新・ビルド処理にエラーがない。
- [ ] Neovimの再起動後に正常に操作できる。
- [ ] Tree-sitterのハイライトが正常に表示される。

```fish
git -C ~/dotfiles diff -- .config/nvim/lazy-lock.json
```

詳細な動作確認とGitコミットは3.6で実施する。詳細なプラグイン管理については[LazyVimプラグイン管理手順](lazyvim-plugin-management.md)を参照する。

### 3.6 Mason

#### Registryの更新

Neovim内で実行する。

```vim
:MasonUpdate
```

Registryの更新完了を確認する。Masonプラグインの更新とは別に、Registryを明示的に更新する。

#### 外部ツールのアップデート

```vim
:Mason
```

管理画面で次のキーを順に操作する。

| キー | 操作                                   |
| ---- | -------------------------------------- |
| `C`  | 更新候補を確認し、確認処理の完了を待つ |
| `U`  | インストール済みパッケージを一括更新   |

すべての更新が完了し、インストールエラーがないことを確認してNeovimを再起動する。

#### Neovim関連の総合動作確認

- [ ] Neovimの起動・終了、テーマ・背景透過、キーマップ。
- [ ] Snacksの検索・Explorer、Git関連機能。
- [ ] blink.cmpの補完、LSPの定義ジャンプ。
- [ ] JavaScript・TypeScriptのvtsls、ESLint診断・保存時自動修正、Prettier整形。
- [ ] Lua、Markdown、JSON、YAML、TOMLのLSPおよび対象言語のフォーマット。
- [ ] Tree-sitterのハイライト、md-render.nvimのMarkdown表示。
- [ ] 必要に応じて既存業務プロジェクト内でも動作を確認する（依存パッケージは更新しない）。

#### Gitコミット

総合動作確認の完了後、ターミナルで差分を確認する。

```fish
cd ~/dotfiles
git status -sb
git diff --check
git diff -- .config/mise/config.toml .config/nvim/lazy-lock.json
```

miseの設定に差分がある場合のみ実行する。

```fish
git add .config/mise/config.toml
git diff --cached --check
git diff --cached --stat
git commit -m "chore(mise): NeovimとNode.jsのバージョンを更新"
```

LazyVimのロックファイルに差分がある場合のみ実行する。

```fish
git add .config/nvim/lazy-lock.json
git diff --cached --check
git diff --cached --stat
git commit -m "chore(nvim): LazyVimおよび関連プラグインを更新"
```

互換性対応などで設定を変更した場合は、差分を確認して適切な単位でコミットする。Mason外部ツールのみの更新では通常コミット不要。

### 3.7 Fisher

#### アップデート

```fish
fisher update
```

Fisher本体と `fish_plugins` に登録されているプラグインを一括更新する。tideの `@v6` 指定は維持する。

#### 更新結果・動作確認

```fish
fisher --version
fisher list
```

新しいfishセッションを開いて確認する。

- [ ] 起動時エラーがなく、tideのプロンプトが正常に表示される。
- [ ] `Ctrl + R` による履歴検索、`Ctrl + Alt + F` によるファイル検索が動作する。
- [ ] 括弧・引用符の自動補完とペアの削除が動作する。
- [ ] miseのPATH設定が正常に機能する。

```fish
git -C ~/dotfiles diff -- .config/fish/
```

Fisher本体はGit管理外のため、通常の更新ではコミット不要。`fish_plugins` は実際のコミットを記録するロックファイルではない。管理ファイルや自作設定に変更がある場合のみコミットする。

### 3.8 Yazi

#### アップデート

Yaziを終了した状態で実行する。

```fish
ya pkg upgrade
```

#### 更新結果・動作確認

```fish
yazi --version
ya --version
yazi
```

- [ ] 起動時にエラー・非推奨警告がない。
- [ ] smart-enterによるファイル・ディレクトリ操作。
- [ ] full-borderの罫線表示とtokyo-nightテーマ。
- [ ] 画像・PDFのプレビュー、カスタムキーマップ。

非推奨警告や設定APIの変更があった場合は、公式ドキュメント・変更履歴を確認し、必要な設定修正と再検証を行う。

#### Gitコミット

```fish
cd ~/dotfiles
git status -sb
git diff --check
git diff -- .config/yazi/
```

差分があり、正常動作を確認できた場合のみ実行する。

```fish
git add .config/yazi/package.toml
git diff --cached --check
git diff --cached --stat
git commit -m "chore(yazi): プラグインおよびテーマを更新"
```

更新に伴う設定の互換性対応がある場合は、関連ファイルも明示的にステージングし、同一コミットに含めてもよい。コミットメッセージは実際の変更内容に合わせる。

### 3.9 最終確認・Git push

```fish
cd ~/dotfiles
git status -sb
git diff --check
git diff --stat
git diff --cached --check
git diff --cached --stat
```

- [ ] 各工程の更新・動作確認が完了している。
- [ ] 意図しない変更がなく、必要なコミットが完了している。
- [ ] 未解決のエラーがない。

```fish
git push
git status -sb
```

pushが正常終了し、作業ツリーがクリーンで、追跡ブランチに対する未送信コミットがないことを確認する。

## 4. 臨時メンテナンス

### 4.1 個別アップデート

必要なツールだけを更新する場合の例。依存関係を確認し、更新後は対象機能と関連機能を検証する。WezTermを個別更新する場合も、3.1・3.2に従ってGUIとMultiplexerサーバーを終了し、別のターミナルから実行する。更新後の起動・接続確認も同様に行う。

| 対象             | コマンド・操作例                                         |
| ---------------- | -------------------------------------------------------- |
| Homebrew Formula | `brew upgrade --formula fish`                            |
| WezTerm Nightly  | `brew upgrade --cask --greedy-latest wezterm@nightly`    |
| Claude Code      | `brew upgrade --cask --greedy-latest claude-code@latest` |
| termaid          | [4.4の手順](#44-termaidの個別アップデート)に従う         |
| Neovim           | `mise upgrade --global --bump neovim`                    |
| Node.js          | `mise upgrade --global --bump node`                      |
| Neovimプラグイン | `:Lazy update md-render.nvim`                            |
| Masonパッケージ  | `:Mason` で対象を選択して `c`、`u`                       |
| Fisher本体       | `fisher update jorgebucaran/fisher`                      |

Claude Codeの個別更新は、更新保留を解除した場合に限り実施する。事前にセッションを終了し、公式リリース情報の確認と更新後の動作確認は3.2に従う。

### 4.2 不要なパッケージ・ファイルの整理

通常の週次更新には含めない。必要になった場合だけ実施する。

| 操作                     | 削除対象の確認                                         | 実行コマンド                                                   |
| ------------------------ | ------------------------------------------------------ | -------------------------------------------------------------- |
| Homebrewの整理           | `brew cleanup --dry-run`                               | `brew cleanup`                                                 |
| 不要な依存関係           | `brew autoremove --dry-run`                            | `brew autoremove`                                              |
| Brewfileにないパッケージ | `brew bundle cleanup --file="$HOME/dotfiles/Brewfile"` | `brew bundle cleanup --force --file="$HOME/dotfiles/Brewfile"` |
| miseの未使用バージョン   | `mise prune --dry-run`                                 | `mise prune`                                                   |
| miseの個別バージョン     | `mise ls`                                              | `mise uninstall ツール@バージョン`                             |
| 不要なNeovimプラグイン   | `:Lazy` のClean対象を確認                              | `:Lazy clean`                                                  |

削除対象を必ず確認する。特にmiseの旧Node.jsは業務プロジェクトで使用している可能性があるため、グローバル設定にないことだけで不要と判断しない。

### 4.3 ヘルスチェック・診断

| コマンド                            | 用途                                     |
| ----------------------------------- | ---------------------------------------- |
| `brew doctor`                       | Homebrewの環境診断（通常更新でも実施）   |
| `brew linkage --test`               | ライブラリ参照の破損確認（必要時のみ）   |
| `mise doctor`                       | miseの環境診断                           |
| `:checkhealth`                      | Neovim全体の診断                         |
| `:checkhealth vim.treesitter`       | Tree-sitterの診断                        |
| `:TSUpdate`                         | パーサーの手動更新・自動更新失敗時の対応 |
| `:checkhealth mason`                | Masonの診断                              |
| `:checkhealth vim.lsp` / `:LspInfo` | LSPの状態確認                            |
| `:MasonLog`                         | Masonのログ確認                          |

`brew linkage --test` の実行によってHomebrewのdeveloper modeが自動的に有効化される場合がある。通常は実行不要。診断前に `brew developer state` で状態を確認し、無効だったものが有効化された場合は診断後に元へ戻す。

```fish
brew developer off
brew developer state
```

### 4.4 termaidの個別アップデート

週次の一括更新には含めない。Claude Codeの作業セッションを終了し、以下の操作は同じfishセッションで1つずつ実施する。

#### 更新前の確認

```fish
cd ~/dotfiles
git status -sb
claude plugin list --json
```

`termaid@termaid` の `scope` が `user` であることを確認し、現在の `version` と `installPath` を控える。[Marketplaceの定義](https://github.com/fasouto/termaid/blob/main/.claude-plugin/marketplace.json)で取得先が `fasouto/termaid` の `claude-plugin` ブランチであることを確認する。取得先が変わっている場合は手順を見直す。

更新候補を一時ディレクトリに取得し、コミットとバージョンを控える。`read` の入力時は、それぞれ更新前・更新後の `installPath` の値を引用符なしで貼り付ける。

```fish
set termaid_review_dir (mktemp -d)
git clone --depth 1 --branch claude-plugin --single-branch \
    https://github.com/fasouto/termaid.git "$termaid_review_dir"
git -C "$termaid_review_dir" rev-parse HEAD
cat "$termaid_review_dir/.claude-plugin/plugin.json"
read -P '更新前のinstallPath > ' termaid_before
diff -ru -x .git -x .in_use "$termaid_before" "$termaid_review_dir"
echo $status
```

`diff` の終了ステータスは0が一致、1が差分あり、2以上がエラーを示す。差分がなければ更新を省略し、一時ディレクトリを片付ける。差分がある場合は、特に `hooks/hooks.json` の実行コマンド、呼び出すスクリプト、セッションヒント、外部通信やファイル操作の変更を確認する。確認できない変更やエラーがあれば更新を保留する。

#### アップデート

更新すると判断した場合のみ、termaidのMarketplace情報を更新し、ユーザースコープのプラグインを指定して更新する。各コマンドの結果を確認し、失敗した場合は中断する。

```fish
env CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1 claude plugin marketplace update termaid
env CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1 claude plugin update termaid@termaid --scope user
```

#### 更新結果・動作確認

レビュー後に配布元のブランチが更新される可能性がある。新しいセッションを開始する前に、更新後の `version` と `installPath` を確認し、取得済みの更新候補と照合する。

```fish
claude plugin list --json
read -P '更新後のinstallPath > ' termaid_after
diff -qr -x .git -x .in_use "$termaid_review_dir" "$termaid_after"
echo $status
git diff -- .claude/settings.json .claude/rules/termaid.md
```

- [ ] バージョンが想定どおりで、照合結果に差分やエラーがない。不一致の場合は利用を保留し、5.8に従う。
- [ ] 設定に意図しない変更がない。対応図種や構文に変更があれば [termaid.md](../.claude/rules/termaid.md) を見直す。
- [ ] [Claude Codeの導入・設定・運用の5.4](claude-code.md#54-termaidによる図解表示)に従い、検証用リポジトリで動作確認を行う。

調査が不要になったら `$termaid_review_dir` のパスと内容を確認し、今回作成した一時ディレクトリのみを削除する。

## 5. 障害対応・復旧方針

障害発生時は、障害の内容と発生時の環境に応じて、個別に対応方法を検討する。

各管理ツールの標準機能を利用する運用としているため、更新前の環境を完全に再現できるとは限らない。復旧時は、以下の管理対象ごとの特性と制約を考慮する。

### 5.1 Homebrew

Homebrewはローリングリリース方式を採用しており、任意の旧バージョンへの復元を前提としていない。

- Formulaは依存関係を含めて管理されるため、個別のバージョン復元や更新前の環境全体の再現が困難な場合がある。
- Caskは更新時に旧アプリケーションが置き換えられるため、旧バージョンの保持は保証されない。
- 旧バージョンが必要な場合は、配布状況や依存関係を確認して個別に対応する。

#### WezTerm

Nightly固有の機能を利用するため、Nightly版を採用している。過去のNightlyビルドを取得できるとは限らないため、不具合発生時は修正版の提供状況、旧ビルドの取得可否、設定の互換性を考慮して対応する。

復旧が困難な場合は、一時的にiTerm2などの代替ターミナルを利用する。

#### Claude Code

Caskで管理する本体の旧バージョンへの復元は保証されない。Git管理する設定・開発規約は履歴から復元できるが、本体との互換性や端末ローカルのデータの復元は別途考慮する。障害時は利用を中断し、既存のセキュリティ設定を緩和せず個別に対応する。

### 5.2 mise

Git管理されたバージョン指定を基に、Neovim・Node.jsを旧バージョンへ復元できる。ただし、自動クリーンアップによって削除済みの場合は、配布元からの再取得が必要となる。

Node.js本体の復元は、追加でインストールしたグローバルnpmパッケージの復元を保証するものではない。

### 5.3 LazyVim・Tree-sitter

Git管理された `lazy-lock.json` を利用して、プラグインを過去のコミットへ復元できる。

ただし、Neovim本体、Tree-sitter CLI、言語別パーサー、Mason管理の外部ツールは別に管理されているため、関連する管理対象とのバージョン整合性を考慮する必要がある。

復元方法は[プラグイン管理手順](lazyvim-plugin-management.md)を参照する。

### 5.4 Mason

外部ツールのバージョンはGit管理していない。旧バージョンへの復元には、対象バージョンの特定と配布元からの取得可否の確認が必要となる。

### 5.5 Fisher

`fish_plugins` では個別のコミットハッシュによる固定を行っていないため、設定ファイルを復元しても更新前の状態は再現されない場合がある。

旧バージョンへの復元が必要な場合は、タグやコミットを個別に特定する。

### 5.6 Yazi

Git管理された `package.toml` のリビジョン情報を利用して、プラグイン・テーマを復元できる。

ただし、Homebrewで管理するYazi本体との互換性は別途考慮する必要がある。

### 5.7 commitlint・czg

Git管理された `package.json` と `package-lock.json` を正常動作していた状態へ復元することで、依存パッケージの環境を再構築できる。

復元後は以下を実行する。

```fish
cd ~/dotfiles/.config/git/commitlint
npm ci --ignore-scripts
npm test
```

ただし、Node.jsと依存パッケージのバージョン互換性や配布元からの再取得可否は別途考慮する。

復旧後はcommitlint・czgの起動、Neovimとの連携および共通Git Hookの動作を3.4に従って確認する。検証エラーを回避する目的で検証ルールやGit Hooksを安易に無効化しない。

### 5.8 termaid

更新後に問題が発生した場合は、Claude Codeのバージョン、termaidの更新前後のバージョン、確認したコミットおよび差分をもとに原因を切り分ける。必要に応じて `claude plugin disable termaid@termaid --scope user` で無効化し、`.claude/settings.json` の差分を確認する。

dotfilesから復元できるのは設定とルールであり、旧バージョンのプラグイン本体を再取得できるとは限らない。無効化した場合は原因を解消し、ソースを確認したうえで `claude plugin enable termaid@termaid --scope user` で再有効化する。再導入と動作確認は[termaidの導入・復元手順](claude-code.md#54-termaidによる図解表示)に従う。

## 6. 関連ドキュメント

### 6.1 既存ドキュメント

- [macOS 開発環境 構築・管理ガイド](../README.md)
- [LazyVimプラグイン管理手順](lazyvim-plugin-management.md)
- [Yaziセットアップ手順](yazi-setup.md)
- [Claude Codeの導入・設定・運用](claude-code.md)
- [Git運用規約](git-policy.md)
- [Git運用手順書](git-operations.md)
- [コミットメッセージリファレンス](commit-reference.md)

### 6.2 公式ドキュメント

- [Homebrew Manual](https://docs.brew.sh/Manpage)
- [Homebrew Bundle](https://docs.brew.sh/Brew-Bundle-and-Brewfile)
- [Claude Code Plugin CLI](https://code.claude.com/docs/en/plugins/cli-reference)
- [mise upgrade](https://mise.jdx.dev/cli/upgrade.html)
- [mise outdated](https://mise.jdx.dev/cli/outdated.html)
- [LazyVim](https://www.lazyvim.org/)
- [lazy.nvim](https://lazy.folke.io/)
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter)
- [Mason](https://github.com/mason-org/mason.nvim)
- [Fisher](https://github.com/jorgebucaran/fisher)
- [Yazi CLI](https://yazi-rs.github.io/docs/cli/)
- [npm outdated](https://docs.npmjs.com/cli/commands/npm-outdated)
- [npm ci](https://docs.npmjs.com/cli/commands/npm-ci)
- [commitlint](https://commitlint.js.org/)
- [czg](https://cz-git.qbb.sh/cli/)
