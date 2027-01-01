-- Run with: nvim --headless --clean -l tests/run.lua
local root = vim.fn.fnamemodify(debug.getinfo(1, "S").source:sub(2), ":p:h:h")
vim.opt.rtp:prepend(root)
package.path = root .. "/lua/?.lua;" .. root .. "/lua/?/init.lua;" .. package.path

local failures, count = 0, 0
local function test(name, fn)
  count = count + 1
  local ok, err = pcall(fn)
  if ok then
    print("ok   " .. name)
  else
    failures = failures + 1
    print("FAIL " .. name .. "\n     " .. tostring(err))
  end
end

local function eq(actual, expected, what)
  if actual ~= expected then
    error(string.format("%s: expected %s, got %s", what, vim.inspect(expected), vim.inspect(actual)), 2)
  end
end

local function mapping(lhs)
  for _, m in ipairs(vim.api.nvim_get_keymap("n")) do
    if m.lhs == lhs then
      return m
    end
  end
end

test("defaults set the leader keys", function()
  require("atlas-nvim.defaults").setup()
  eq(vim.g.mapleader, " ", "mapleader")
  eq(vim.g.maplocalleader, "\\", "maplocalleader")
end)

test("defaults set editing options", function()
  eq(vim.o.number, true, "number")
  eq(vim.o.relativenumber, true, "relativenumber")
  eq(vim.o.expandtab, true, "expandtab")
  eq(vim.o.shiftwidth, 2, "shiftwidth")
  eq(vim.o.tabstop, 2, "tabstop")
  eq(vim.o.ignorecase, true, "ignorecase")
  eq(vim.o.smartcase, true, "smartcase")
  eq(vim.o.undofile, true, "undofile")
  eq(vim.o.wrap, false, "wrap")
  eq(vim.o.scrolloff, 8, "scrolloff")
  eq(vim.o.splitright, true, "splitright")
end)

test("keymaps are defined with descriptions", function()
  require("atlas-nvim.keymaps").setup()
  local expected = {
    [" w"] = "<Cmd>write<CR>",
    [" q"] = "<Cmd>quit<CR>",
    [" e"] = "<Cmd>Lex 30<CR>",
    [" /"] = "<Cmd>nohlsearch<CR>",
    ["<C-H>"] = "<C-W>h",
    ["<C-J>"] = "<C-W>j",
    ["<C-K>"] = "<C-W>k",
    ["<C-L>"] = "<C-W>l",
  }
  for lhs, rhs in pairs(expected) do
    local m = mapping(lhs)
    assert(m, "missing mapping " .. lhs)
    eq(m.rhs:lower(), rhs:lower(), "rhs of " .. lhs)
    assert(m.desc and #m.desc > 0, "mapping " .. lhs .. " has no description")
  end
end)

test("leader save mapping writes the buffer", function()
  local path = vim.fn.tempname() .. ".txt"
  vim.cmd.edit(path)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "hello atlas" })
  vim.api.nvim_feedkeys(vim.keycode(" w"), "x", false)
  eq(vim.fn.readfile(path)[1], "hello atlas", "saved file content")
  vim.cmd("bwipeout!")
end)

test("saving creates the missing folders", function()
  require("atlas-nvim.autocmds").setup()
  local path = vim.fn.tempname() .. "/a/b/note.txt"
  vim.cmd.edit(path)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "deep" })
  vim.cmd("write")
  eq(vim.fn.readfile(path)[1], "deep", "saved file content")
  vim.cmd("bwipeout!")
end)

test("a file opens where you left it, except Git messages", function()
  require("atlas-nvim.autocmds").setup()
  local dir = vim.fn.tempname()
  vim.fn.mkdir(dir, "p")
  for name, line in pairs({ ["notes.txt"] = 3, ["COMMIT_EDITMSG"] = 1, ["TAG_EDITMSG"] = 1 }) do
    local path = dir .. "/" .. name
    vim.fn.writefile({ "one", "two", "three", "four" }, path)
    vim.cmd.edit(path)
    vim.api.nvim_win_set_cursor(0, { 3, 0 })
    vim.cmd("bdelete!")
    vim.cmd.edit(path)
    eq(vim.api.nvim_win_get_cursor(0)[1], line, "cursor line in " .. name)
    vim.cmd("bwipeout!")
  end
end)

test("Treesitter highlighting starts when a parser is there", function()
  require("atlas-nvim.autocmds").setup()
  -- Neovim ships the C parser; nothing starts it for C files on its own.
  vim.cmd.enew()
  local buf = vim.api.nvim_get_current_buf()
  vim.bo[buf].filetype = "c"
  assert(vim.treesitter.highlighter.active[buf], "C file is not highlighted by Treesitter")
  vim.bo[buf].filetype = "no-such-language"
  vim.cmd("bwipeout!")
end)

test("over SSH, copying goes through the terminal", function()
  local saved = {}
  for _, name in ipairs({ "SSH_TTY", "DISPLAY", "WAYLAND_DISPLAY", "TMUX" }) do
    saved[name], vim.env[name] = vim.env[name], nil
  end
  vim.g.clipboard = nil
  require("atlas-nvim.defaults").setup()
  eq(vim.g.clipboard, nil, "clipboard provider on this computer")
  vim.env.SSH_TTY = "/dev/pts/0"
  require("atlas-nvim.defaults").setup()
  assert(vim.g.clipboard and vim.g.clipboard.name:find("OSC 52"), "no terminal clipboard over SSH")
  -- Earlier tests already made Neovim look for a clipboard, so have it look again.
  vim.g.loaded_clipboard_provider = nil
  vim.cmd("runtime autoload/provider/clipboard.vim")
  vim.fn.setreg("+", { "copied line" }, "V")
  eq(vim.fn.getreg("+"), "copied line\n", "pasting gives back the copy")
  vim.g.clipboard = nil
  for _, name in ipairs({ "SSH_TTY", "DISPLAY", "WAYLAND_DISPLAY", "TMUX" }) do
    vim.env[name] = saved[name]
  end
end)

test("plugins can be switched off with ATLAS_NVIM_NO_PLUGINS", function()
  vim.env.ATLAS_NVIM_NO_PLUGINS = "1"
  eq(require("atlas-nvim.lazy").setup(), false, "setup result")
  vim.env.ATLAS_NVIM_NO_PLUGINS = nil
end)

test("startup continues without plugins when the download fails", function()
  local lazy = require("atlas-nvim.lazy")
  local data = vim.fn.tempname()
  local old_stdpath, old_repo, old_notify = vim.fn.stdpath, lazy.repo, vim.notify
  local warned
  vim.fn.stdpath = function(what)
    if what == "data" then
      return data
    end
    return old_stdpath(what)
  end
  lazy.repo = data .. "/does-not-exist.git"
  vim.notify = function(msg, level)
    warned = { msg = msg, level = level }
  end
  local ok, result = pcall(lazy.setup)
  vim.fn.stdpath, lazy.repo, vim.notify = old_stdpath, old_repo, old_notify
  assert(ok, "setup raised an error: " .. tostring(result))
  eq(result, false, "setup result")
  assert(warned and warned.msg:find("without plugins"), "no warning shown")
  eq(warned.level, vim.log.levels.WARN, "warning level")
end)

test("a first install gets the lazy.nvim commit named in lazy-lock.json", function()
  local lazy = require("atlas-nvim.lazy")
  local origin, data, config = vim.fn.tempname(), vim.fn.tempname(), vim.fn.tempname()
  local function git(...)
    local out = vim.fn.system({ "git", "-C", origin, "-c", "user.name=t", "-c", "user.email=t@example.com", ... })
    assert(vim.v.shell_error == 0, out)
    return vim.trim(out)
  end
  vim.fn.mkdir(origin, "p")
  vim.fn.mkdir(config, "p")
  git("init", "--quiet")
  git("commit", "--quiet", "--allow-empty", "-m", "locked")
  local locked = git("rev-parse", "HEAD")
  git("commit", "--quiet", "--allow-empty", "-m", "newer")
  git("branch", "stable")
  vim.fn.writefile({ vim.json.encode({ ["lazy.nvim"] = { commit = locked } }) }, config .. "/lazy-lock.json")

  local old_stdpath, old_repo, old_notify, old_rtp = vim.fn.stdpath, lazy.repo, vim.notify, vim.o.runtimepath
  local old_has = vim.fn.has
  -- Also covers the download on versions that start without plugins.
  vim.fn.has = function(feature)
    return feature == "nvim-0.11" and 1 or old_has(feature)
  end
  vim.fn.stdpath = function(what)
    return what == "data" and data or what == "config" and config or old_stdpath(what)
  end
  lazy.repo, vim.notify = "file://" .. origin, function() end
  local ok, err = pcall(lazy.setup)
  vim.fn.stdpath, lazy.repo, vim.notify, vim.o.runtimepath = old_stdpath, old_repo, old_notify, old_rtp
  vim.fn.has = old_has
  assert(ok, tostring(err))
  local head = vim.trim(vim.fn.system({ "git", "-C", data .. "/lazy/lazy.nvim", "rev-parse", "HEAD" }))
  eq(head, locked, "checked out commit")
end)

test("Ctrl+L leaves the file explorer for the window on its right", function()
  require("atlas-nvim.keymaps").setup()
  -- The explorer is an optional package from Neovim 0.12 and a plain plugin before that.
  pcall(vim.cmd, "packadd netrw")
  vim.cmd("runtime! plugin/netrwPlugin.vim")
  vim.cmd("silent Lexplore " .. vim.fn.fnameescape(root))
  eq(vim.bo.filetype, "netrw", "explorer is open")
  local explorer = vim.api.nvim_get_current_win()
  vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes("<C-l>", true, false, true), "xt", false)
  local now = vim.api.nvim_get_current_win()
  vim.api.nvim_win_close(explorer, true)
  assert(now ~= explorer, "<C-l> stayed in the explorer")
end)

test("plugin list includes telescope, treesitter and lualine", function()
  local names = {}
  for _, spec in ipairs(require("atlas-nvim.lazy").plugins) do
    names[spec[1]] = true
  end
  assert(names["nvim-telescope/telescope.nvim"], "telescope missing")
  assert(names["nvim-treesitter/nvim-treesitter"], "treesitter missing")
  assert(names["nvim-lualine/lualine.nvim"], "lualine missing")
end)

test("local.lua is run when it exists and cannot break startup", function()
  local config = vim.fn.tempname()
  vim.fn.mkdir(config, "p")
  local old_stdpath, old_notify = vim.fn.stdpath, vim.notify
  local warned
  vim.fn.stdpath = function(what)
    return what == "config" and config or old_stdpath(what)
  end
  vim.notify = function(msg)
    warned = msg
  end
  vim.fn.writefile({ "vim.g.atlas_local = 42" }, config .. "/local.lua")
  dofile(root .. "/after/plugin/zz-local.lua")
  local ran = vim.g.atlas_local
  vim.fn.writefile({ "error('oops')" }, config .. "/local.lua")
  local ok = pcall(dofile, root .. "/after/plugin/zz-local.lua")
  vim.fn.stdpath, vim.notify, vim.g.atlas_local = old_stdpath, old_notify, nil
  eq(ran, 42, "value set by local.lua")
  assert(ok, "an error in local.lua stopped startup")
  assert(warned and warned:find("oops"), "no warning for the error")
end)

test("after/plugin files are safe when plugins are not installed", function()
  for _, file in ipairs(vim.fn.glob(root .. "/after/plugin/*.lua", false, true)) do
    local ok, err = pcall(dofile, file)
    assert(ok, vim.fn.fnamemodify(file, ":t") .. ": " .. tostring(err))
  end
end)

print(string.format("\n%d tests, %d failed", count, failures))
os.exit(failures == 0 and 0 or 1)
