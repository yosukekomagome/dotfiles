# Claude Codeの導入・設定・運用

## 1. 概要

Claude Codeは、既存の開発環境を維持したまま、コードの調査、設計・実装の検討、コードの作成・修正、品質チェックおよびレビューを支援するために導入する。

開発は人間主導とし、要件、業務仕様、設計方針、重要な技術的判断および最終的な品質責任は人間が担う。高度な自律実行や大規模な自動化を目的とせず、必要な作業を人間の判断と承認のもとで進める。

| ツール            | 役割                                                       |
| ----------------- | ---------------------------------------------------------- |
| WezTerm / fish    | ターミナル環境・人間によるコマンド実行                     |
| Neovim / LazyVim  | コードの閲覧・編集・保存時の整形とESLint修正               |
| LazyGit / Git CLI | 人間によるGit操作                                          |
| Claude Code       | コード調査・計画・実装・検証・レビュー支援                 |
| ChatGPT           | 技術調査・要件整理・設計相談・計画レビュー・運用方針の検討 |

## 2. インストール・初期設定

### 2.1. インストール

Claude CodeはHomebrew Caskで管理する。`Brewfile` に `cask "claude-code@latest"` を登録しているため、通常は [README.md](../README.md) に記載された環境構築手順でインストールする。

Claude Codeのみを新規インストールする場合は、以下を実行する。

```fish
brew install --cask claude-code@latest
claude --version
```

### 2.2. ログイン・基本設定

対象のプロジェクトディレクトリで `claude` を起動し、初回は案内に従ってClaudeアカウントでログインする。Claude Proを利用し、APIキーによる従量課金を前提としない。

モデルはOpus、EffortはHighを基本とする。ThemeはAuto、Auto Compactは有効とする。通常の環境構築ではdotfilesから設定を復元し、同じ設定を手動で作り直さない。

具体的な設定値は [settings.json](../.claude/settings.json) を正とする。モデルのバージョンや利用可能な機能は更新に伴って変わるため、必要に応じて実行環境で確認する。

新しいMacでのtermaidの導入状態と動作は [5.4. termaidによる図解表示](#54-termaidによる図解表示) に従って確認する。

### 2.3. 基本操作

| 操作                               | 用途                              |
| ---------------------------------- | --------------------------------- |
| `claude`                           | 新規セッションの開始（標準設定）  |
| `claude --permission-mode plan`    | Plan Modeでの開始                 |
| `claude -c --permission-mode plan` | 直近のセッションをPlan Modeで再開 |
| `/status`                          | 実行環境・設定の確認              |
| `/model`・`/effort`                | モデル・Effortの確認や変更        |
| `/permissions`・`/sandbox`         | 権限・Sandboxの確認               |
| `/memory`                          | 開発規約・Auto Memoryの確認       |
| `/skills`                          | スキルの一覧・呼び出し設定の確認  |
| `/context`・`/usage`               | コンテキスト・利用状況の確認      |
| `/exit`                            | セッションの終了                  |

設定変更を伴う操作は、dotfilesで管理している設定への影響を確認してから行う。

### 2.4. キー操作

Neovimに近い操作感とするため、入力欄はVimモードを標準とする。

- Vimモードの影響は主にプロンプト入力欄の編集に限られる。
- INSERTモードからは `Esc`、`Ctrl+[` に加えて `jj`でNORMALモードに戻る。
- 補完候補・選択リスト・許可確認では `Ctrl+j`・`Ctrl+k` で次・前の項目へ移動する。
- WezTermのLeaderキー（`Ctrl+t`）と重なるため、ToDo表示の切り替えは `Ctrl+x t` を使用する。

具体的な設定値は [settings.json](../.claude/settings.json) の `editorMode`・`vimInsertModeRemaps` および [keybindings.json](../.claude/keybindings.json) を正とする。

## 3. 設定ファイルの管理

### 3.1. ディレクトリ構成

```text
~/dotfiles/
├── .claude/
│   ├── settings.json
│   ├── CLAUDE.md
│   ├── keybindings.json
│   ├── rules/
│   │   └── termaid.md
│   └── skills/
│       └── commit-plan/
│           └── SKILL.md
├── Brewfile
└── setup.sh

~/.claude/
├── settings.json    -> ~/dotfiles/.claude/settings.json
├── CLAUDE.md        -> ~/dotfiles/.claude/CLAUDE.md
├── keybindings.json -> ~/dotfiles/.claude/keybindings.json
├── rules            -> ~/dotfiles/.claude/rules
├── skills/
│   ├── commit-plan  -> ~/dotfiles/.claude/skills/commit-plan
│   └── その他の実行時データ
├── plugins/
└── その他の実行時データ
```

`~/.claude/` と `~/.claude/skills/` は実ディレクトリとして維持する。`setup.sh` は上記3ファイル、`rules/`、各自作スキルのディレクトリへのシンボリックリンクを絶対パスで作成する。

| ファイル                              | 役割                                          |
| ------------------------------------- | --------------------------------------------- |
| `.claude/settings.json`               | Claude Codeの動作設定・権限・セキュリティ設定 |
| `.claude/CLAUDE.md`                   | ユーザー共通の開発規約・行動規範              |
| `.claude/keybindings.json`            | Claude Codeのキーバインド                     |
| `.claude/rules/termaid.md`            | termaidで表示するMermaid図の出力規則          |
| `.claude/skills/commit-plan/SKILL.md` | コミットプランとメッセージの作成手順          |
| 各プロジェクトの `CLAUDE.md`          | プロジェクト固有の指示・正式文書への参照先    |

### 3.2. セットアップ・変更管理

新規環境では [README.md](../README.md) のセットアップ手順に従う。`setup.sh` はリンク元の存在および既存ファイルとの衝突を事前に確認する。既存ファイルを上書きせず、既存リンクがある状態での再実行も前提としない。

`rules/` はディレクトリ全体をリンクしているため、ルールの追加時にリンクを増やす必要はない。自作スキルを追加する場合は、`.claude/skills/<スキル名>/SKILL.md` を配置し、[setup.sh](../setup.sh) の `link_targets` に `.claude/skills/<スキル名>` を追加する。既存環境では同名の項目がないことを確認し、新しいスキルのリンクだけを作成する。

設定や自作スキルを変更する場合はdotfiles側の実体を編集する。Claude Codeの設定操作によって実体が更新される場合もあるため、変更後はGit差分を確認する。

通常の運用では `settings.local.json` を追加せず、既存の管理構成を維持する。

### 3.3. Git管理の対象

dotfilesの `.claude/` 配下では、`settings.json`、`CLAUDE.md`、`keybindings.json`、`rules/` および自作スキルを置く `skills/` をGit管理する。機密情報や端末固有の設定は配置しない。

`~/.claude/skills/` 内の `synced/` や `.trash/` は端末側に残し、dotfilesには含めない。

`~/.claude/plugins/` 配下のプラグイン本体やキャッシュ、`~/.claude.json`、セッション履歴、Auto Memory、認証情報、ログ、計画ファイル、バックアップなどはGit管理しない。

自動生成される `.claude/.cc-writes/` はグローバルGit除外設定で管理対象から外す。具体的な除外設定は [リポジトリの.gitignore](../.gitignore) および [グローバルGit除外設定](../.config/git/ignore) を参照する。

## 4. セキュリティ・権限管理

### 4.1. 制御の構成

| 制御             | 役割                                                                   |
| ---------------- | ---------------------------------------------------------------------- |
| Permission Rules | Claude Codeのツール実行に対する許可・承認・拒否                        |
| Sandbox          | 主にBashおよび子プロセスのファイルアクセス・ネットワークアクセスの制限 |
| CLAUDE.md        | 人間主導の開発、承認、作業範囲、制限の迂回禁止などの行動規範           |

これらを組み合わせて運用する。CLAUDE.mdは技術的なアクセス制御ではなく、Permission RulesやSandboxの代替とはしない。

### 4.2. Permission Mode・承認方針

Manual Mode（`defaultMode: "default"`）を標準とする。通常の読み取りは許可された範囲で行い、ファイル編集・作成、コマンド実行、外部通信は設定に従って人間が承認する。

- 承認要求では対象ファイル、コマンド、実行目的を確認する。
- 原則として今回の操作のみを許可し、永続的な許可や全編集の許可は安易に追加しない。
- 複雑な調査・設計・計画には必要に応じてPlan Modeを利用する。
- Plan Modeは計画ファイルの作成などの例外があるため、全ファイルへの完全な書き込み禁止とはみなさない。
- 権限によって拒否された操作は別の手段で迂回しない。必要な場合は人間が対応する。

Auto Modeを標準運用には採用しない。

### 4.3. Permission Rules・Sandbox

Permission Rulesでは、代表的なGit参照コマンドおよび正式文書の読み取りを許可し、Git更新操作や機密情報へのアクセスを拒否する。Edit・Writeは承認対象とする。

Gitの更新操作は人間が行う。参照機能を含むGitサブコマンドでも、更新機能を持つものは拒否対象となる場合がある。

Sandboxは有効とし、Sandbox内であっても通常の権限確認を維持する。Sandboxが利用できない場合は制限なしで処理を継続せず、Sandbox外でのコマンド実行も許可しない。

具体的な許可・拒否パターンとSandbox設定は [settings.json](../.claude/settings.json) を参照する。これらの設定はすべての間接的なアクセス経路やGit更新を完全に遮断することを保証するものではない。

### 4.4. 機密情報・プライバシー

環境変数ファイル、認証情報、APIキー、トークン、秘密鍵などをClaude Codeに意図的に取得・出力・記録・送信させない。必要な認証操作などは人間が対応する。セッションログの共有も必要な範囲に限定する。

| 項目                          | 運用方針                                       |
| ----------------------------- | ---------------------------------------------- |
| Claude.ai Connectors          | 無効                                           |
| Skills・Pluginsのクラウド同期 | 無効                                           |
| Artifacts                     | 無効                                           |
| 自動エラーレポート            | 無効                                           |
| テレメトリー・Feature Flags   | 標準設定を維持                                 |
| モデル改善へのデータ利用      | 無効化する方針（アカウント側で設定を確認する） |

モデル改善へのデータ利用は [Claudeのプライバシー設定](https://claude.ai/settings/privacy) で管理する。無効化方針は確定しているが、アカウント側の実設定は未確認である。また、同期停止・自動エラーレポート無効化は設定値を確認したものであり、実通信の停止を独立に検証したものではない。

ローカルに設定や履歴を保存すること、またはモデル改善へのデータ利用を無効にすることは、AIの推論処理が端末内だけで完結することを意味しない。業務データの取り扱いは組織の情報管理規約に従う。

## 5. 開発規約・コンテキスト管理

### 5.1. CLAUDE.mdと正式文書

ユーザー共通の [CLAUDE.md](../.claude/CLAUDE.md) に共通の開発規約、Git運用の基本原則および共通文書の作業別参照方針を定義する。プロジェクト固有の `CLAUDE.md` では、固有の指示および参照するプロジェクト固有の正式文書を定義する。

kintone-v2ではプロジェクト固有の `CLAUDE.md` と設計・実装規約、開発・運用手順を同一リポジトリで管理する。kintone-ts-templateは開発環境の初期構成を提供するためのリポジトリとし、kintone-v2の開発規約・手順の参照先とはしない。kintone-v1は導入対象外とする。

正式文書を正本として一元管理する。ユーザー共通の `CLAUDE.md` には必要最小限の基本原則と参照方針を要約し、詳細な規約、設定値および操作手順を重複して転記しない。プロジェクト固有の `CLAUDE.md` に共通規約や共通文書の参照指示を重複して記載しない。対象プロジェクトのREADMEと作業に必要な正式文書を事前に参照し、指定されたローカルの正本を優先する。正式文書の読み取りには原則としてReadツールを使用する。

プロジェクト内の正式文書は作業ディレクトリ内から参照する。外部の共通規約などへのアクセスは必要なファイル単位で許可し、不要になった許可は削除する。規約・仕様・実装に矛盾がある場合や必要な文書を参照できない場合は、人間に確認する。

図解を使う場面はユーザー共通の `CLAUDE.md` に、対応図種やペイン幅を考慮した出力規則は [termaid.md](../.claude/rules/termaid.md) に定義する。Claude Codeは `~/.claude/rules/` からこのルールを自動で読み込むため、`CLAUDE.md` への明示的なインポートは行わない。

### 5.2. Auto Memory・コンテキスト

Auto MemoryおよびAuto Compactは有効とする。Auto Memoryは端末ローカルで管理する補助情報であり、正式な開発規約や業務仕様の正本とはしない。機密情報を記録せず、正式文書と矛盾する場合は正式文書を優先する。

コンテキストや利用状況は必要に応じて `/context` や `/usage` で確認する。セッションの分割・再開に関する詳細な運用は、実際の利用経験を踏まえて整備する。

### 5.3. MCP・Skills・Plugins

MCP、Skills、Pluginsは機能ごとの必要性とリスクに応じて利用を判断する。組み込みSkills・標準Pluginsを維持し、サードパーティー製プラグインの導入前には配布元、ソースコードおよび同梱フックが実行する処理を確認する。

MCPの導入時確認ではeaselを有効、computer-useおよびClaude Docsを無効としている。現在の利用可能なツールは必要に応じて `/mcp` で確認する。

### 5.4. termaidによる図解表示

サードパーティー製プラグイン [termaid](https://github.com/fasouto/termaid) をユーザースコープで利用し、Claude Codeの回答に含まれるMermaid図をWezTermのペイン内に表示する。

[settings.json](../.claude/settings.json) の `extraKnownMarketplaces` で配布元を、`enabledPlugins` でプラグインの有効化を管理する。

独自ルールとの重複を避けるため、`TERMAID_SESSION_HINT` を `off` に設定し、`SessionStart` フックによるヒントの出力を抑える。`MessageDisplay` フックによる描画は引き続き有効となる。

#### 導入・復元

`setup.sh` は設定とルールのリンクを作成する。termaid本体のインストール処理は含まない。新しいMacでは、Python 3.9以上が利用できることと、プラグインの導入状態を確認する。描画処理はプラグインに同梱されるため、termaidの単体CLIを別途インストールする必要はない。

```fish
python3 --version
claude plugin list --json
```

`termaid@termaid` が未導入の場合のみ、5.3の確認を行ったうえで以下を実行する。GitHubへのSSH接続のタイムアウトを避けるため、このコマンドに限りHTTPSを使用する。

```fish
env CLAUDE_CODE_PLUGIN_PREFER_HTTPS=1 \
    claude plugin install termaid --marketplace fasouto/termaid --scope user
```

復元時に取得するバージョンは固定されない。導入後は `claude plugin list --json` で `termaid@termaid` の `scope` が `user`、`enabled` が `true` であることを確認する。`version` と `installPath` を確認し、導入されたコードをレビューしたソースと照合する。

#### 動作確認

7.2の検証用リポジトリで新しいClaude Codeセッションを開始し、以下を確認する。

1. `/plugin` のMarketplacesでtermaidの自動更新が無効であることを確認する。
2. `/memory` に `rules/termaid.md` が表示される。
3. 「Gitの作業ディレクトリ、ステージングエリア、ローカルリポジトリの関係をMermaidのフローチャートで図解してください」と依頼し、図が表示される。
4. 「先ほどの図のMermaidソースを変更せず、言語指定が `text` のコードブロックで出力してください」と依頼し、ソースを確認できる。

図がペイン幅を超えるとソースのまま表示されることがある。描画されない場合は、ペインを広げるか、短いラベルの縦向きの図で再確認する。

### 5.5. commit-planの利用と動作確認

`commit-plan` は、未コミットの変更からコミット単位と推奨順序、日本語のコミットメッセージを提案するユーザー共通の自作スキルである。対象リポジトリのルートで `claude` を起動し、Claude Codeの入力欄で次のコマンドを引数なしで実行する。

```text
/commit-plan
```

[SKILL.md](../.claude/skills/commit-plan/SKILL.md) に実行手順と出力形式を定義する。提案の判断基準は [6.3. 品質管理・Git運用](#63-品質管理git運用) の参照先に従う。

スキルは実行時点の変更を確認して提案を返す。ファイルの変更、`czg` の起動、Gitの更新は行わない。

各案の対象箇所と分割理由を確認し、採用する案に沿って人間がステージングする。ステージした差分と提案が一致することを確認してから `czg` に入力し、必要に応じてNeovimでBodyを記述する。

#### 動作確認

1. dotfiles以外の検証用リポジトリ（[7.2. 既知の問題・制約](#72-既知の問題制約)）で新しいセッションを開始する。
2. `/skills` で `commit-plan` がユーザースコープ（`user`）かつ手動呼び出し専用（`user-only`）として表示されることを確認する。
3. 変更がない状態で `/commit-plan` を実行し、変更がない旨を報告して終了することを確認する。
4. 未コミットの変更があるリポジトリでは、`/commit-plan` の提案に変更の漏れや重複がなく、規約に沿っていることを確認する。`czg` の入力順に沿った提案と、必要な場合に別途示されるBodyを確認する。提案後も作業ツリーとステージングの状態が変わっていないことを確認する。

## 6. 開発ワークフロー

### 6.1. 役割分担

| 主体        | 主な役割                                                                    |
| ----------- | --------------------------------------------------------------------------- |
| 人間        | 要件・業務仕様・設計・重要な技術判断・承認・最終レビュー・Git更新・本番反映 |
| ChatGPT     | 技術調査・要件整理・設計相談・計画レビュー・難しい問題の検討                |
| Claude Code | コード調査・実装計画・承認済み実装・修正・品質チェック・レビュー            |

日常的な開発は人間とClaude Codeで完結させ、必要に応じてChatGPTを併用する。役割は排他的なものではなく、作業に応じて使い分ける。

### 6.2. 標準開発フロー

```text
目的・要件の明確化
        ↓
既存コードの調査・実装計画
        ↓
設計判断・実装方針の承認
        ↓
実装・修正
        ↓
品質チェック・動作検証
        ↓
差分レビュー・最終確認
        ↓
コミット単位の決定・メッセージの作成
        ↓
コミット・push（人間）
```

作業規模や影響範囲に応じて各段階を簡略化する。明確な小規模作業では独立した計画書を必須とせず、複雑な作業では事前に実装方針と影響範囲を確認する。既存の権限設定や承認方針は維持する。

検証で問題が発生した場合は根本原因を調査し、修正方針を確認・承認したうえで実装・検証に戻る。承認済みの設計方針や作業範囲を変更する場合も、改めて人間の承認を得る。

### 6.3. 品質管理・Git運用

品質管理には既存の仕組みを利用する。Neovimによる保存時の整形・ESLint修正を維持し、各プロジェクトの正式な規約に従って型チェック、Lint、書式チェック、ビルド、動作確認などを実施する。

Git差分レビューではステージング済み・未ステージング・未追跡の変更を確認対象とする。コミット単位やメッセージの検討には必要に応じて [commit-plan](#55-commit-planの利用と動作確認) を利用する。Gitの更新操作はすべて人間が行う。AIのCo-Authored-Byトレーラーは付与しない。

Git運用の共通原則と作業別の参照方針はユーザー共通の [CLAUDE.md](../.claude/CLAUDE.md) で管理する。詳細は [Git運用規約](git-policy.md)、[Git操作手順](git-operations.md)、[コミットメッセージのリファレンス](commit-reference.md) を正本として参照する。適用対象およびプロジェクト固有の例外は正式な規約に従う。

通常の作業では、変更内容に応じて必要十分な確認を行い、過剰な検証やログ取得を繰り返さない。具体的な作業別手順は、実運用で必要になった段階で整備する。

## 7. メンテナンス・既知の問題

### 7.1. メンテナンス

Claude Code本体はHomebrew Caskで更新する。termaidはMarketplaceの自動更新を無効にし、変更内容を確認してから手動で更新する。更新手順は [maintenance.md](maintenance.md) に従う。

Claude Code本体の更新前に公式リリース情報を確認し、更新後はバージョン、設定・開発規約の読み込み、権限・Sandboxの状態および必要な代表動作を確認する。回帰検証の範囲は変更内容とリスクに応じて決める。

Claude Codeの更新を保留する場合は、一括Cask更新によって意図せず更新しないように注意する。更新対象の選択および個別更新の手順は [maintenance.md](maintenance.md) に従う。

### 7.2. 既知の問題・制約

| 項目                       | 状況・対応方針                                                                                                                                                                              |
| -------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Sandbox内HTTPS通信         | 証明書検証エラーを確認。根本原因は未特定。更新後または実用上の支障が生じた場合に再調査する。TLS検証の無効化やSandboxの緩和で回避しない。                                                    |
| dotfiles内での設定読み込み | `settings.json` がユーザー設定とプロジェクト設定の両方として表示された実績がある。重複表示は許容し、管理構成は変更しない。共通 `CLAUDE.md` は導入時の確認で重複読み込みが観測されなかった。 |
| 権限・規約の検証範囲       | 代表的な読み取り・編集・Git拒否・機密保護・Sandbox動作・正式文書の参照を確認済み。ただし、追加した拒否ルールの全件検証や全アクセス経路の検証は行っていない。                                |

検証用リポジトリ `~/develop/workspace/claude-code-sandbox` を維持し、必要に応じて回帰確認に使用する。検証用の84件のユニットテストは実行成功済みだが、静的型チェックは保留している。業務プロジェクトでは既存の品質チェックを利用する。

## 8. 参考資料

### 関連ドキュメント

- [開発環境の概要・セットアップ](../README.md)
- [開発環境のメンテナンス](maintenance.md)
- [ユーザー共通開発規約](../.claude/CLAUDE.md)
- [Claude Codeの設定](../.claude/settings.json)
- [Git運用規約](git-policy.md)
- [Git操作手順](git-operations.md)
- [コミットメッセージのリファレンス](commit-reference.md)

### 公式資料

- [Claude Code Settings](https://code.claude.com/docs/en/settings)
- [Permissions](https://code.claude.com/docs/en/permissions)
- [Sandboxing](https://code.claude.com/docs/en/sandboxing)
- [Memory](https://code.claude.com/docs/en/memory)
- [MCP](https://code.claude.com/docs/en/mcp)
- [Skills](https://code.claude.com/docs/en/skills)
- [Plugins](https://code.claude.com/docs/en/plugins/install)
- [Plugin CLI](https://code.claude.com/docs/en/plugins/cli-reference)
- [Data Usage](https://code.claude.com/docs/en/data-usage)
- [Environment Variables](https://code.claude.com/docs/en/env-vars)
- [Claude Code（GitHub）](https://github.com/anthropics/claude-code)
