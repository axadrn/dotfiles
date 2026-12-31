vim.pack.add({ "https://github.com/nvim-mini/mini.pick" }, { confirm = false })

require("mini.pick").setup({
  mappings = {
    move_down = "<C-j>",
    move_up = "<C-k>",
  },
})
