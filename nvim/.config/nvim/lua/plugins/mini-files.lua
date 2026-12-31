vim.pack.add({ "https://github.com/nvim-mini/mini.files" }, { confirm = false })

require("mini.files").setup({
  windows = { preview = true },
})
