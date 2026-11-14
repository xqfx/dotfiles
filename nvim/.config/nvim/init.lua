require("config.options")
require("config.keymaps")
require("config.autocmds")

require('plugins')

require('vim._core.ui2').enable({
  enable = true, -- 是否启用
})
