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
end

return M
