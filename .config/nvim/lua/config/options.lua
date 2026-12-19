-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- ESLintの自動フォーマットを無効化、コード整形はPrettierなどのFormatterに任せる
vim.g.lazyvim_eslint_auto_format = false

-- メッセージは英語
vim.cmd("language messages C")

-- 行頭・行末でカーソルを前後の行へ回り込ませる設定
vim.opt.whichwrap:append("h,l,<,>,[,]")

-- j,kでスクロール次に確保する上下の余白
vim.opt.scrolloff = 10

-- 永続Undo無効
vim.opt.undofile = false

-- 日本語（CJK文字）をスペルチェック対象から除外
vim.opt.spelllang = { "en", "cjk" }

-- 行を途中で折り返ししない
vim.opt.wrap = false

-- マウス操作無効
vim.opt.mouse = ""

--  ハイフンを単語の一部として扱う
vim.opt.iskeyword:append("-")

-- Conceal（構文記号の非表示）をデフォルトで無効化
vim.opt.conceallevel = 0
