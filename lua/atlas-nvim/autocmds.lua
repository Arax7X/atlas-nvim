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
end

return M
