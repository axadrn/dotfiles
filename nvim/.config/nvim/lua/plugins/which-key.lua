vim.pack.add({ "https://github.com/folke/which-key.nvim" }, { confirm = false })

require("which-key").setup({
  preset = "helix",
  spec = {
    { "<leader>b", group = "buffer" },
    { "<leader>f", group = "file/find" },
    { "<leader>g", group = "git" },
    { "<leader>c", group = "code" },
  },
})
