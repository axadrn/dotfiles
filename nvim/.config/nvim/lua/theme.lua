-- Follow the active Omarchy theme:
-- use the theme's native neovim.lua plugin spec when possible, with the
-- colors.toml + aether palette as portable fallback.
local M = {}

local uv = vim.uv or vim.loop
local state_root = vim.env.XDG_STATE_HOME or vim.fn.expand("~/.local/state")
local state_dir = state_root .. "/omarchy/current"
local colors_path = state_dir .. "/theme/colors.toml"
local spec_path = state_dir .. "/theme/neovim.lua"

local function read_palette()
  local colors = {}
  local ok, lines = pcall(vim.fn.readfile, colors_path)
  if not ok then
    return nil
  end
  for _, line in ipairs(lines) do
    local key, value = line:match("^%s*([%w_]+)%s*=%s*[\"']?(#%x%x%x%x%x%x)[\"']?")
    if key then
      colors[key] = value:lower()
    end
  end
  if not colors.background or not colors.foreground then
    return nil
  end
  return colors
end

local function read_theme_spec()
  local ok, lines = pcall(vim.fn.readfile, spec_path)
  if not ok then
    return nil, nil
  end
  local raw = table.concat(lines, "\n")
  local chunk = loadfile(spec_path)
  if not chunk then
    return nil, raw
  end
  local loaded, specs = pcall(chunk)
  if not loaded or type(specs) ~= "table" then
    return nil, raw
  end
  return specs, raw
end

local function apply_statusline(c)
  if not c then
    return
  end

  -- aether uses dark_fg on muted/lighter_bg for mini.statusline (hard to read).
  vim.api.nvim_set_hl(
    0,
    "MiniStatuslineFilename",
    { fg = c.foreground, bg = c.selection or c.lighter_background, bold = true }
  )
  vim.api.nvim_set_hl(0, "MiniStatuslineDevinfo", { fg = c.foreground, bg = c.lighter_background })
  vim.api.nvim_set_hl(0, "MiniStatuslineFileinfo", { fg = c.foreground, bg = c.lighter_background })
end

local function disarm_aether_watcher()
  local state = rawget(_G, "__aether_hotreload_state")
  for path, handle in pairs(state and state.fs_event_handles or {}) do
    pcall(handle.stop, handle)
    pcall(handle.close, handle)
    state.fs_event_handles[path] = nil
  end
end

local function apply_aether(c)
  if not c then
    require("aether").setup({})
    pcall(vim.cmd.colorscheme, "aether")
    disarm_aether_watcher()
    return true
  end

  vim.o.background = c.mode == "light" and "light" or "dark"
  require("aether").setup({
    transparent = true,
    colors = {
      bg = c.background,
      dark_bg = c.dark_background,
      darker_bg = c.darker_background,
      lighter_bg = c.lighter_background,
      fg = c.foreground,
      dark_fg = c.dark_foreground,
      light_fg = c.light_foreground,
      bright_fg = c.bright_foreground,
      muted = c.muted,
      red = c.red,
      yellow = c.yellow,
      orange = c.orange,
      green = c.green,
      cyan = c.cyan,
      blue = c.blue,
      purple = c.magenta,
      brown = c.brown,
      bright_red = c.bright_red,
      bright_yellow = c.bright_yellow,
      bright_green = c.bright_green,
      bright_cyan = c.bright_cyan,
      bright_blue = c.bright_blue,
      bright_purple = c.bright_magenta,
      accent = c.accent,
      cursor = c.bright_foreground,
      foreground = c.foreground,
      background = c.background,
      selection = c.selection,
      selection_foreground = c.selection_foreground or c.bright_foreground,
      selection_background = c.selection_background or c.selection,
    },
  })
  pcall(vim.cmd.colorscheme, "aether")
  apply_statusline(c)
  disarm_aether_watcher()
  return true
end

local function github_url(src)
  if src:match("^https?://") then
    return src
  end
  if src:match("^[%w_.-]+/[%w_.-]+$") then
    return "https://github.com/" .. src
  end
end

local function plugin_entry(spec)
  local src = type(spec) == "string" and spec or (type(spec) == "table" and spec[1])
  if type(src) ~= "string" then
    return nil
  end
  local url = github_url(src)
  if not url then
    return nil
  end
  local entry = { src = url }
  if type(spec) == "table" then
    if type(spec.name) == "string" then
      entry.name = spec.name
    end
    if type(spec.branch) == "string" then
      entry.version = spec.branch
    elseif type(spec.version) == "string" then
      entry.version = spec.version
    end
  end
  return entry
end

local function module_name(spec)
  if type(spec) == "table" and type(spec.name) == "string" then
    return spec.name
  end
  local src = type(spec) == "string" and spec or (type(spec) == "table" and spec[1])
  if type(src) ~= "string" then
    return nil
  end
  return ((src:match("([^/]+)$") or src):gsub("%.nvim$", ""))
end

local function add_plugin_spec(spec, added)
  if type(spec) ~= "table" and type(spec) ~= "string" then
    return
  end
  local src = type(spec) == "string" and spec or spec[1]
  if type(src) ~= "string" then
    return
  end
  if src == "LazyVim/LazyVim" then
    return
  end

  if type(spec) == "table" and type(spec.dependencies) == "table" then
    for _, dep in ipairs(spec.dependencies) do
      add_plugin_spec(dep, added)
    end
  end

  local entry = plugin_entry(spec)
  if not entry then
    return
  end
  if src:match("aether%.nvim") then
    return
  end

  if not M._added[entry.src] then
    local ok = pcall(vim.pack.add, { entry }, { confirm = false })
    if not ok then
      return
    end
    M._added[entry.src] = true
  end

  if type(spec) == "table" then
    if type(spec.config) == "function" then
      pcall(spec.config, spec, spec.opts)
    elseif spec.opts ~= nil then
      local mod = module_name(spec)
      local ok, plugin = pcall(require, mod)
      if ok and type(plugin) == "table" and type(plugin.setup) == "function" then
        pcall(plugin.setup, spec.opts)
      end
    end
  end
end

local function apply_theme_spec(specs, c)
  local colorscheme, background
  for _, spec in ipairs(specs) do
    if type(spec) == "table" and (spec[1] == "LazyVim/LazyVim" or spec.name == "LazyVim/LazyVim") then
      local opts = spec.opts or {}
      colorscheme = opts.colorscheme or colorscheme
      background = opts.background or background
    end
  end
  if not colorscheme or colorscheme == "aether" then
    return false
  end

  for _, spec in ipairs(specs) do
    add_plugin_spec(spec, M._added)
  end

  if background then
    pcall(vim.api.nvim_set_option_value, "background", background, {})
  end
  local ok = pcall(vim.cmd.colorscheme, colorscheme)
  if not ok then
    return false
  end
  apply_statusline(c)
  return true
end

function M.apply()
  local c = read_palette()
  local specs, spec_raw = read_theme_spec()

  local key = {}
  for name, value in pairs(c or {}) do
    key[#key + 1] = name .. "=" .. value
  end
  table.sort(key)
  key = table.concat(key, ";") .. "|" .. (spec_raw or "")
  if M._applied == key then
    return true
  end
  M._applied = key

  if specs and apply_theme_spec(specs, c) then
    return true
  end
  return apply_aether(c)
end

-- Apply now and re-apply when Omarchy switches theme while Neovim is open.
function M.setup()
  M._added = M._added or {}
  if not M.apply() then
    return false
  end

  vim.api.nvim_create_autocmd("FocusGained", {
    callback = function()
      pcall(M.apply)
    end,
  })

  if uv.fs_stat(state_dir) then
    local handle = uv.new_fs_event()
    if handle then
      M._handle = handle
      local timer
      handle:start(state_dir, {}, function()
        if timer then
          timer:stop()
          timer:close()
        end
        timer = uv.new_timer()
        timer:start(
          250,
          0,
          vim.schedule_wrap(function()
            timer:stop()
            timer:close()
            timer = nil
            pcall(M.apply)
            vim.cmd.redraw()
          end)
        )
      end)
    end
  end

  return true
end

return M
