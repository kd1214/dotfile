local c = require("sethy.palette")

local function wrap_text(text, max_width)
  local out = {}
  local width = math.max(max_width, 20)
  for _, para in ipairs(vim.split(text or "", "\n", { plain = true })) do
    if para == "" then
      out[#out + 1] = ""
    else
      local line = ""
      local cur_w = 0
      for word in para:gmatch("%S+") do
        local w = vim.fn.strdisplaywidth(word)
        if line == "" then
          if w <= width then
            line = word
            cur_w = w
          else
            -- Hard-wrap a single token longer than the pane width.
            local buf, bw = "", 0
            for ch in word:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
              local cw = vim.fn.strdisplaywidth(ch)
              if bw + cw > width and buf ~= "" then
                out[#out + 1] = buf
                buf, bw = ch, cw
              else
                buf, bw = buf .. ch, bw + cw
              end
            end
            line, cur_w = buf, bw
          end
        elseif cur_w + 1 + w <= width then
          line = line .. " " .. word
          cur_w = cur_w + 1 + w
        else
          out[#out + 1] = line
          if w <= width then
            line, cur_w = word, w
          else
            local buf, bw = "", 0
            for ch in word:gmatch("[%z\1-\127\194-\244][\128-\191]*") do
              local cw = vim.fn.strdisplaywidth(ch)
              if bw + cw > width and buf ~= "" then
                out[#out + 1] = buf
                buf, bw = ch, cw
              else
                buf, bw = buf .. ch, bw + cw
              end
            end
            line, cur_w = buf, bw
          end
        end
      end
      if line ~= "" then
        out[#out + 1] = line
      end
    end
  end
  return out
end

local function diag_virt_lines(diag, picker, indent)
  indent = indent or "   "
  local win_w = 60
  if picker and picker.list and picker.list.win and picker.list.win:win_valid() then
    win_w = vim.api.nvim_win_get_width(picker.list.win.win)
  end
  local max_w = math.max(win_w - vim.fn.strdisplaywidth(indent) - 2, 20)
  local wrapped = wrap_text(diag.message or "", max_w)
  local vlines = {}
  for _, line in ipairs(wrapped) do
    vlines[#vlines + 1] = {
      { indent, "Comment" },
      { line, "Normal" },
    }
  end
  if diag.code or diag.source then
    local meta = { { indent, "Comment" } }
    if diag.code then
      meta[#meta + 1] = { ("(%s)"):format(diag.code), "SnacksPickerDiagnosticCode" }
    end
    if diag.source then
      meta[#meta + 1] = { (diag.code and " " or "") .. diag.source, "SnacksPickerDiagnosticSource" }
    end
    vlines[#vlines + 1] = meta
  end
  return vlines
end

return {
  -- HACK: docs @ https://github.com/folke/snacks.nvim/blob/main/docs
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    init = function()
      -- Rex is built on libghostty and supports the Kitty graphics protocol,
      -- but snacks.image only allowlists kitty, ghostty, and wezterm.
      if vim.env.TERM_PROGRAM == "rex" and not vim.env.SNACKS_GHOSTTY then
        vim.env.SNACKS_GHOSTTY = "1"
      end
    end,
    -- NOTE: Options
    opts = {
      lazygit = {
        -- Same palette colors as lazygit/.config/lazygit/config.yml.
        -- Snacks appends its own theme after that file, so this copy is what Neovim shows.
        -- Note: snacks sets LG_CONFIG_FILE to (App Support config, snacks theme).
        -- The App Support config.yml is a symlink to ~/.config/lazygit/config.yml,
        -- so diffRenderers from that file are visible in lazygit opened from Neovim.
        config = {
          os = { editPreset = "nvim-remote" },
          gui = {
            nerdFontsVersion = "3",
            theme = {
              activeBorderColor = { c.green, "bold" },
              inactiveBorderColor = { c.scrollbar },
              searchingActiveBorderColor = { c.yellow, "bold" },
              optionsTextColor = { c.cyan },
              selectedLineBgColor = { c.cursorline },
              inactiveViewSelectedLineBgColor = { c.codeblock },
              cherryPickedCommitFgColor = { c.green },
              cherryPickedCommitBgColor = { c.codeblock },
              markedBaseCommitFgColor = { c.cyan },
              markedBaseCommitBgColor = { c.codeblock },
              unstagedChangesColor = { c.error },
              defaultFgColor = { c.fg },
            },
          },
        },
      },
      notify = { enabled = false },
      notifier = { enabled = false },
      styles = {
        input = {
          keys = {
            n_esc = { "<C-c>", { "cmp_close", "cancel" }, mode = "n", expr = true },
            i_esc = { "<C-c>", { "cmp_close", "stopinsert" }, mode = "i", expr = true },
          },
        },
      },
      -- Snacks Modules
      bigfile = {
        enabled = true,
      },
      input = {
        enabled = true,
      },
      -- Project tree. Opening a directory uses this instead of netrw.
      explorer = {
        enabled = true,
        replace_netrw = true,
      },
      indent = {
        enabled = true,
        animate = { enabled = false },
      },
      quickfile = {
        enabled = true,
        exclude = { "latex" },
      },
      terminal = {
        enabled = true,
      },
      words = {
        enabled = true,
      },
      -- HACK: read picker docs @ https://github.com/folke/snacks.nvim/blob/main/docs/picker.md
      picker = {
        enabled = true,
        matchers = {
          frecency = true,
          cwd_bonus = false,
        },
        exclude = {
          ".git",
          "node_modules",
          "dist",
          "build",
        },
        -- Dot directories are part of this repo. Gitignored files stay hidden.
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = { hidden = true },
          -- Match the rest of the diagnostic setup by hiding HINT noise.
          -- Multi-line display: line 1 shows colored relative path/filename:line,
          -- virt_lines below show the full wrapped diagnostic message, code, and source.
          diagnostics = {
            severity = { min = vim.diagnostic.severity.INFO },
            format = function(item, picker)
              local ret = {}
              local diag = item.item
              if item.severity then
                vim.list_extend(ret, require("snacks.picker.format").severity(item, picker))
              end
              if item.file and item.file ~= "" then
                local rel = vim.fn.fnamemodify(item.file, ":.")
                local dir = vim.fn.fnamemodify(rel, ":h")
                local base = vim.fn.fnamemodify(rel, ":t")
                local lnum = item.pos and item.pos[1] or (diag.lnum + 1)
                if dir ~= "." and dir ~= "" then
                  ret[#ret + 1] = { dir .. "/", "Comment" }
                end
                ret[#ret + 1] = { base, "Directory" }
                ret[#ret + 1] = { ":" .. lnum, "Number" }
              end

              ret[#ret + 1] = {
                col = 0,
                virt_lines = diag_virt_lines(diag, picker, "   "),
              }
              return ret
            end,
          },
          diagnostics_buffer = {
            severity = { min = vim.diagnostic.severity.INFO },
            format = function(item, picker)
              local ret = {}
              local diag = item.item
              if item.severity then
                vim.list_extend(ret, require("snacks.picker.format").severity(item, picker))
              end
              local lnum = item.pos and item.pos[1] or (diag.lnum + 1)
              ret[#ret + 1] = { tostring(lnum), "Number" }
              ret[#ret + 1] = { " │ ", "Comment" }
              local msg = (vim.split(diag.message or "", "\n", { plain = true })[1]) or ""
              ret[#ret + 1] = { msg }
              if diag.code or diag.source then
                local rest = vim.split(diag.message or "", "\n", { plain = true })
                if #rest > 1 then
                  ret[#ret + 1] = {
                    col = 0,
                    virt_lines = diag_virt_lines(
                      { message = table.concat(rest, "\n", 2), code = diag.code, source = diag.source },
                      picker,
                      "   "
                    ),
                  }
                else
                  if diag.code then
                    ret[#ret + 1] = { (" (%s)"):format(diag.code), "SnacksPickerDiagnosticCode" }
                  end
                  if diag.source then
                    ret[#ret + 1] = { " " .. diag.source, "SnacksPickerDiagnosticSource" }
                  end
                end
              end
              return ret
            end,
          },
        },
        formatters = {
          file = {
            filename_first = true,
            filename_only = false,
            icon_width = 2,
          },
        },
        icons = {
          git = {
            staged    = "✔",
            added     = "✚",
            modified  = "✱",
            deleted   = "✖",
            renamed   = "➜",
            unmerged  = "⚑",
            untracked = "?",
            ignored   = "⊘",
          },
          diagnostics = {
            Error = "󰅙",
            Warn = "󰀪",
            Info = "󰈐",
          },
        },
        layout = {
          -- presets options : "default" , "ivy" , "ivy-split" , "telescope" , "vscode", "select" , "sidebar"
          -- override picker layout in keymaps function as a param below
          preset = "ivy",
          cycle = false,
        },
        layouts = {
          select = {
            preview = false,
            layout = {
              backdrop = false,
              width = 0.6,
              min_width = 80,
              height = 0.4,
              min_height = 10,
              box = "vertical",
              border = "rounded",
              title = "{title}",
              title_pos = "center",
              { win = "input", height = 1, border = "bottom" },
              { win = "list", border = "none" },
              { win = "preview", title = "{preview}", width = 0.6, height = 0.4, border = "top" },
            },
          },
          telescope = {
            reverse = true, -- set to false for search bar to be on top
            layout = {
              box = "horizontal",
              backdrop = false,
              width = 0.8,
              height = 0.9,
              border = "none",
              {
                box = "vertical",
                { win = "list", title = " Results ", title_pos = "center", border = "rounded" },
                {
                  win = "input",
                  height = 1,
                  border = "rounded",
                  title = "{title} {live} {flags}",
                  title_pos = "center",
                },
              },
              {
                win = "preview",
                title = "{preview:Preview}",
                width = 0.50,
                border = "rounded",
                title_pos = "center",
              },
            },
          },
          ivy = {
            layout = {
              box = "vertical",
              backdrop = false,
              row = -1,
              width = 0,
              height = 0.7,
              border = "top",
              title = " {title} {live} {flags}",
              title_pos = "left",
              { win = "input", height = 1, border = "bottom" },
              {
                box = "horizontal",
                { win = "list", border = "none" },
                { win = "preview", title = "{preview}", width = 0.5, border = "left" },
              },
            },
          },
        },
      },
      image = {
        enabled = true,
        doc = {
          float = false, -- show image on cursor hover
          inline = true, -- show image inline
          max_width = 50,
          max_height = 30,
          wo = {
            wrap = false,
          },
        },
        convert = {
          notify = true,
          command = "magick",
        },
        img_dirs = {
          "img",
          "images",
          "assets",
          "static",
          "public",
          "media",
          "attachments",
          "Archives/All-Vault-Images/",
          "~/Library",
          "~/Downloads",
        },
      },
      dashboard = {
        enabled = true,
        sections = {
          { section = "header" },
          { section = "keys", gap = 1, padding = 1 },
          { section = "startup" },
          -- {
          --     section = "terminal",
          --     cmd = "ascii-image-converter ~/Desktop/Others/profile.png -C -c",
          --     random = 15,
          --     pane = 2,
          --     indent = 15,
          --     height = 20,
          -- },
        },
      },
    },
    -- NOTE: Keymaps
    keys = {
      {
        "<leader><space>",
        function()
          require("snacks").picker.files()
        end,
        desc = "Find files",
      },
      {
        "<leader>/",
        function()
          require("snacks").picker.grep()
        end,
        desc = "Grep",
      },
      {
        "<leader>,",
        function()
          require("snacks").picker.buffers()
        end,
        desc = "Buffers",
      },

      {
        "<leader>ff",
        function()
          require("snacks").picker.files()
        end,
        desc = "Find files",
      },
      {
        "<leader>fb",
        function()
          require("snacks").picker.buffers()
        end,
        desc = "Find buffers",
      },
      {
        "<leader>f<Tab>",
        function()
          local items = {}
          for _, tab in ipairs(vim.api.nvim_list_tabpages()) do
            local win = vim.api.nvim_tabpage_get_win(tab)
            local buf = vim.api.nvim_win_get_buf(win)
            local path = vim.api.nvim_buf_get_name(buf)
            local name = path == "" and "[No Name]" or vim.fn.fnamemodify(path, ":~:.")
            local current = tab == vim.api.nvim_get_current_tabpage() and " *" or ""
            items[#items + 1] = {
              text = vim.api.nvim_tabpage_get_number(tab) .. "  " .. name .. current,
              file = path ~= "" and path or nil,
              tabpage = tab,
            }
          end
          require("snacks").picker.pick({
            title = "Tabs",
            items = items,
            format = "text",
            preview = "file",
            confirm = function(picker, item)
              picker:close()
              if item and item.tabpage then
                vim.api.nvim_set_current_tabpage(item.tabpage)
              end
            end,
          })
        end,
        desc = "Find tabs",
      },
      {
        "<leader>fg",
        function()
          require("snacks").picker.git_files()
        end,
        desc = "Git files",
      },
      {
        "<leader>fr",
        function()
          require("snacks").picker.recent()
        end,
        desc = "Recent files",
      },
      {
        "<leader>fp",
        function()
          require("snacks").picker.projects()
        end,
        desc = "Projects",
      },
      {
        "<leader>fc",
        function()
          require("snacks").picker.files({ cwd = vim.fn.stdpath("config") })
        end,
        desc = "Find nvim config",
      },
      {
        "<leader>ft",
        function()
          require("snacks").terminal.toggle()
        end,
        desc = "Toggle terminal",
      },
      {
        "]]",
        function()
          require("snacks").words.jump(vim.v.count1)
        end,
        desc = "Next reference",
      },
      {
        "[[",
        function()
          require("snacks").words.jump(-vim.v.count1)
        end,
        desc = "Prev reference",
      },

      {
        "<leader>sg",
        function()
          require("snacks").picker.grep()
        end,
        desc = "Grep",
      },
      {
        "<leader>sw",
        function()
          require("snacks").picker.grep_word()
        end,
        desc = "Grep word",
        mode = { "n", "x" },
      },
      {
        "<leader>ss",
        function()
          require("snacks").picker.lsp_symbols()
        end,
        desc = "Document symbols",
      },
      {
        "<leader>sS",
        function()
          require("snacks").picker.lsp_workspace_symbols()
        end,
        desc = "Workspace symbols",
      },
      {
        "<leader>sc",
        function()
          require("snacks").picker.commands()
        end,
        desc = "Commands",
      },
      {
        "<leader>sk",
        function()
          require("snacks").picker.keymaps({ layout = "ivy" })
        end,
        desc = "Search keymaps",
      },
      {
        "<leader>sh",
        function()
          require("snacks").picker.help()
        end,
        desc = "Help pages",
      },
      {
        "<leader>sR",
        function()
          require("snacks").picker.resume()
        end,
        desc = "Resume last picker",
      },

      {
        -- Smart toggle: open when closed, focus when open but unfocused,
        -- close when already focused.
        "<leader>e",
        function()
          local explorer = require("snacks").picker.get({ source = "explorer" })[1]
          if not explorer then
            require("snacks").explorer()
          elseif explorer:is_focused() then
            explorer:close()
          else
            explorer:focus()
          end
        end,
        desc = "Project explorer",
      },
      { "<leader>bb", "<cmd>e #<cr>", desc = "Switch to other buffer" },
      {
        "<leader>bd",
        function()
          require("snacks").bufdelete()
        end,
        desc = "Delete buffer",
      },
      {
        "<leader>bo",
        function()
          require("snacks").bufdelete.other()
        end,
        desc = "Delete other buffers",
      },
      {
        "<leader>cR",
        function()
          require("snacks").rename.rename_file()
        end,
        desc = "Rename file",
      },

      {
        "<leader>gg",
        function()
          require("snacks").lazygit()
        end,
        desc = "Lazygit (repo)",
      },
      {
        "<leader>gG",
        function()
          require("snacks").lazygit({ cwd = vim.fn.getcwd() })
        end,
        desc = "Lazygit (cwd)",
      },
      {
        "<leader>gl",
        function()
          require("snacks").lazygit.log()
        end,
        desc = "Lazygit log",
      },
      {
        "<leader>gf",
        function()
          require("snacks").lazygit.log_file()
        end,
        desc = "Lazygit file history",
      },
      {
        "<leader>gd",
        function()
          require("snacks").picker.git_diff()
        end,
        desc = "Git diff",
      },
      {
        "<leader>gs",
        function()
          require("snacks").picker.git_branches({ layout = "select" })
        end,
        desc = "Git branches",
      },

      {
        "<leader>xx",
        function()
          require("snacks").picker.diagnostics()
        end,
        desc = "Workspace diagnostics",
      },
      {
        "<leader>xX",
        function()
          require("snacks").picker.diagnostics_buffer()
        end,
        desc = "Buffer diagnostics",
      },
    },
  },
  -- NOTE: todo comments w/ snacks
  {
    "folke/todo-comments.nvim",
    event = { "BufReadPre", "BufNewFile" },
    optional = true,
    keys = {
      {
        "<leader>st",
        function()
          require("snacks").picker.todo_comments()
        end,
        desc = "Todo",
      },
      {
        "<leader>sT",
        function()
          require("snacks").picker.todo_comments({ keywords = { "TODO", "FORGETNOT", "FIXME" } })
        end,
        desc = "Todo / FIXME",
      },
    },
  },
}
