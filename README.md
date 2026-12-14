# Atlas Neovim

Atlas Neovim is an original, compact Neovim configuration focused on predictable editing defaults and a small plugin set.

## Included

- Relative line numbers
- Two-space indentation
- Smart case-sensitive search
- Persistent undo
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
- `<Space>ff` - find files
- `<Space>fg` - live grep
- `<Space>fb` - find buffers

Neovim 0.10 or newer is recommended.
