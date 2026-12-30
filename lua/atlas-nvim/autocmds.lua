local M = {}

function M.setup()
  local group = vim.api.nvim_create_augroup("atlas-nvim", { clear = true })

  -- Saving a new file in a folder that does not exist yet would otherwise fail.
  vim.api.nvim_create_autocmd("BufWritePre", {
    group = group,
    callback = function(event)
      -- Names such as scp:// or oil:// are not folders on this computer.
      if event.match:find("^%a[%w+.-]*://") then
        return
      end
      vim.fn.mkdir(vim.fn.fnamemodify(event.match, ":p:h"), "p")
    end,
  })

  -- Installing a Treesitter parser does not colour anything by itself: highlighting
  -- has to be started for each file. Very large files keep the lighter highlighting.
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    callback = function(event)
      local lang = vim.treesitter.language.get_lang(event.match) or event.match
      local stat = (vim.uv or vim.loop).fs_stat(vim.api.nvim_buf_get_name(event.buf))
      if stat and stat.size > 1024 * 1024 then
        return
      end
      -- Without highlight rules, starting would leave the file with no colours at all.
      local ok, query = pcall((vim.treesitter.query.get or vim.treesitter.query.get_query), lang, "highlights")
      if ok and query then
        pcall(vim.treesitter.start, event.buf, lang)
      end
    end,
  })

  -- Open a file where you left it. Git's message files always start at the top.
  vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(event)
      local name = vim.fn.fnamemodify(event.match, ":t")
      if name:match("_EDITMSG$") or name == "MERGE_MSG" or name == "git-rebase-todo" then
        return
      end
      local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
      if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(event.buf) then
        pcall(vim.api.nvim_win_set_cursor, 0, mark)
      end
    end,
  })
end

return M
