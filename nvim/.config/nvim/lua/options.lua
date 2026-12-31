local opt = vim.opt

opt.number = true
opt.relativenumber = false
opt.signcolumn = "yes"
opt.termguicolors = true
opt.cmdheight = 0
opt.laststatus = 3
opt.clipboard = "unnamedplus"
opt.updatetime = 250
opt.undofile = true
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.autoread = true
opt.winborder = "rounded"

vim.cmd("syntax on")

-- Pick up changes made on disk by AI agents / other tools.
vim.api.nvim_create_autocmd({ "FocusGained", "BufEnter", "CursorHold" }, {
  command = "silent! checktime",
})

-- Reopen a file where you left off (last cursor position is kept by shada).
vim.api.nvim_create_autocmd("BufReadPost", {
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    if mark[1] > 1 and mark[1] <= vim.api.nvim_buf_line_count(0) then
      vim.api.nvim_win_set_cursor(0, mark)
    end
  end,
})
