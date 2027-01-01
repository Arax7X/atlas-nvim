# Atlas Neovim

Atlas Neovim is an original, compact Neovim configuration focused on predictable editing defaults and a small plugin set.

## Included

- Relative line numbers
- Two-space indentation
- Smart case-sensitive search
- Persistent undo
- Files open at the line where you left them
- Saving a file creates any missing folders
- Window navigation keymaps
- Built-in file explorer shortcut
- Lazy.nvim plugin bootstrap
- Treesitter
- Telescope
- Lualine

## Installation

Back up an existing configuration, then link this repository:

```bash
mv ~/.config/nvim ~/.config/nvim.backup
git clone https://github.com/Arax7X/atlas-nvim ~/.config/nvim
nvim
```

## Keymaps

- `<Space>w` - save
- `<Space>q` - quit
- `<Space>e` - explorer
- `<Space>r` - refresh the explorer (`<C-l>` moves to the window on the right there too)
- `<Space>ff` - find files
- `<Space>fg` - live grep
- `<Space>fb` - find buffers

Neovim 0.11 or newer is needed for the plugins, and 0.12 for Treesitter. On 0.10 the
settings and keymaps work and it starts without plugins.

## Copying over SSH

On a server, yanked text goes to the clipboard of the computer you are sitting at, through the
terminal (OSC 52; most current terminals support it). Pasting with `p` gives what you last copied in
Neovim. To paste from your own computer, use the terminal's paste keys. Needs Neovim 0.10 or newer
and is left alone with X or Wayland forwarding, or inside tmux.

## Settings for one computer

Put them in `local.lua` next to `init.lua` (`~/.config/nvim/local.lua`). It runs after everything else,
so it can change any option or keymap, and Git ignores it, so updating never conflicts with it.

```lua
vim.opt.shiftwidth = 4
vim.opt.relativenumber = false
```

## Highlighting

Files are highlighted with Treesitter whenever a parser for the language is installed. Neovim
brings a few, such as C and Lua. Add others with `:TSInstall python` (Neovim 0.12, and the
`tree-sitter` command line tool). Files over 1 MB are left to the simpler highlighting.

## Start without plugins

If lazy.nvim can't be downloaded (no `git`, or no internet), Neovim still starts with the defaults and keymaps and shows a warning. To skip plugins on purpose, for example on a server:

```bash
ATLAS_NVIM_NO_PLUGINS=1 nvim
```

## Tests

```bash
nvim --headless --clean -l tests/run.lua   # options, keymaps, startup fallbacks
tests/startup.sh                           # full first start with the real plugins
```

CI runs both on Neovim 0.10, 0.11 and the latest stable release.
