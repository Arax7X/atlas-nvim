#!/usr/bin/env bash
# Full first-start test: installs lazy.nvim and the plugins into a temporary
# home, then checks that Neovim starts cleanly with them loaded.
set -euo pipefail
NVIM="${NVIM:-nvim}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
export XDG_CONFIG_HOME="$TMP/config" XDG_DATA_HOME="$TMP/data" XDG_STATE_HOME="$TMP/state" XDG_CACHE_HOME="$TMP/cache"
mkdir -p "$XDG_CONFIG_HOME"
ln -s "$ROOT" "$XDG_CONFIG_HOME/nvim"

"$NVIM" --headless "+Lazy! install" +qa

"$NVIM" --headless -c 'lua
  local errors = {}
  for _, name in ipairs({ "lazy", "telescope", "telescope.builtin", "lualine" }) do
    local ok, err = pcall(require, name)
    if not ok then table.insert(errors, name .. ": " .. tostring(err)) end
  end
  local found = false
  for _, m in ipairs(vim.api.nvim_get_keymap("n")) do
    if m.lhs == " ff" then found = true end
  end
  if not found then table.insert(errors, "<leader>ff (find files) is not mapped") end
  if vim.v.errmsg ~= "" then table.insert(errors, "startup error: " .. vim.v.errmsg) end
  if #errors > 0 then
    io.stderr:write(table.concat(errors, "\n") .. "\n")
    vim.cmd("cquit 1")
  end
  print("startup ok: plugins loaded and keymaps set")
' +qa
