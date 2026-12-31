vim.pack.add({
  { src = "https://github.com/omacom-io/aether.nvim", version = "v3" },
}, { confirm = false })

-- Omarchy palette when available; aether defaults elsewhere (e.g. dev server).
if not require("theme").setup() then
  require("aether").setup({})
  vim.cmd.colorscheme("aether")
end
