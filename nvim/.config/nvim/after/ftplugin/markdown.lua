local set = vim.opt_local

set.textwidth = 80 -- move text to new line at 80 characters
set.linebreak = true
set.formatoptions:append("t")

-- Toggle Line Numbers (Visual Selection)
local function toggle_number_visual()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  local lines = vim.fn.getline(start_line, end_line)

  local has_numbers = false
  for i = 1, #lines do
    if lines[i]:match("^%s*%d+%.%s") then
      has_numbers = true
      break
    end
  end

  if has_numbers then
    for i = 1, #lines do
      lines[i] = lines[i]:gsub("^(%s*)%d+%.%s*", "%1")
    end
    vim.notify("Numbers removed", vim.log.levels.INFO)
  else
    for i = 1, #lines do
      if not lines[i]:match("^%s*$") then
        lines[i] = lines[i]:gsub("^(%s*)", "%1" .. i .. ". ", 1)
      end
    end
    vim.notify("Numbers added", vim.log.levels.INFO)
  end

  vim.fn.setline(start_line, lines)
end

-- Toggle Line Numbers for Current Line (Normal Mode)
local function toggle_number_current()
  local line_num = vim.fn.line(".")
  local line = vim.fn.getline(line_num)

  if line:match("^%s*%d+%.%s") then
    line = line:gsub("^(%s*)%d+%.%s*", "%1")
    vim.notify("Number removed", vim.log.levels.INFO)
  elseif not line:match("^%s*$") then
    line = line:gsub("^(%s*)", "%11. ", 1)
    vim.notify("Number added", vim.log.levels.INFO)
  end

  vim.fn.setline(line_num, line)
end

-- Toggle Bullet Points (Visual Selection)
local function toggle_bullet_visual()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  local lines = vim.fn.getline(start_line, end_line)

  local has_bullets = false
  for i = 1, #lines do
    if lines[i]:match("^%s*[%-%*%+]%s") then
      has_bullets = true
      break
    end
  end

  if has_bullets then
    for i = 1, #lines do
      lines[i] = lines[i]:gsub("^(%s*)[%-%*%+]%s*", "%1")
    end
    vim.notify("Bullets removed", vim.log.levels.INFO)
  else
    for i = 1, #lines do
      if not lines[i]:match("^%s*[%-%*%+]%s") and not lines[i]:match("^%s*%d+%.%s") then
        lines[i] = "- " .. lines[i]
      end
    end
    vim.notify("Bullets added", vim.log.levels.INFO)
  end

  vim.fn.setline(start_line, lines)
end

-- Toggle Bullet Points for Current Line (Normal Mode)
local function toggle_bullet_current()
  local line_num = vim.fn.line(".")
  local line = vim.fn.getline(line_num)

  if line:match("^%s*[%-%*%+]%s") then
    line = line:gsub("^(%s*)[%-%*%+]%s*", "%1")
    vim.notify("Bullet removed", vim.log.levels.INFO)
  elseif not line:match("^%s*%d+%.%s") then
    line = "- " .. line
    vim.notify("Bullet added", vim.log.levels.INFO)
  end

  vim.fn.setline(line_num, line)
end

-- Toggle Checkboxes (Visual Selection)
local function toggle_checkbox_visual()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  local lines = vim.fn.getline(start_line, end_line)

  local has_checkboxes = false
  for i = 1, #lines do
    if lines[i]:match("^%s*%-%s*%[.%]%s") then
      has_checkboxes = true
      break
    end
  end

  if has_checkboxes then
    for i = 1, #lines do
      lines[i] = lines[i]:gsub("^(%s*%-)%s*%[.%]%s*", "%1 ")
    end
    vim.notify("Checkboxes removed", vim.log.levels.INFO)
  else
    for i = 1, #lines do
      if lines[i]:match("^%s*%-%s") then
        lines[i] = lines[i]:gsub("^(%s*%-)%s*", "%1 [ ] ")
      elseif not lines[i]:match("^%s*$") then
        lines[i] = "- [ ] " .. lines[i]
      end
    end
    vim.notify("Checkboxes added", vim.log.levels.INFO)
  end

  vim.fn.setline(start_line, lines)
end

-- Toggle Checkboxes for Current Line (Normal Mode)
local function toggle_checkbox_current()
  local line_num = vim.fn.line(".")
  local line = vim.fn.getline(line_num)

  if line:match("^%s*%-%s*%[.%]%s") then
    line = line:gsub("^(%s*%-)%s*%[.%]%s*", "%1 ")
    vim.notify("Checkbox removed", vim.log.levels.INFO)
  elseif line:match("^%s*%-%s") then
    line = line:gsub("^(%s*%-)%s*", "%1 [ ] ")
    vim.notify("Checkbox added", vim.log.levels.INFO)
  elseif not line:match("^%s*$") then
    line = line:gsub("^(%s*)", "%1- [ ] ", 1)
    vim.notify("Checkbox added", vim.log.levels.INFO)
  else
    return
  end

  vim.fn.setline(line_num, line)
end

-- Toggle Task State (Visual Selection)
local function toggle_task_state_visual()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  local lines = vim.fn.getline(start_line, end_line)
  local changed = 0

  for i = 1, #lines do
    if lines[i]:match("^%s*%-%s*%[ %]") then
      lines[i] = lines[i]:gsub("^(%s*%-%s*)%[ %]", "%1[x]", 1)
      changed = changed + 1
    elseif lines[i]:match("^%s*%-%s*%[[xX]%]") then
      lines[i] = lines[i]:gsub("^(%s*%-%s*)%[[xX]%]", "%1[ ]", 1)
      changed = changed + 1
    end
  end

  if changed > 0 then
    vim.fn.setline(start_line, lines)
    vim.notify(changed .. " tasks toggled", vim.log.levels.INFO)
  else
    vim.notify("No checkboxes found to toggle", vim.log.levels.INFO)
  end
end

-- Toggle Task State for Current Line (Normal Mode)
local function toggle_task_state_current()
  local line_num = vim.fn.line(".")
  local line = vim.fn.getline(line_num)

  if line:match("^%s*%-%s*%[ %]") then
    line = line:gsub("^(%s*%-%s*)%[ %]", "%1[x]", 1)
    vim.notify("Task completed", vim.log.levels.INFO)
  elseif line:match("^%s*%-%s*%[[xX]%]") then
    line = line:gsub("^(%s*%-%s*)%[[xX]%]", "%1[ ]", 1)
    vim.notify("Task reopened", vim.log.levels.INFO)
  else
    vim.notify("No checkbox found to toggle", vim.log.levels.INFO)
    return
  end

  vim.fn.setline(line_num, line)
end

-- Smart List Toggle (Visual Selection)
local function smart_list_toggle_visual()
  local start_line = vim.fn.line("'<")
  local end_line = vim.fn.line("'>")
  local lines = vim.fn.getline(start_line, end_line)

  local has_numbers = false
  local has_checkboxes = false
  local has_bullets = false

  for i = 1, #lines do
    if lines[i]:match("^%s*%d+%.%s") then
      has_numbers = true
    elseif lines[i]:match("^%s*%-%s*%[.%]%s") then
      has_checkboxes = true
    elseif lines[i]:match("^%s*[%-%*%+]%s") then
      has_bullets = true
    end
  end

  if has_numbers then
    for i = 1, #lines do
      lines[i] = lines[i]:gsub("^(%s*)%d+%.%s*", "%1")
    end
    vim.notify("All formatting removed", vim.log.levels.INFO)
  elseif has_checkboxes then
    for i = 1, #lines do
      lines[i] = lines[i]:gsub("^(%s*)%-%s*%[.%]%s*", "%1")
      if not lines[i]:match("^%s*$") then
        lines[i] = lines[i]:gsub("^(%s*)", "%1" .. i .. ". ", 1)
      end
    end
    vim.notify("Converted to numbered list", vim.log.levels.INFO)
  elseif has_bullets then
    for i = 1, #lines do
      lines[i] = lines[i]:gsub("^(%s*)[%-%*%+]%s*", "%1- [ ] ")
    end
    vim.notify("Converted to checkboxes", vim.log.levels.INFO)
  else
    for i = 1, #lines do
      if not lines[i]:match("^%s*$") then
        lines[i] = lines[i]:gsub("^(%s*)", "%1- ", 1)
      end
    end
    vim.notify("Added bullets", vim.log.levels.INFO)
  end

  vim.fn.setline(start_line, lines)
end

-- Smart List Toggle for Current Line (Normal Mode)
local function smart_list_toggle_current()
  local line_num = vim.fn.line(".")
  local line = vim.fn.getline(line_num)

  if line:match("^%s*%d+%.%s") then
    line = line:gsub("^(%s*)%d+%.%s*", "%1")
    vim.notify("All formatting removed", vim.log.levels.INFO)
  elseif line:match("^%s*%-%s*%[.%]%s") then
    line = line:gsub("^(%s*)%-%s*%[.%]%s*", "%1")
    if not line:match("^%s*$") then
      line = line:gsub("^(%s*)", "%11. ", 1)
    end
    vim.notify("Converted to numbered list", vim.log.levels.INFO)
  elseif line:match("^%s*[%-%*%+]%s") then
    line = line:gsub("^(%s*)[%-%*%+]%s*", "%1- [ ] ")
    vim.notify("Converted to checkbox", vim.log.levels.INFO)
  elseif not line:match("^%s*$") then
    line = line:gsub("^(%s*)", "%1- ", 1)
    vim.notify("Added bullet", vim.log.levels.INFO)
  end

  vim.fn.setline(line_num, line)
end

-- Buffer-local commands for visual mode selections
vim.api.nvim_buf_create_user_command(0, "ToggleNumberVisual", toggle_number_visual, {})
vim.api.nvim_buf_create_user_command(0, "ToggleBulletVisual", toggle_bullet_visual, {})
vim.api.nvim_buf_create_user_command(0, "ToggleCheckboxVisual", toggle_checkbox_visual, {})
vim.api.nvim_buf_create_user_command(0, "ToggleTaskStateVisual", toggle_task_state_visual, {})
vim.api.nvim_buf_create_user_command(0, "SmartListToggleVisual", smart_list_toggle_visual, {})

-- List and checkbox keymaps under <leader>m (keeps native `t{char}` motion intact)
vim.keymap.set("v", "<leader>mn", ":<C-u>ToggleNumberVisual<CR>", {
  desc = "Toggle numbers on selected lines",
  buffer = true,
})
vim.keymap.set("v", "<leader>mb", ":<C-u>ToggleBulletVisual<CR>", {
  desc = "Toggle bullets on selected lines",
  buffer = true,
})
vim.keymap.set("v", "<leader>mc", ":<C-u>ToggleCheckboxVisual<CR>", {
  desc = "Toggle checkboxes on selected lines",
  buffer = true,
})
vim.keymap.set("v", "<leader>mt", ":<C-u>ToggleTaskStateVisual<CR>", {
  desc = "Toggle task state on selected lines",
  buffer = true,
})
vim.keymap.set("v", "<leader>ml", ":<C-u>SmartListToggleVisual<CR>", {
  desc = "Smart list toggle on selected lines",
  buffer = true,
})

vim.keymap.set("n", "<leader>mn", toggle_number_current, {
  desc = "Toggle numbers on current line",
  buffer = true,
})
vim.keymap.set("n", "<leader>mb", toggle_bullet_current, {
  desc = "Toggle bullets on current line",
  buffer = true,
})
vim.keymap.set("n", "<leader>mc", toggle_checkbox_current, {
  desc = "Toggle checkboxes on current line",
  buffer = true,
})
vim.keymap.set("n", "<leader>mt", toggle_task_state_current, {
  desc = "Toggle task state on current line",
  buffer = true,
})
vim.keymap.set("n", "<leader>ml", smart_list_toggle_current, {
  desc = "Smart list toggle on current line",
  buffer = true,
})

-- Atomic bulk task toggle across the whole buffer
local function set_all_tasks(done)
  local lines = vim.api.nvim_buf_get_lines(0, 0, -1, false)
  local changed = 0
  for i, line in ipairs(lines) do
    if done and line:match("^%s*%-%s*%[ %]") then
      lines[i] = line:gsub("^(%s*%-%s*)%[ %]", "%1[x]", 1)
      changed = changed + 1
    elseif not done and line:match("^%s*%-%s*%[[xX]%]") then
      lines[i] = line:gsub("^(%s*%-%s*)%[[xX]%]", "%1[ ]", 1)
      changed = changed + 1
    end
  end
  if changed == 0 then
    vim.notify("No matching tasks found", vim.log.levels.INFO)
    return
  end
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  local verb = done and "done" or "undone"
  vim.notify("Marked " .. changed .. " tasks as " .. verb, vim.log.levels.INFO)
end

vim.keymap.set("n", "<leader>tc", function()
  set_all_tasks(true)
end, { buffer = true, silent = true, desc = "Mark all tasks done" })

vim.keymap.set("n", "<leader>tu", function()
  set_all_tasks(false)
end, { buffer = true, silent = true, desc = "Mark all tasks undone" })

-- Toggle headings
local function toggle_heading(level)
  local line = vim.api.nvim_get_current_line()
  local cursor_pos = vim.api.nvim_win_get_cursor(0)

  local existing = line:match("^(#+%s*)") or ""
  local content = line:sub(#existing + 1)
  local current_level = line:match("^(#+)")

  local new_line
  if current_level and #current_level == level then
    new_line = content
  else
    new_line = string.rep("#", level) .. " " .. content
  end

  vim.api.nvim_set_current_line(new_line)
  local delta = #new_line - #line
  local max_col = math.max(0, #new_line - 1)
  local new_col = math.min(math.max(0, cursor_pos[2] + delta), max_col)
  vim.api.nvim_win_set_cursor(0, { cursor_pos[1], new_col })
end

for level = 1, 6 do
  vim.keymap.set("n", "<leader>h" .. level, function()
    toggle_heading(level)
  end, { buffer = true, desc = "Toggle H" .. level })
end

local markdown_buf = vim.api.nvim_get_current_buf()
vim.schedule(function()
  if not vim.api.nvim_buf_is_valid(markdown_buf) then
    return
  end
  local ok, wk = pcall(require, "which-key")
  if ok then
    wk.add({
      { "<leader>h", group = "Heading", buffer = markdown_buf },
      { "<leader>m", group = "Markdown", buffer = markdown_buf },
      { "<leader>t", group = "Tasks", buffer = markdown_buf },
    })
  end
end)
