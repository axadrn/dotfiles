-- Save and restore the last session natively (tabs, windows, buffers, cwd).
local M = {}

local session_file = vim.fs.joinpath(vim.fn.stdpath("state"), "session.vim")

local function interactive()
  return #vim.api.nvim_list_uis() > 0
end

function M.setup()
  vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,localoptions"

  vim.api.nvim_create_autocmd("VimEnter", {
    callback = function()
      if not interactive() or vim.fn.argc() > 0 or vim.fn.filereadable(session_file) == 0 then
        return
      end
      pcall(vim.cmd, "silent! source " .. vim.fn.fnameescape(session_file))
    end,
  })

  vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
      if not interactive() or vim.bo.filetype == "gitcommit" or vim.fn.expand("%:t") == "COMMIT_EDITMSG" then
        return
      end
      vim.fn.mkdir(vim.fs.dirname(session_file), "p")
      pcall(vim.cmd, "silent! mksession! " .. vim.fn.fnameescape(session_file))
    end,
  })
end

return M
