#!/bin/zsh
set -e

# ==========================================
# 1. Homebrewのインストール
# ==========================================

# Apple Siliconのみ対応
if [[ "$(uname -m)" != "arm64" ]]; then
  echo "Error: Apple Silicon搭載Macのみ対応しています"
  exit 1
fi

# Homebrewが未インストールの場合のみ実行
if [[ ! -x /opt/homebrew/bin/brew ]]; then
  installer=$(/usr/bin/curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh) || exit 1
  /bin/bash -c "$installer"
fi

# HomebrewのPATHを有効化
eval "$(/opt/homebrew/bin/brew shellenv)"

# ==========================================
# 2. Brewfileによるパッケージのインストール
# ==========================================

brew bundle install --file="$HOME/dotfiles/Brewfile" --no-upgrade

# ==========================================
# 3. dotfilesのシンボリックリンク作成
# ==========================================

# シンボリックリンク作成対象
link_targets=(
  .config
  .zprofile
  .zshrc
  .claude/settings.json
  .claude/CLAUDE.md
  .claude/keybindings.json
  .claude/rules
  .claude/skills/commit-plan
)

# ~/.claude と ~/.claude/skills は実ディレクトリとして管理する
for dir in "$HOME/.claude" "$HOME/.claude/skills"; do
  if [[ -L "$dir" ]]; then
    echo "Error: $dir がシンボリックリンクです"
    exit 1
  fi

  if [[ -e "$dir" && ! -d "$dir" ]]; then
    echo "Error: $dir がディレクトリではありません"
    exit 1
  fi
done

# リンク元の存在確認・既存の設定ファイルとの衝突確認
for name in "${link_targets[@]}"; do
  if [[ ! -e "$HOME/dotfiles/$name" ]]; then
    echo "Error: $HOME/dotfiles/$name が存在しません"
    exit 1
  fi

  if [[ -e "$HOME/$name" || -L "$HOME/$name" ]]; then
    echo "Error: $HOME/$name がすでに存在します"
    exit 1
  fi
done

# Claude Codeの設定ディレクトリ作成
mkdir -p "$HOME/.claude/skills"

# シンボリックリンク作成
for name in "${link_targets[@]}"; do
  ln -s "$HOME/dotfiles/$name" "$HOME/$name"
done

# ==========================================
# 4. miseによる開発ツールのインストール
# ==========================================

# ~/dotfiles/.config/mise/config.tomlを参照してインストール
cd "$HOME"
mise install
mise ls

# ==========================================
# 5. Fisher本体・fishプラグインの復元
# ==========================================

/opt/homebrew/bin/fish -c '
    if not type -q fisher
        set -l installer "$(curl -fsSL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish)"
        or exit 1

        echo "$installer" | source
        or exit 1
    end

    fisher update
'

# ==========================================
# 6. Yaziプラグインの復元
# ==========================================

ya pkg install

# ==========================================
# 7. LazyVimプラグインの復元
# ==========================================

mise exec -- nvim --headless "+Lazy! restore" +qa

# ==========================================
# 8. commitlint・czgのインストールとGit Hooksの設定
# ==========================================

commitlint_dir="$HOME/.config/git/commitlint"
hooks_dir="$HOME/.config/git/hooks"

# 依存パッケージの復元
mise -C "$HOME/dotfiles" exec -- npm --prefix "$commitlint_dir" ci --ignore-scripts

# Scope読み込み処理のテスト
mise -C "$HOME/dotfiles" exec -- npm --prefix "$commitlint_dir" test

# Hookの実行権限を確認
if [[ ! -x "$hooks_dir/commit-msg" ]]; then
  echo "Error: $hooks_dir/commit-msg を実行できません"
  exit 1
fi

# 既存のグローバルHook設定との衝突確認
if current_hooks_path="$(git config --global --get-all core.hooksPath)"; then
  if [[ "$current_hooks_path" != "$hooks_dir" ]]; then
    echo "Error: core.hooksPath が既に別のパスに設定されています"
    exit 1
  fi
fi

# 共通Git Hookの有効化
git config --global core.hooksPath "$hooks_dir"
