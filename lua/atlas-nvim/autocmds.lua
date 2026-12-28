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

  -- Open a file where you left it. Git's message files always start at the top.
  vim.api.nvim_create_autocmd("BufReadPost", {
    group = group,
    callback = function(event)
      local name = vim.fn.fnamemodify(event.match, ":t")
      if name == "COMMIT_EDITMSG" or name == "MERGE_MSG" or name == "git-rebase-todo" then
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
