# macOS 開発環境 構築・管理ガイド

## 1. 概要

Apple Silicon 搭載 Mac における開発環境の構成と、新しい Mac へのセットアップ手順をまとめる。

設定ファイルは `~/dotfiles` で Git 管理し、Homebrew・mise・各種プラグインマネージャを利用して環境を構築する。

構築後の定期アップデート・障害対応については、[開発環境メンテナンス手順書](docs/maintenance.md) を参照する。

Claude Code の導入・設定・運用については、[Claude Codeの導入・設定・運用](docs/claude-code.md) を参照する。

**基本方針**

- **設定ファイルの一元管理**：各ツールの設定を dotfiles で Git 管理する。
- **自動セットアップ**：`setup.sh` からアプリ・開発ツールと一部のプラグインを導入する。
- **バージョン管理**：Neovim と Node.js は mise で完全固定バージョンとして管理する。
- **プラグイン管理**：プラグイン本体は Git 管理せず、各パッケージマネージャで復元する。
- **シンプルな構成**：GNU Stow などは使用せず、シンボリックリンクで設定を共有する。

旧 Neovim（Packer）との並行運用は終了しており、現在は LazyVim を標準の Neovim 環境として使用する。

---

## 2. 開発環境の構成

### 2.1 主要ツール

| 分類                    | ツール                     | 管理方法              |
| ----------------------- | -------------------------- | --------------------- |
| ターミナル              | WezTerm Nightly            | Homebrew              |
| シェル                  | zsh / fish                 | macOS 標準 / Homebrew |
| シェルプロンプト        | Tide                       | Fisher                |
| エディタ                | Neovim + LazyVim           | mise / lazy.nvim      |
| AI 開発支援             | Claude Code                | Homebrew Cask         |
| ファイルマネージャ      | Yazi                       | Homebrew              |
| Yazi プラグイン・Flavor | Ya                         | `package.toml`        |
| 言語ランタイム          | Node.js                    | mise                  |
| CLI ツール              | fzf、ripgrep、lazygit など | Homebrew              |
| コミットメッセージ      | czg・commitlint            | npm（共通環境）       |
| LSP・Formatter          | LSP サーバー・Formatter    | Mason                 |
| 構文解析 CLI            | Tree-sitter CLI            | Homebrew              |
| 構文解析パーサー        | Tree-sitter                | Neovim 側の設定       |

その他の Homebrew パッケージは `Brewfile` で管理する。

### 2.2 Neovim・Node.js のバージョン

グローバル設定は `~/.config/mise/config.toml` に定義する。現在のバージョンは [config.toml](.config/mise/config.toml) を参照する。

- Neovim・Node.js は完全固定バージョンで管理する。
- npm は Node.js 付属版を利用する。
- プロジェクト固有のバージョンは、各プロジェクトの `mise.toml` で管理する。

例えば、`kintone-v1` プロジェクトでは Node.js `20.15.1` を使用する。

プロジェクトの設定ファイルは dotfiles とは別に、各プロジェクトの Git リポジトリで管理する。

### 2.3 シェルの起動構成

通常のターミナル起動時は、zsh から fish に切り替える。

```text
WezTerm
  └── zsh
       ├── ~/.zprofile
       │    └── HomebrewのPATH・環境変数を設定
       │
       └── ~/.zshrc
            └── exec fish
                 └── ~/.config/fish/config.fish
```

各設定ファイルの役割は以下のとおり。

| ファイル                       | 役割                     |
| -------------------------- | ---------------------- |
| `.zprofile`                | Homebrew の PATH・環境変数設定 |
| `.zshrc`                   | zsh の初期設定と fish への切り替え |
| `.config/fish/config.fish` | fish の各種設定             |

`.zprofile` では `brew shellenv` を使用し、Homebrew の PATH を設定する。また、`HOMEBREW_NO_AUTO_UPDATE=1` を指定する。

`.zshrc` では対話モードの場合に `exec fish` を実行する。

---

## 3. dotfiles のディレクトリ構成

```text
~/dotfiles/
├── .gitignore
├── .zprofile
├── .zshrc
├── Brewfile
├── commitlint.config.mjs
├── commit-scopes.json
├── README.md
├── setup.sh
├── .claude/
│   ├── settings.json
│   ├── CLAUDE.md
│   ├── keybindings.json
│   ├── rules/
│   │   └── termaid.md
│   └── skills/
│       └── commit-plan/
│           └── SKILL.md
├── docs/
│   ├── claude-code.md
│   ├── commit-reference.md
│   ├── git-operations.md
│   ├── git-policy.md
│   ├── lazyvim-plugin-management.md
│   ├── maintenance.md
│   └── yazi-setup.md
└── .config/
    ├── fish/
    │   ├── config.fish
    │   ├── fish_plugins
    │   └── functions/
    │       ├── czg.fish
    │       └── ide.fish
    │
    ├── git/
    │   ├── ignore
    │   ├── hooks/
    │   │   └── commit-msg
    │   └── commitlint/
    │       ├── commitlint.config.mjs
    │       ├── common-scopes.json
    │       ├── load-scopes.mjs
    │       ├── package.json
    │       ├── package-lock.json
    │       └── tests/
    │           └── load-scopes.test.mjs
    │
    ├── mise/
    │   └── config.toml
    │
    ├── nvim/
    │   ├── init.lua
    │   ├── lazy-lock.json
    │   ├── lazyvim.json
    │   └── lua/
    │       ├── config/
    │       └── plugins/
    │
    ├── wezterm/
    │   └── wezterm.lua
    │
    └── yazi/
        ├── init.lua
        ├── yazi.toml
        ├── keymap.toml
        ├── theme.toml
        └── package.toml
```

ドキュメントは原則として `docs/` に集約し、フラットな構成で管理する。
リポジトリ全体の概要はルートの `README.md` に記載し、`.config/` は各ツールの設定ファイルを配置する領域とする。Claude Code のユーザー共通設定・開発規約・自作スキルは `.claude/` で管理する。commitlint・czg の共通環境と Git Hooks は `.config/git/` で管理し、npm の依存パッケージ実体（`node_modules/`）は Git 管理しない。

### シンボリックリンク

ホームディレクトリには、以下の8つのシンボリックリンクを作成する。

```text
~/.config                    -> ~/dotfiles/.config
~/.zprofile                  -> ~/dotfiles/.zprofile
~/.zshrc                     -> ~/dotfiles/.zshrc
~/.claude/settings.json      -> ~/dotfiles/.claude/settings.json
~/.claude/CLAUDE.md          -> ~/dotfiles/.claude/CLAUDE.md
~/.claude/keybindings.json   -> ~/dotfiles/.claude/keybindings.json
~/.claude/rules              -> ~/dotfiles/.claude/rules
~/.claude/skills/commit-plan -> ~/dotfiles/.claude/skills/commit-plan
```

`~/.claude/` と `~/.claude/skills/` は実ディレクトリとして維持する。`rules/` はディレクトリ全体を、自作スキルはスキルごとにリンクする。履歴・認証情報・Auto Memory などの実行時データは Git 管理しない。

これにより、各ツールの設定は dotfiles 内のファイルを直接参照する。

シンボリックリンクは `setup.sh` で作成するため、通常は手動操作を必要としない。

---

## 4. 新しい Mac へのセットアップ

### 4.1 前提条件

- Apple Silicon 搭載 Mac
- インターネット接続が利用できること
- Git が利用できること
- `~/dotfiles` にリポジトリをクローンすること
- Homebrew は未インストールを想定
- 第3章に示したリンク作成先は未作成を想定
- `~/.claude/` と `~/.claude/skills/` はそれぞれ未作成、または既存の実ディレクトリを想定

Git が利用できない場合は、必要に応じて Xcode Command Line Tools を導入する。

### 4.2 dotfiles のクローン

GitHub から dotfiles をクローンする。

```zsh
git clone <リポジトリURL> ~/dotfiles
```

`<リポジトリURL>` は、自身の dotfiles リポジトリの URL に置き換える。

### 4.3 セットアップスクリプトの実行

```zsh
zsh ~/dotfiles/setup.sh
```

`setup.sh` は次の処理を順番に実行する。

| 順序 | 処理                                            |
| ---- | ----------------------------------------------- |
| 1    | Homebrew のインストール                         |
| 2    | Brewfile によるアプリ・CLI ツールのインストール |
| 3    | dotfiles のシンボリックリンク作成               |
| 4    | mise による Neovim・Node.js のインストール      |
| 5    | Fisher 本体・fish プラグインの復元              |
| 6    | Yazi プラグイン・Flavor の復元                  |
| 7    | LazyVim プラグインの復元                        |
| 8    | commitlint・czg の導入と Git Hooks の設定       |

**Homebrew**

未インストールの場合のみ、公式インストーラーを実行する。インストール後は、同じスクリプト内で `brew shellenv` を実行して PATH を有効化する。

**Brewfile**

```zsh
brew bundle install --file="$HOME/dotfiles/Brewfile" --no-upgrade
```

Brewfile に定義されたアプリ・CLI ツールを導入する。

**シンボリックリンク**

次のいずれかに該当する場合は、リンクを作成する前に中断する。

- リンク元が存在しない。
- リンク作成先にファイル、ディレクトリ、シンボリックリンク（リンク切れを含む）のいずれかが存在する。
- `~/.claude/` または `~/.claude/skills/` がすでに存在し、実ディレクトリではない（シンボリックリンクを含む）。

`~/.claude/` と `~/.claude/skills/` は、未作成の場合のみ作成する。既存の実ディレクトリ内のデータは維持する。

**mise**

```zsh
cd "$HOME"
mise install
```

Git 管理済みの `~/.config/mise/config.toml` に従って Neovim と Node.js をインストールする。

**Fisher**

Fisher が利用できない場合は、公式配布元から関数を取得して fish セッション内で読み込む。その後、`fisher update` を実行し、`fish_plugins` に登録された Fisher 本体とプラグインを導入する。

初回導入処理は [setup.sh](setup.sh) に含まれるため、通常は手動で Fisher をインストールする必要はない。

**Yazi**

```zsh
ya pkg install
```

`package.toml` に記録されたプラグインと Flavor を復元する。

**LazyVim**

```zsh
mise exec -- nvim --headless "+Lazy! restore" +qa
```

`lazy-lock.json` に基づいて Neovim のプラグインを復元する。

**commitlint・czg・Git Hooks**

mise で管理する Node.js を使用し、`.config/git/commitlint/package-lock.json` に基づいて `npm ci --ignore-scripts` で共通環境の依存パッケージを復元する。Scope 読み込み処理のテストと Hook の実行権限を確認した後、`core.hooksPath` のグローバル設定を `~/.config/git/hooks` に設定する。

既存のグローバル Hook 設定が別のパスを指している場合は、上書きせず中断する。日常の利用方法やリポジトリ固有の Scope 定義は [Git運用手順書](docs/git-operations.md) を参照する。

### 4.4 セットアップ時の注意事項

`setup.sh` は、新しい Mac への初回セットアップを対象としている。

- 既存環境の移行やバックアップは行わない。
- 既存の設定ファイルは上書きしない。
- セットアップ失敗時の自動ロールバックは行わない。
- `setup.sh` を繰り返し実行する運用は想定していない。
- Tide の外観設定は自動復元しない。

Homebrew の初回導入時には、管理者パスワードの入力や Command Line Tools のインストールが必要になる場合がある。

各管理ツールのバージョン管理方式や配布状況により、別の Mac で同一バージョンの環境を完全に再現できるとは限らない。詳細は[開発環境メンテナンス手順書](docs/maintenance.md#5-障害対応復旧方針)を参照する。

---

## 5. プラグイン管理と復元

### 5.1 Neovim：lazy.nvim

Neovim のプラグインは lazy.nvim で管理する。

| 対象                           | 管理方法         |
| ------------------------------ | ---------------- |
| プラグイン設定                 | `lua/plugins/`   |
| LazyVim Extras                 | `lazyvim.json`   |
| プラグインのリビジョン         | `lazy-lock.json` |
| インストール済みプラグイン本体 | Git 管理対象外   |

`lazy-lock.json` を Git 管理することで、別の Mac でも記録されたプラグインのリビジョンを復元できる。

プラグインの復元には `:Lazy restore` を使用する。詳細は[LazyVim プラグイン管理手順](docs/lazyvim-plugin-management.md)を参照する。

### 5.2 Neovim：Mason・Tree-sitter

LSP サーバーや Formatter は Mason、構文解析パーサーは Tree-sitter 側で管理する。

導入対象は LazyVim の標準設定、Extras、および独自設定で管理する。

`setup.sh` には Mason パッケージや Tree-sitter パーサーを個別に列挙しない。

初回起動時や対応するファイルを開いた際に自動インストールが行われる想定だが、すべての導入が初回起動だけで完了するとは限らない。

新しい Mac では `:Mason` や Tree-sitter の状態を確認する。

なお、`lazy-lock.json` は Mason の外部ツールや Tree-sitter パーサーのバージョンを固定するものではない。

### 5.3 fish：Fisher

fish のプラグインと Fisher 本体は Fisher で管理する。

管理対象の一覧は [fish_plugins](.config/fish/fish_plugins) に記録する。Fisher 本体も `jorgebucaran/fisher` として登録し、自己管理する。Tide の `@v6` 指定は維持する。

Fisher 本体およびプラグインの実体は Git 管理対象外とする。`fish_plugins` はコミットハッシュを記録するロックファイルではない。

初回導入は `setup.sh` で行う。Tide の外観設定は、必要に応じて初回セットアップ後に手動で実行する。

```fish
tide configure
```

### 5.4 Yazi：パッケージマネージャ

Yazi のプラグインと Flavor は `package.toml` で管理する。

`plugins/` および `flavors/` の実体は Git 管理せず、次のコマンドで復元する。

```zsh
ya pkg install
```

プラグインを更新する場合は、`package.toml` の変更を Git に反映する。詳細は[Yazi セットアップ手順](docs/yazi-setup.md)を参照する。

### 5.5 Claude Code：termaid

Claude Code の回答に含まれる Mermaid 図を WezTerm 上で表示するため、termaid を使用する。`setup.sh` は設定とルールのリンクを作成するが、termaid 本体のインストールは行わない。

新しい Mac では [termaid の導入・復元手順](docs/claude-code.md#54-termaidによる図解表示) に従って導入状態を確認し、未導入の場合のみ手動でインストールする。更新は [個別アップデート手順](docs/maintenance.md#44-termaidの個別アップデート) に従う。

---

## 6. セットアップ後の動作確認

### 6.1 Homebrew

```zsh
brew --version
brew bundle check --no-upgrade --file="$HOME/dotfiles/Brewfile"
```

### 6.2 シンボリックリンク

```zsh
ls -ld ~/.config ~/.zprofile ~/.zshrc
ls -ld ~/.claude ~/.claude/settings.json ~/.claude/CLAUDE.md ~/.claude/keybindings.json ~/.claude/rules
ls -ld ~/.claude/skills ~/.claude/skills/commit-plan
```

第3章に示したすべてのリンクが `~/dotfiles` 内の対応するファイル・ディレクトリを参照し、`~/.claude/` と `~/.claude/skills/` が実ディレクトリであることを確認する。

### 6.3 mise・Neovim・Node.js

プロジェクト固有の設定の影響を避けるため、dotfiles ディレクトリで確認する。

```zsh
cd ~/dotfiles
mise ls
nvim --version
node --version
npm --version
mise which nvim
mise which node
```

Neovim・Node.js が `~/.config/mise/config.toml` に記録されたバージョンであり、npm が Node.js 付属版であることを確認する。

通常のシェルからコマンドが見つからない場合は、mise の PATH・有効化設定を確認する。

### 6.4 fish・Yazi

fish では次のコマンドで Fisher 本体とプラグイン一覧を確認する。

```fish
fisher --version
fisher list
type -p fisher
```

Yazi のパッケージ一覧は次のコマンドで確認する。

```zsh
ya pkg list
```

### 6.5 LazyVim

```zsh
nvim
```

起動後、必要に応じて以下を確認する。

- `:Lazy`：プラグインの状態
- `:Mason`：LSP・Formatter のインストール状態
- `:checkhealth`：Neovim 環境の診断

TypeScript・JavaScript・Lua・Markdown などのファイルを開き、LSP や Tree-sitter の動作を確認する。

### 6.6 Claude Code

```zsh
claude --version
```

作業対象のディレクトリで `claude` を起動し、初回はアカウントにログインする。設定・開発規約・独自ルールの読み込み、権限と Sandbox の状態、termaid による図の表示を確認する。詳細は [Claude Codeの導入・設定・運用](docs/claude-code.md) を参照する。

[commit-plan の動作確認](docs/claude-code.md#55-commit-planの利用と動作確認) に従い、dotfiles 以外のリポジトリでも自作スキルを呼び出せることを確認する。

### 6.7 commitlint・czg・Git Hooks

新しい fish セッションで確認する。

```fish
cd ~/dotfiles/.config/git/commitlint
npm ls --depth=0
npm test
czg --version
git config --show-origin --show-scope --get core.hooksPath
```

依存パッケージが導入され、Scope 読み込み処理のテストが成功し、共通 Hook の参照先が `~/.config/git/hooks` であることを確認する。対話入力と Hook の動作確認は [Git運用手順書](docs/git-operations.md) および [開発環境メンテナンス手順書](docs/maintenance.md) に従う。

---

## 7. 日常の管理・メンテナンス

設定ファイルは `~/dotfiles` 内で編集し、Git にコミットする。

ブランチ戦略、コミットメッセージ、コミット粒度、マージ戦略、リリース管理などの Git 運用については、以下の共通ドキュメントに従う。これらは dotfiles、開発テンプレート、業務システムに共通して適用する。

- [Git運用規約](docs/git-policy.md)：Git 運用の基本方針・規約
- [Git運用手順書](docs/git-operations.md)：日常開発・リリース・障害復旧の手順
- [コミットメッセージリファレンス](docs/commit-reference.md)：コミットメッセージの分類・記述例

通常のコミットには `czg` を使用し、共通の Git Hook で commitlint による検証を行う。共通 Scope は dotfiles、リポジトリ固有 Scope は各リポジトリで管理する。グローバル Hook 設定は他のリポジトリにも影響するため、独自の Hook や検証規約との競合に注意する。

Homebrew パッケージの追加・削除に伴う構成変更は `Brewfile` に反映する。

定期アップデート、更新後の動作確認、臨時メンテナンス、障害対応・復旧方針については、[開発環境メンテナンス手順書](docs/maintenance.md) を参照する。`setup.sh` は定期アップデートには使用しない。

---

## 8. 補足

### 旧 Neovim 環境について

以前使用していた Packer ベースの Neovim と、`NVIM_APPNAME=nvim-lazyvim` を使用する並行運用は終了した。

現在は標準の `nvim` コマンドで LazyVim を起動する。

そのため、旧 `lvim` エイリアスや `nvim-lazyvim` ディレクトリはセットアップ対象に含めない。

### 新しい Mac での動作検証について

現行 Mac では、`setup.sh` の zsh 構文チェック、`Brewfile` の依存関係チェック、および Fisher の導入部分の fish 構文チェックを実施済み。

Fisher の初回導入処理は、一時的な XDG ディレクトリを使用した環境で実動作を検証済み。

commitlint・czg の設定連携、Scope 読み込み処理のテスト、グローバル設定を使用した Git Hook の起動についても現行 Mac で確認済み。

ただし、新しい Mac に対する `setup.sh` の一括実行は未検証である。初回構築後は、各ツールのインストール状態と動作を確認する。

---

## 9. 最短セットアップ手順

新しい Apple Silicon Mac では、基本的に次の2ステップで環境を構築する。

**1. dotfiles をクローン**

```zsh
git clone <リポジトリURL> ~/dotfiles
```

**2. setup.sh を実行**

```zsh
zsh ~/dotfiles/setup.sh
```

セットアップ後、新しいターミナルを起動し、必要なツールとプラグインの動作を確認する。

Claude Code の初回ログインは手動で行い、[5.5 Claude Code：termaid](#55-claude-codetermaid) に従ってプラグインの導入状態を確認する。Tide の外観設定など、個人環境に依存する項目は必要に応じて手動で調整する。
