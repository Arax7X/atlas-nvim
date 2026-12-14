local M = {}

function M.setup()
  vim.g.mapleader = " "
  vim.g.maplocalleader = "\\"

  local options = {
    number = true,
    relativenumber = true,
    termguicolors = true,
    signcolumn = "yes",
    cursorline = true,
    wrap = false,
    scrolloff = 8,
    expandtab = true,
    shiftwidth = 2,
    tabstop = 2,
    softtabstop = 2,
    smartindent = true,
    ignorecase = true,
    smartcase = true,
    splitright = true,
    splitbelow = true,
    clipboard = "unnamedplus",
    undofile = true,
  }

  for name, value in pairs(options) do
    vim.opt[name] = value
  end
end

return M
