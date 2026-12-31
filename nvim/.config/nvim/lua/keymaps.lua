-- Keymaps. Every mapping has a description (which-key displays them).
local map = vim.keymap.set
local pick = require("mini.pick")
local files = require("mini.files")
local gs = require("gitsigns")
local conform = require("conform")

local function explorer()
  local path = vim.api.nvim_buf_get_name(0)
  files.open(path ~= "" and path or vim.fn.getcwd())
end

local function delete_other_buffers()
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if buf ~= vim.api.nvim_get_current_buf() and vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buflisted then
      pcall(vim.cmd, "bdelete " .. buf)
    end
  end
end

local function lazygit()
  local w, h = vim.o.columns - 10, vim.o.lines - 6
  local win = vim.api.nvim_open_win(vim.api.nvim_create_buf(false, true), true, {
    relative = "editor",
    width = w,
    height = h,
    row = math.max(0, math.floor((vim.o.lines - h) / 2) - 1),
    col = math.max(0, math.floor((vim.o.columns - w) / 2)),
    style = "minimal",
    border = "rounded",
  })
  vim.cmd.terminal("lazygit")
  vim.cmd.startinsert()
  vim.keymap.set("n", "q", function()
    pcall(vim.api.nvim_win_close, win, true)
  end, { buffer = true })
end

local function next_hunk()
  gs.nav_hunk("next")
end
local function prev_hunk()
  gs.nav_hunk("prev")
end
local function blame_line()
  gs.blame_line({ full = true })
end
local function grep_word()
  pick.builtin.grep({ pattern = vim.fn.expand("<cword>") })
end
local function format_buffer()
  conform.format({ async = true, lsp_format = "fallback" })
end

-- General
map("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
map("n", "<leader>q", "<cmd>q<CR>", { desc = "Quit window" })

-- Buffers
map("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })
map("n", "<leader>bo", delete_other_buffers, { desc = "Delete other buffers" })
map("n", "<leader>bb", "<cmd>edit #<CR>", { desc = "Switch to other buffer" })
map("n", "]b", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "[b", "<cmd>bprevious<CR>", { desc = "Previous buffer" })

-- Files / picker
map("n", "-", explorer, { desc = "Explorer" })
map("n", "<leader>e", explorer, { desc = "Explorer" })
map("n", "<leader>ff", pick.builtin.files, { desc = "Find files" })
map("n", "<leader>fg", pick.builtin.grep_live, { desc = "Live grep" })
map("n", "<leader>fb", pick.builtin.buffers, { desc = "Buffers" })
map("n", "<leader>fw", grep_word, { desc = "Grep word" })
map("n", "<leader>fh", pick.builtin.help, { desc = "Help tags" })
map("n", "<leader>fr", pick.builtin.resume, { desc = "Resume picker" })

-- Git
map("n", "]c", next_hunk, { desc = "Next hunk" })
map("n", "[c", prev_hunk, { desc = "Previous hunk" })
map("n", "<leader>gp", gs.preview_hunk_inline, { desc = "Preview hunk inline" })
map("n", "<leader>gs", gs.stage_hunk, { desc = "Stage hunk" })
map("n", "<leader>gr", gs.reset_hunk, { desc = "Reset hunk" })
map("n", "<leader>gb", blame_line, { desc = "Blame line" })
map("n", "<leader>gd", gs.diffthis, { desc = "Diff against index" })
map("n", "<leader>gg", "<cmd>CodeDiff<CR>", { desc = "Review changes (CodeDiff)" })
map("n", "<leader>gh", "<cmd>CodeDiff history %<CR>", { desc = "File history (CodeDiff)" })
map("n", "<leader>gl", lazygit, { desc = "Lazygit" })

-- Code
map("n", "<leader>cf", format_buffer, { desc = "Format" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line diagnostics" })
map("n", "]d", function()
  vim.diagnostic.jump({ count = 1 })
end, { desc = "Next diagnostic" })
map("n", "[d", function()
  vim.diagnostic.jump({ count = -1 })
end, { desc = "Previous diagnostic" })

-- LSP (buffer-local)
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local function lsp_map(mode, lhs, rhs, desc)
      map(mode, lhs, rhs, { buffer = args.buf, desc = desc })
    end
    lsp_map("n", "gd", vim.lsp.buf.definition, "Goto Definition")
    lsp_map("n", "gr", vim.lsp.buf.references, "References")
    lsp_map("n", "gI", vim.lsp.buf.implementation, "Goto Implementation")
    lsp_map("n", "gy", vim.lsp.buf.type_definition, "Goto Type Definition")
    lsp_map("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
    lsp_map("n", "K", vim.lsp.buf.hover, "Hover")
    lsp_map("n", "gK", vim.lsp.buf.signature_help, "Signature Help")
    lsp_map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
    lsp_map("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
  end,
})
