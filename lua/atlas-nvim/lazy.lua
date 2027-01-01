local M = {}

M.repo = "https://github.com/folke/lazy.nvim.git"

M.plugins = {
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    enabled = vim.fn.has("nvim-0.12") == 1,
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
  },
  {
    "nvim-lualine/lualine.nvim",
    dependencies = { "nvim-tree/nvim-web-devicons" },
  },
}

local function warn(message)
  vim.notify("atlas-nvim: " .. message .. " Starting without plugins.", vim.log.levels.WARN)
end

-- The other plugins are installed at the versions in lazy-lock.json. lazy.nvim has to be
-- put there by hand, or the first start rewrites that file and later updates conflict with it.
local function use_locked_version(lazypath)
  local ok, commit = pcall(function()
    local lines = vim.fn.readfile(vim.fn.stdpath("config") .. "/lazy-lock.json")
    return vim.json.decode(table.concat(lines, "\n"))["lazy.nvim"].commit
  end)
  if ok and commit then
    vim.fn.system({ "git", "-C", lazypath, "checkout", "--quiet", commit })
  end
end

-- Installs lazy.nvim if needed and loads the plugins.
-- Returns true when plugins were set up, false when Neovim starts without them.
function M.setup()
  if vim.env.ATLAS_NVIM_NO_PLUGINS == "1" then
    return false
  end

  -- The current releases of these plugins no longer run on older versions.
  if vim.fn.has("nvim-0.11") == 0 then
    warn("the plugins need Neovim 0.11 or newer.")
    return false
  end

  local uv = vim.uv or vim.loop
  local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

  if not uv.fs_stat(lazypath) then
    if vim.fn.executable("git") == 0 then
      warn("git is not installed, so lazy.nvim could not be downloaded.")
      return false
    end
    local output = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", M.repo, lazypath })
    if vim.v.shell_error ~= 0 then
      warn("could not download lazy.nvim:\n" .. output)
      return false
    end
    use_locked_version(lazypath)
  end

  vim.opt.rtp:prepend(lazypath)
  local ok, lazy = pcall(require, "lazy")
  if not ok then
    warn("lazy.nvim is installed but failed to load.")
    return false
  end

  lazy.setup(M.plugins, {
    checker = { enabled = true, notify = false },
    ui = { border = "rounded" },
  })
  return true
end

return M
