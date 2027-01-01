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

# Neovim prints startup errors but still exits with 0, so read what it printed.
fail_on_errors() {
  if grep -E "Error (detected|executing)|E[0-9]{3,4}:|stack traceback" "$1" >&2; then
    cat "$1" >&2
    exit 1
  fi
}

if ! "$NVIM" --headless --clean "+exe 'cq' !has('nvim-0.11')" +qa 2>/dev/null; then
  "$NVIM" --headless +qa >"$TMP/old.log" 2>&1
  fail_on_errors "$TMP/old.log"
  echo "startup ok: older Neovim starts without plugins"
  exit 0
fi

cp "$ROOT/lazy-lock.json" "$TMP/lock.json"
"$NVIM" --headless "+Lazy! install" +qa >"$TMP/install.log" 2>&1
fail_on_errors "$TMP/install.log"
# A first start that rewrites the lockfile leaves the checkout changed.
diff "$TMP/lock.json" "$ROOT/lazy-lock.json"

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
' +qa >"$TMP/start.log" 2>&1 || { cat "$TMP/start.log" >&2; exit 1; }
fail_on_errors "$TMP/start.log"
cat "$TMP/start.log"
