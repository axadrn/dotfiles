vim.pack.add({ "https://github.com/neovim/nvim-lspconfig" }, { confirm = false })

-- System LSP servers via pacman (no Mason)
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
  float = { border = "rounded", source = true },
})

vim.lsp.config("lua_ls", {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = { globals = { "vim" } },
      workspace = { checkThirdParty = false },
      telemetry = { enable = false },
    },
  },
})

vim.lsp.enable({
  "lua_ls",
  "pyright",
  "ts_ls",
  "bashls",
  "gopls",
  "rust_analyzer",
})
