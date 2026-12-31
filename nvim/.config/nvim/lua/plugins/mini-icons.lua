vim.pack.add({ "https://github.com/nvim-mini/mini.icons" }, { confirm = false })

local mini_icons = require("mini.icons")
mini_icons.setup()
mini_icons.mock_nvim_web_devicons()
