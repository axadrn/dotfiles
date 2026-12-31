-- Motherfucking simple Neovim config.
-- Plugin manager: Neovim's built-in vim.pack (no LazyVim, no lazy.nvim).

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("options")
require("session").setup()
require("clipboard").setup()
require("plugins") -- auto-loads every file in lua/plugins/
require("keymaps")
