local M = {}

function M.setup()
  local map = vim.keymap.set
  map("n", "<leader>w", "<cmd>write<cr>", { desc = "Save buffer" })
  map("n", "<leader>q", "<cmd>quit<cr>", { desc = "Quit window" })
  map("n", "<leader>e", "<cmd>Lex 30<cr>", { desc = "Toggle explorer" })
  map("n", "<leader>/", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
  map("n", "<C-h>", "<C-w>h", { desc = "Move to left window" })
  map("n", "<C-j>", "<C-w>j", { desc = "Move to lower window" })
  map("n", "<C-k>", "<C-w>k", { desc = "Move to upper window" })
  map("n", "<C-l>", "<C-w>l", { desc = "Move to right window" })
  -- The explorer takes <C-l> for its own refresh, which leaves no way out of it to the
  -- right. It leaves the key alone when refreshing is already mapped somewhere.
  map("n", "<leader>r", "<Plug>NetrwRefresh", { remap = true, desc = "Refresh the explorer" })
end

return M
