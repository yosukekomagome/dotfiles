function czg --description 共通環境のczgを実行
    set -l node_bin (mise -C "$HOME/dotfiles" which node)
    or return 1

    "$node_bin" \
        "$HOME/.config/git/commitlint/node_modules/.bin/czg" \
        --no-ai \
        $argv
end
