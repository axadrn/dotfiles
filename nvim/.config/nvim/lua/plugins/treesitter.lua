vim.pack.add({ "https://github.com/nvim-treesitter/nvim-treesitter" }, { confirm = false })

-- Neovim handles highlighting; nvim-treesitter only installs parsers/queries.
local ts = require("nvim-treesitter")
ts.setup()
ts.install({
  "lua",
  "vim",
  "vimdoc",
  "query",
  "markdown",
  "markdown_inline",
  "bash",
  "python",
  "json",
  "yaml",
  "toml",
  "javascript",
  "typescript",
  "tsx",
  "html",
  "css",
  "rust",
  "go",
  "diff",
  "regex",
})

vim.api.nvim_create_autocmd("FileType", {
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})
