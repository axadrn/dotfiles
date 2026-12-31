vim.pack.add({ "https://github.com/esmuellert/codediff.nvim" }, { confirm = false })

require("codediff").setup({
  diff = { layout = "side-by-side", jump_to_first_change = true },
  explorer = { position = "left", auto_refresh = true, auto_open_on_cursor = true },
  keymaps = {
    view = { toggle_explorer = "<leader>e", focus_explorer = false },
    explorer = { select = { "<CR>", "l" }, fold_close = "h" },
  },
})
