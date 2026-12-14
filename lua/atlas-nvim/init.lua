local defaults = require("atlas-nvim.defaults")
local keymaps = require("atlas-nvim.keymaps")

defaults.setup()
keymaps.setup()

require("atlas-nvim.lazy")
