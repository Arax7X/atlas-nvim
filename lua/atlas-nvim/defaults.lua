local M = {}

-- On a server reached over SSH there is usually no clipboard program, and setting
-- "clipboard" stops Neovim from picking the terminal's own (OSC 52) by itself.
local function use_terminal_clipboard()
  local env = vim.env
  if not env.SSH_TTY or env.DISPLAY or env.WAYLAND_DISPLAY or env.TMUX or vim.g.clipboard then
    return
  end
  local ok, osc52 = pcall(require, "vim.ui.clipboard.osc52")
  if not ok then
    return
  end
  -- Many terminals never answer a request to read the clipboard, and Neovim would
  -- wait for them, so pasting gives back what was last copied here.
  local last = { { "" }, "v" }
  local function copy(register)
    local send = osc52.copy(register)
    return function(lines, regtype)
      last = { lines, regtype }
      send(lines)
    end
  end
  local function paste()
    return last
  end
  vim.g.clipboard = {
    name = "OSC 52 (copy to your own machine)",
    copy = { ["+"] = copy("+"), ["*"] = copy("*") },
    paste = { ["+"] = paste, ["*"] = paste },
  }
end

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
  use_terminal_clipboard()
end

return M
