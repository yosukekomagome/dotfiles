return {
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        -- LazyVim標準ではzshのフォーマッターが未設定のため、shfmtを割り当てる
        zsh = { "shfmt" },
      },
    },
  },
}
