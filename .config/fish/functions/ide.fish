function ide --description WezTermの開発用ペインレイアウトを作成
    # WezTerm内での実行を確認
    if not set -q WEZTERM_PANE
        echo "WezTerm内で実行してください。" >&2
        return 1
    end

    # 現在のペインIDと作業ディレクトリを取得
    set -l main_pane $WEZTERM_PANE
    set -l cwd (pwd)

    # fishの実行ファイルのパスを取得
    set -l fish_path (command -s fish)
    or return 1

    # 下段を作成（npm run dev用）
    set -l dev_pane (wezterm cli split-pane \
        --pane-id $main_pane \
        --bottom --percent 15 \
        --cwd "$cwd" \
        -- "$fish_path" --login --interactive \
        --init-command 'set -g fish_greeting ""; clear')
    or return 1

    # 上段右側を作成（Claude Code用）
    wezterm cli split-pane \
        --pane-id $main_pane \
        --right --percent 50 \
        --cwd "$cwd" \
        -- "$fish_path" --login --interactive \
        --init-command 'set -g fish_greeting ""; clear' >/dev/null
    or return 1

    # 下段右側を作成（Git操作用）
    set -l git_pane (wezterm cli split-pane \
        --pane-id $dev_pane \
        --right --percent 67 \
        --cwd "$cwd" \
        -- "$fish_path" --login --interactive \
        --init-command 'set -g fish_greeting ""; clear')
    or return 1

    # 下段右側をさらに分割（ターミナル用）
    wezterm cli split-pane \
        --pane-id $git_pane \
        --right --percent 50 \
        --cwd "$cwd" \
        -- "$fish_path" --login --interactive \
        --init-command 'set -g fish_greeting ""; clear' >/dev/null
    or return 1

    # タブ名を変更
    wezterm cli set-tab-title --pane-id $main_pane IDE

    # 最初のペインにフォーカスを戻す
    wezterm cli activate-pane --pane-id $main_pane

    # 最初のペインの表示をクリアしてプロンプトを再描画
    commandline -f clear-screen
end
