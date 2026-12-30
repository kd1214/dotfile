local c = require("sethy.palette")

local lazygit_theme = {
  activeBorderColor = { c.green, "bold" },
  inactiveBorderColor = { c.neutral_600 },
  searchingActiveBorderColor = { c.yellow, "bold" },
  optionsTextColor = { c.cyan },
  selectedLineBgColor = { c.neutral_600 },
  inactiveViewSelectedLineBgColor = { c.neutral_700 },
  cherryPickedCommitFgColor = { c.green },
  cherryPickedCommitBgColor = { c.neutral_700 },
  markedBaseCommitFgColor = { c.cyan },
  markedBaseCommitBgColor = { c.neutral_700 },
  unstagedChangesColor = { c.error },
  defaultFgColor = { c.fg },
}

return {
  {
    "folke/snacks.nvim",
    priority = 1000,
    lazy = false,
    init = function()
      -- Rex supports the Kitty graphics protocol, but snacks.image only allowlists kitty/ghostty/wezterm.
      if vim.env.TERM_PROGRAM == "rex" and not vim.env.SNACKS_GHOSTTY then
        vim.env.SNACKS_GHOSTTY = "1"
      end
    end,
    opts = {
      lazygit = {
        config = {
          os = { editPreset = "nvim-remote" },
          gui = {
            nerdFontsVersion = "3",
            theme = lazygit_theme,
          },
        },
      },
      notifier = { enabled = true },
      styles = {
        input = {
          keys = {
            n_esc = { "<C-c>", { "cmp_close", "cancel" }, mode = "n", expr = true },
            i_esc = { "<C-c>", { "cmp_close", "stopinsert" }, mode = "i", expr = true },
          },
        },
      },
      bigfile = { enabled = true },
      input = { enabled = true },
      explorer = { enabled = true, replace_netrw = true },
      indent = { enabled = true, animate = { enabled = false } },
      quickfile = { enabled = true, exclude = { "latex" } },
      terminal = { enabled = true },
      words = { enabled = true },
      picker = {
        enabled = true,
        matchers = { frecency = true, cwd_bonus = false },
        exclude = { ".git", "node_modules", "dist", "build" },
        sources = {
          files = { hidden = true },
          grep = { hidden = true },
          explorer = { hidden = true },
          diagnostics = { severity = { min = vim.diagnostic.severity.INFO } },
          diagnostics_buffer = { severity = { min = vim.diagnostic.severity.INFO } },
        },
        formatters = {
          file = { filename_first = true, filename_only = false, icon_width = 2 },
        },
        icons = {
          diagnostics = {
            Error = "󰅙 ",
            Warn = "󰀪 ",
            Info = "󰈐 ",
            Hint = "󰠠 ",
          },
        },
        layout = {
          cycle = false,
          preset = function()
            return vim.o.columns >= 120 and "ivy" or "vertical"
          end,
        },
        layouts = {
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
          float = false,
          inline = true,
          max_width = 100,
          max_height = 40,
          wo = { wrap = false },
        },
        convert = { notify = true, command = "magick" },
        img_dirs = {
          "img",
          "images",
          "assets",
          "static",
          "public",
          "media",
          "attachments",
          "~/Downloads",
        },
      },
    },
    keys = {
      { "<leader><space>", function() require("snacks").picker.files() end, desc = "Find files" },
      { "<leader>/", function() require("snacks").picker.grep() end, desc = "Grep" },
      { "<leader>,", function() require("snacks").picker.buffers() end, desc = "Buffers" },
      { "<leader>ff", function() require("snacks").picker.files() end, desc = "Find files" },
      { "<leader>fb", function() require("snacks").picker.buffers() end, desc = "Find buffers" },
      { "<leader>fg", function() require("snacks").picker.git_files() end, desc = "Git files" },
      { "<leader>fr", function() require("snacks").picker.recent() end, desc = "Recent files" },
      { "<leader>fp", function() require("snacks").picker.projects() end, desc = "Projects" },
      { "<leader>fc", function() require("snacks").picker.files({ cwd = vim.fn.stdpath("config") }) end, desc = "Find nvim config" },
      { "<leader>ft", function() require("snacks").terminal.toggle() end, desc = "Toggle terminal" },
      { "]]", function() require("snacks").words.jump(vim.v.count1) end, desc = "Next reference" },
      { "[[", function() require("snacks").words.jump(-vim.v.count1) end, desc = "Prev reference" },
      { "<leader>sg", function() require("snacks").picker.grep() end, desc = "Grep" },
      { "<leader>sw", function() require("snacks").picker.grep_word() end, desc = "Grep word", mode = { "n", "x" } },
      { "<leader>ss", function() require("snacks").picker.lsp_symbols() end, desc = "Document symbols" },
      { "<leader>sS", function() require("snacks").picker.lsp_workspace_symbols() end, desc = "Workspace symbols" },
      { "<leader>sc", function() require("snacks").picker.commands() end, desc = "Commands" },
      { "<leader>sk", function() require("snacks").picker.keymaps({ layout = "ivy" }) end, desc = "Search keymaps" },
      { "<leader>sh", function() require("snacks").picker.help() end, desc = "Help pages" },
      { "<leader>sR", function() require("snacks").picker.resume() end, desc = "Resume last picker" },
      {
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
      { "<leader>bd", function() require("snacks").bufdelete() end, desc = "Delete buffer" },
      { "<leader>bo", function() require("snacks").bufdelete.other() end, desc = "Delete other buffers" },
      { "<leader>cR", function() require("snacks").rename.rename_file() end, desc = "Rename file" },
      { "<leader>gg", function() require("snacks").lazygit() end, desc = "Lazygit (repo)" },
      { "<leader>gG", function() require("snacks").lazygit({ cwd = vim.fn.getcwd() }) end, desc = "Lazygit (cwd)" },
      { "<leader>gl", function() require("snacks").lazygit.log() end, desc = "Lazygit log" },
      { "<leader>gf", function() require("snacks").lazygit.log_file() end, desc = "Lazygit file history" },
      { "<leader>gd", function() require("snacks").picker.git_diff() end, desc = "Git diff" },
      { "<leader>gs", function() require("snacks").picker.git_branches({ layout = "select" }) end, desc = "Git branches" },
      { "<leader>xx", function() require("snacks").picker.diagnostics() end, desc = "Workspace diagnostics" },
      { "<leader>xX", function() require("snacks").picker.diagnostics_buffer() end, desc = "Buffer diagnostics" },
    },
  },
}
