-- Settings for one computer only, kept out of Git. This runs after the other files
-- here (they load in name order), so it can change anything they set up.
local file = vim.fn.stdpath("config") .. "/local.lua"
if (vim.uv or vim.loop).fs_stat(file) then
  local ok, err = pcall(dofile, file)
  if not ok then
    vim.notify("atlas-nvim: local.lua has an error: " .. tostring(err), vim.log.levels.WARN)
  end
end
