# LazyVim LSP管理の仕組みと使い分け

## 1. 目的・適用範囲

本書は、LazyVim環境におけるLSPの役割と、LazyVim Extras・`lsp.lua`・Masonの関係を、疑問の順を追ったQ&A形式で説明する。

- 対象：標準の `nvim` で起動するLazyVim環境
- Extrasの選択：`~/.config/nvim/lazyvim.json`
- LSPの個別設定：`~/.config/nvim/lua/plugins/lsp.lua`
- LSP本体：`~/.local/share/nvim/mason/`（Git管理外）

記載する設定状況は2026年12月28日時点のものとする。プラグインの更新・復元は[LazyVim プラグイン管理・更新・復元ガイド](lazyvim-plugin-management.md)、Masonの更新は[開発環境メンテナンス手順書](maintenance.md)を参照する。

## 2. LSPと補完の基本

### Q1. `.sh` ファイルで補完候補が出ないのはなぜか？

**A. Bash用のLSPサーバーが導入されていないため。**

補完には2つの役割が関わる。

- **blink.cmp**：候補を集めて表示する補完エンジン
- **LSPサーバー**：コードを解析し、変数・関数などの候補を提供する

blink.cmpが導入済みでも、その言語のLSPサーバーがなければ、コードの解析に基づく候補は出ない。

```mermaid
flowchart TD
    A[LSP] --> E[blink.cmp]
    B[パス] --> E
    C[スニペット] --> E
    D[バッファ内の単語] --> E
    E --> F[補完メニュー]
```

LSPがなくても、パス・スニペット・バッファ内の単語は候補になり得る。これらも含めてまったく候補が出ない場合は、LSP以外の原因も調べる。

### Q2. Bash用のLSPを入れれば、fishも補完できるか？

**A. できない。fishには専用のLSPサーバーが必要。**

LSPサーバーごとに対象のファイルタイプが決まっている。

| サーバー       | 対象ファイルタイプ   | Masonのパッケージ            |
| ---------- | ----------- | ---------------------- |
| `bashls`   | `sh`、`bash` | `bash-language-server` |
| `fish_lsp` | `fish`      | `fish-lsp`             |

設定に書くサーバー名とMasonのパッケージ名は、異なる場合がある。

### Q3. `<leader>rn` で変数をリネームできないのもLSPがないためか？

**A. そのとおり。リネームもLSPの機能である。**

`lsp.lua` では `<leader>rn` に `has = "rename"` を指定している。このため、リネームに対応したLSPが接続されたバッファでのみキーが有効になる。

`bashls` と `fish_lsp` はどちらもリネームに対応するが、次の点に注意する。

- **Bash**：同名の変数が複数の関数にある場合は、リネーム後に差分を確認する。
- **fish**：グローバルなシンボルのリネーム対象は、既定ではfishの設定ディレクトリ内に限られる。

## 3. Extras・lsp.lua・Masonの関係

### Q4. `lsp.lua` に記載がないのに、JS/TSのLSPが動くのはなぜか？

**A. LazyVim Extrasの `lang.typescript` が `vtsls` を設定しているため。**

「Masonでインストールしているから」ではない。Extras、LazyVim本体の標準設定、`lsp.lua` の内容が1つの `servers` に統合され、その結果に基づいてMasonがLSP本体を導入する。

```mermaid
flowchart TD
    A[LazyVim標準設定] --> D[serversに統合]
    B[Extras] --> D
    C[lsp.lua] --> D
    D --> E[Masonが本体を導入]
    E --> F[対象ファイルで起動]
```

各サーバーの設定元は次のとおり。

| 対象     | サーバー   | 設定元                   |
| -------- | ---------- | ------------------------ |
| JS / TS  | `vtsls`    | Extras `lang.typescript` |
| ESLint   | `eslint`   | Extras `linting.eslint`  |
| JSON     | `jsonls`   | Extras `lang.json`       |
| YAML     | `yamlls`   | Extras `lang.yaml`       |
| TOML     | `taplo`    | Extras `lang.toml`       |
| Lua      | `lua_ls`   | LazyVim本体の標準設定    |
| Markdown | `marksman` | `lsp.lua`                |

### Q5. ExtrasにないものだけをLSPの個別設定として `lsp.lua` に書くのか？

**A. それが主な用途だが、ほかに2つの用途がある。**

| やりたいこと                      | 書く場所                |
| --------------------------------- | ----------------------- |
| 言語サポートをまとめて導入する    | Extras（`:LazyExtras`） |
| ExtrasにないLSPを追加する         | `lsp.lua`               |
| Extrasは使わず、LSPだけを導入する | `lsp.lua`               |
| Extrasや標準設定の一部を変更する  | `lsp.lua` に差分のみ    |

`marksman` はLSPだけを導入している例である。Extrasの `lang.markdown` にも含まれるが、そちらを有効にすると、プレビューやlintなどの機能も追加される。

BashとfishのLSPを追加する場合は、`lsp.lua` の `servers` に次のように記述する。

```lua
servers = {
  -- Bash LSP
  bashls = {},

  -- fish LSP
  fish_lsp = {},
},
```

`bashls` はExtrasの `util.dot` にも含まれるが、`shellcheck` やTree-sitterの設定なども加わる。`fish_lsp` を設定するExtrasはない。

### Q6. `:Mason` から手動でインストールするだけではだめか？

**A. 動作はするが、推奨しない。**

LazyVimは、Masonで導入済みの対応サーバーを自動で有効にする。ただし、手動でインストールした事実はdotfilesに残らないため、別のMacで同じ環境を再現できない。

使用するサーバーはExtrasまたは `lsp.lua` で宣言し、`:Mason` は状態確認と更新に使う。

## 4. 管理方針

### Q7. Extrasと `lsp.lua` に分かれているのは二重管理ではないか？

**A. 設定場所は2つあるが、同じ内容を重複して管理しているわけではない。**

| 要素      | 役割                          | 保守する人 |
| --------- | ----------------------------- | ---------- |
| Extras    | 言語ごとの既製の設定          | LazyVim    |
| `lsp.lua` | 自分で決めた追加・変更        | 自分       |
| Mason     | 統合結果に基づくLSP本体の導入 | －         |

Masonは設定場所ではなく、インストーラーである。

### Q8. すべてを `lsp.lua` で管理できるか？

**A. 可能だが、推奨しない。**

Extrasにはサーバー名以外の設定も含まれる。

- **`lang.typescript`**：`vtsls` の詳細設定、専用キーマップ、独自の処理など
- **`lang.json`**：SchemaStoreと連携したスキーマの設定
- **`linting.eslint`**：作業ディレクトリやフォーマットの設定

Extrasを外すと、必要な設定を自分で書き写し、LazyVimの変更にも自分で追従することになる。`lang.toml` のように簡単に移せるものもあるが、一部だけ移すと管理方針が不統一になる。

### Q9. LazyVimでのベストプラクティスは？

**A. Extrasを土台とし、不足分と変更点だけを `lua/plugins/` に書く。**

新しい言語のLSPが必要になったときは、次の流れで判断する。

```mermaid
flowchart TD
    A[LSPを追加したい] --> B{Extrasにある?}
    B -->|ない| E[lsp.luaに追加]
    B -->|ある| C{内容は適切?}
    C -->|過剰| E
    C -->|適切| D[Extrasを有効化]
    D --> F{変更が必要?}
    F -->|はい| G[lsp.luaに差分]
    F -->|いいえ| H[動作確認]
    G --> H
    E --> H
```

## 5. 追加後の確認

1. Neovimを再起動し、対象のファイルを開く。
2. `:Mason` でLSP本体がインストールされたことを確認する。
3. `:checkhealth vim.lsp` でサーバーが接続されていることを確認する。
4. 補完と `<leader>rn` によるリネームを確認する。

補完候補がまったく出ない場合は、対象のファイルを開いた状態で次を実行し、ファイルタイプと補完ソースの状態を確認する。

```vim
:set filetype?
:BlinkCmp status
```

## 6. まとめ

- **補完とリネームにはLSPが必要。** blink.cmpは候補を表示する側で、コードの解析はLSPサーバーが担う。
- **LSPサーバーは言語ごとに必要。** Bashは `bashls`、fishは `fish_lsp` を使用する。
- **設定は1つに統合される。** LazyVim標準設定、Extras、`lsp.lua` の `servers` を合わせた結果が使われる。
- **Masonはインストーラー。** 何を使うかはExtrasまたは `lsp.lua` で宣言する。
- **Extrasを土台にする。** `lsp.lua` には不足分と変更点だけを書く。
- **手動インストールに頼らない。** 設定をdotfilesに残し、別のMacでも再現できるようにする。

## 7. 参考資料

- [LazyVim 公式：Extras](https://www.lazyvim.org/extras)
- [LazyVim 公式：LSP](https://www.lazyvim.org/plugins/lsp)
- [bash-language-server](https://github.com/bash-lsp/bash-language-server)
- [fish-lsp](https://github.com/ndonfris/fish-lsp)
- [mason.nvim](https://github.com/mason-org/mason.nvim)
