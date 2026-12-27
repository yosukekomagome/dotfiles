-- macOSで現在のMarkdownファイルをObsidianで開く
if vim.fn.has("mac") == 0 or vim.bo.buftype ~= "" then
  return
end

vim.keymap.set("n", "<leader>mo", function()
  local path = vim.api.nvim_buf_get_name(0)
  if vim.bo.modified or vim.fn.filereadable(path) == 0 then
    vim.notify("ファイルを保存してからObsidianで開いてください", vim.log.levels.WARN)
    return
  end

  vim.system({ "/usr/bin/open", "-a", "Obsidian", path }, { text = true }, function(result)
    if result.code ~= 0 then
      vim.schedule(function()
        vim.notify("Obsidianで開けませんでした\n" .. vim.trim(result.stderr or ""), vim.log.levels.ERROR)
      end)
    end
  end)
end, { buffer = true, desc = "Open in Obsidian" })

vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. " | silent! nunmap <buffer> <leader>mo"
