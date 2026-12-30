local opts = { noremap = true, silent = true }

vim.g.mapleader = " "

-- Better up/down on wrapped lines while keeping count jumps (e.g. 5j) linewise.
vim.keymap.set({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true, desc = "Down" })
vim.keymap.set({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true, desc = "Up" })

-- Add undo break-points at punctuation in insert mode.
vim.keymap.set("i", ",", ",<c-g>u")
vim.keymap.set("i", ".", ".<c-g>u")
vim.keymap.set("i", ";", ";<c-g>u")

-- Line moves use Alt so visual J still joins lines.
vim.keymap.set("n", "<A-j>", "<cmd>execute 'move .+' . v:count1<cr>==", { desc = "Move line down" })
vim.keymap.set("n", "<A-k>", "<cmd>execute 'move .-' . (v:count1 + 1)<cr>==", { desc = "Move line up" })
vim.keymap.set("i", "<A-j>", "<esc><cmd>m .+1<cr>==gi", { desc = "Move line down" })
vim.keymap.set("i", "<A-k>", "<esc><cmd>m .-2<cr>==gi", { desc = "Move line up" })
vim.keymap.set("v", "<A-j>", ":<C-u>execute \"'<,'>move '>+\" . v:count1<cr>gv=gv", { desc = "Move selection down" })
vim.keymap.set(
  "v",
  "<A-k>",
  ":<C-u>execute \"'<,'>move '<-\" . (v:count1 + 1)<cr>gv=gv",
  { desc = "Move selection up" }
)

vim.keymap.set("n", "J", "mzJ`z")
vim.keymap.set("n", "<C-d>", "<C-d>zz", { desc = "move down in buffer with cursor centered" })
vim.keymap.set("n", "<C-u>", "<C-u>zz", { desc = "move up in buffer with cursor centered" })
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

vim.keymap.set("v", "<", "<gv", opts)
vim.keymap.set("v", ">", ">gv", opts)

-- paste over selection without losing yanked
vim.keymap.set("x", "p", [["_dP]])

vim.keymap.set("i", "<C-c>", "<Esc>")
vim.keymap.set("n", "<C-c>", ":nohl<CR>", { desc = "Clear search hl", silent = true })
-- <Esc> clears search highlighting on the way out (normal-mode Esc is a
-- no-op otherwise, so it's free; in insert mode it still escapes).
-- nohlsearch alone leaves the "/pattern" message lingering on the cmdline
-- (persistent messages), so wipe it too. Insert mode needs no extra help:
-- showmode replaces the message there and clears it on exit.
vim.keymap.set("n", "<Esc>", function()
  if vim.v.hlsearch == 1 then
    vim.cmd("nohlsearch")
    vim.api.nvim_echo({}, false, {})
  end
end, { silent = true, desc = "Clear search highlighting" })
vim.keymap.set("i", "<Esc>", function()
  vim.cmd("nohlsearch")
  return "<Esc>"
end, { expr = true, silent = true, desc = "Escape and clear search highlighting" })

-- Make current buffer file executable without invoking a shell (safe for spaces & metacharacters)
vim.keymap.set("n", "<leader>X", function()
  local path = vim.api.nvim_buf_get_name(0)
  if path == "" then
    vim.notify("No file associated with current buffer", vim.log.levels.WARN)
    return
  end
  vim.system({ "chmod", "+x", path }, {}, function(res)
    vim.schedule(function()
      if res.code == 0 then
        vim.notify("Made executable: " .. vim.fn.fnamemodify(path, ":t"), vim.log.levels.INFO)
      else
        vim.notify("chmod failed: " .. (res.stderr or ""), vim.log.levels.ERROR)
      end
    end)
  end)
end, { silent = true, desc = "makes file executable" })

local function cycle_buffer(step)
  local buffers = vim.tbl_filter(function(buf)
    return vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
  end, vim.api.nvim_list_bufs())
  if #buffers == 0 then
    return
  end
  local current = vim.api.nvim_get_current_buf()
  local index
  for i, buf in ipairs(buffers) do
    if buf == current then
      index = i
      break
    end
  end
  local target = index and buffers[((index - 1 + step) % #buffers) + 1]
    or (step > 0 and buffers[1] or buffers[#buffers])
  if target ~= current then
    vim.api.nvim_set_current_buf(target)
  end
end

vim.keymap.set("n", "]b", function()
  cycle_buffer(1)
end, { desc = "Next buffer" })
vim.keymap.set("n", "[b", function()
  cycle_buffer(-1)
end, { desc = "Previous buffer" })

vim.keymap.set("n", "<leader><tab><tab>", "<cmd>tabnew<CR>", { desc = "New tab" })
vim.keymap.set("n", "<leader><tab>d", "<cmd>tabclose<CR>", { desc = "Close tab" })
vim.keymap.set("n", "<leader><tab>]", "<cmd>tabnext<CR>", { desc = "Next tab" })
vim.keymap.set("n", "<leader><tab>[", "<cmd>tabprevious<CR>", { desc = "Previous tab" })

vim.keymap.set("n", "<leader>bs", "<cmd>update<CR>", { desc = "Save buffer" })

vim.keymap.set("n", "<leader>w|", "<C-w>v", { desc = "Split window right" })
vim.keymap.set("n", "<leader>w-", "<C-w>s", { desc = "Split window below" })
vim.keymap.set("n", "<leader>wd", "<C-w>c", { desc = "Close window" })

-- Ctrl-h/j/k/l move between windows (normal + terminal), matching Zed.
vim.keymap.set("n", "<C-h>", "<C-w>h", { desc = "Window left" })
vim.keymap.set("n", "<C-j>", "<C-w>j", { desc = "Window down" })
vim.keymap.set("n", "<C-k>", "<C-w>k", { desc = "Window up" })
vim.keymap.set("n", "<C-l>", "<C-w>l", { desc = "Window right" })

-- Terminal mode: easy escape and seamless window navigation.
vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", { desc = "Exit terminal mode" })
vim.keymap.set("t", "<C-h>", "<C-\\><C-n><C-w>h", { desc = "Window left" })
vim.keymap.set("t", "<C-j>", "<C-\\><C-n><C-w>j", { desc = "Window down" })
vim.keymap.set("t", "<C-k>", "<C-\\><C-n><C-w>k", { desc = "Window up" })
vim.keymap.set("t", "<C-l>", "<C-\\><C-n><C-w>l", { desc = "Window right" })

vim.keymap.set("n", "<leader>l", "<cmd>Lazy<cr>", { desc = "Lazy" })

-- Restart cleanly: close non-file plugin windows (e.g. explorer/trouble) so
-- :mksession doesn't save broken layouts or expand cmdheight on restore.
vim.keymap.set("n", "<leader>re", function()
  local has_normal_win = false
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.api.nvim_win_get_config(win).relative == "" and vim.bo[buf].buftype == "" then
      has_normal_win = true
      break
    end
  end
  if not has_normal_win then
    vim.cmd("restart! set cmdheight=1")
    return
  end
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      local buf = vim.api.nvim_win_get_buf(win)
      local is_float = vim.api.nvim_win_get_config(win).relative ~= ""
      local is_special = vim.bo[buf].buftype ~= "" and not vim.bo[buf].modified
      if is_float or is_special then
        pcall(vim.api.nvim_win_close, win, true)
      end
    end
  end
  vim.cmd("restart set cmdheight=1 | tabdo wincmd =")
end, {
  desc = "Restart Neovim (:restart)",
})
