-- Auto-load every file in lua/plugins/ once.
-- Same pattern as kickstart.nvim's lua/custom/plugins/init.lua.
local dir = vim.fs.joinpath(vim.fn.stdpath("config"), "lua", "plugins")
local files = {}
for name, kind in vim.fs.dir(dir) do
  if (kind == "file" or kind == "link") and name:match("%.lua$") and name ~= "init.lua" then
    files[#files + 1] = name
  end
end
table.sort(files)
for _, name in ipairs(files) do
  require("plugins." .. name:gsub("%.lua$", ""))
end
