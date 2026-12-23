-- Auto-create missing parent directories before saving a file.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = vim.api.nvim_create_augroup("SetyAutoCreateDir", { clear = true }),
  desc = "Create parent directories on save",
  callback = function(ev)
    if ev.match:match("^%w%w+:[\\/][\\/]") then
      return
    end
    local file = (vim.uv or vim.loop).fs_realpath(ev.match) or ev.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})

-- Reload buffers automatically when modified outside Neovim (e.g., git or AI agents).
vim.api.nvim_create_autocmd({ "FocusGained", "TermClose", "TermLeave" }, {
  group = vim.api.nvim_create_augroup("SetyChecktime", { clear = true }),
  desc = "Check if file changed outside Neovim",
  callback = function()
    if vim.o.buftype ~= "nofile" then
      vim.cmd("checktime")
    end
  end,
})

-- Restore cursor to the last known position when reopening a file.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = vim.api.nvim_create_augroup("SetyLastLoc", { clear = true }),
  desc = "Go to last cursor location on buffer open",
  callback = function(ev)
    local exclude = { "gitcommit", "gitrebase" }
    local buf = ev.buf
    if vim.tbl_contains(exclude, vim.bo[buf].filetype) or vim.b[buf].sety_last_loc then
      return
    end
    vim.b[buf].sety_last_loc = true
    local mark = vim.api.nvim_buf_get_mark(buf, '"')
    local lcount = vim.api.nvim_buf_line_count(buf)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- Close auxiliary/read-only windows with `q`.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("SetyCloseWithQ", { clear = true }),
  desc = "Close utility buffers with q",
  pattern = {
    "checkhealth",
    "gitsigns-blame",
    "help",
    "lspinfo",
    "man",
    "notify",
    "qf",
    "startuptime",
  },
  callback = function(ev)
    vim.bo[ev.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", {
      buffer = ev.buf,
      silent = true,
      desc = "Close window",
    })
  end,
})

-- Reset cmdheight and equalize splits on terminal resize or session restore
-- (prevents `:restart` / AeroSpace resizes from leaving cmdheight expanded).
vim.api.nvim_create_autocmd({ "VimResized", "SessionLoadPost" }, {
  group = vim.api.nvim_create_augroup("SetyResizeSplits", { clear = true }),
  desc = "Reset cmdheight and equalize splits",
  callback = function()
    if vim.o.cmdheight ~= 1 then
      vim.o.cmdheight = 1
    end
    local current_tab = vim.fn.tabpagenr()
    vim.cmd("tabdo wincmd =")
    vim.cmd("tabnext " .. current_tab)
  end,
})
