return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  config = function()
    local lualine = require("lualine")
    local lazy_status = require("lazy.status") -- to configure lazy pending updates count

    function _G.SetyReloadLualine()
      package.loaded["sethy.palette"] = nil
      local c = require("sethy.palette")

    local colors = {
      bg = c.bg,
      -- NONE follows the terminal, so the bar glasses with the window.
      -- The mode pill keeps its own color and stays solid.
      surface = "NONE",
      fg = c.fg,
      grey = c.comment,
      green = c.green,
      cyan = c.cyan,
      purple = c.purple,
      red = c.red,
      yellow = c.yellow,
      error = c.error,
      warn = c.warn,
    }
    local my_lualine_theme = {
      normal = {
        a = { fg = colors.bg, bg = colors.green, gui = "bold" },
        b = { fg = colors.fg, bg = colors.surface },
        c = { fg = colors.fg, bg = colors.surface },
      },
      insert = {
        a = { fg = colors.bg, bg = colors.cyan, gui = "bold" },
        b = { fg = colors.fg, bg = colors.surface },
      },
      visual = {
        a = { fg = colors.bg, bg = colors.purple, gui = "bold" },
        b = { fg = colors.fg, bg = colors.surface },
      },
      replace = {
        a = { fg = colors.bg, bg = colors.red, gui = "bold" },
        b = { fg = colors.fg, bg = colors.surface },
      },
      command = {
        a = { fg = colors.bg, bg = colors.yellow, gui = "bold" },
        b = { fg = colors.fg, bg = colors.surface },
      },
      inactive = {
        a = { fg = colors.grey, bg = colors.surface },
        b = { fg = colors.grey, bg = colors.surface },
        c = { fg = colors.grey, bg = colors.surface },
        x = { fg = colors.grey, bg = colors.surface },
        y = { fg = colors.grey, bg = colors.surface },
        z = { fg = colors.grey, bg = colors.surface },
      },
    }

    local mode = {
      "mode",
      separator = { right = "" },
    }

    local diff = {
      "diff",
      colored = true,
      symbols = { added = " ", modified = " ", removed = " " },
    }

    -- The filename lives in the winbar at the top (core/options.lua).
    local diagnostics = {
      "diagnostics",
      sources = { "nvim_diagnostic" },
      sections = { "error", "warn", "info" },
      symbols = { error = "󰅙 ", warn = "󰀪 ", info = "󰈐 ", hint = "󰠠 " },
      colored = true,
      update_in_insert = false,
      always_visible = false,
      diagnostics_color = {
        error = { fg = colors.error },
        warn = { fg = colors.warn },
        info = { fg = colors.cyan },
        hint = { fg = colors.green },
      },
    }

    local branch = {
      "branch",
      icon = { "", color = { fg = colors.cyan } },
      separator = { right = " " },
    }

      lualine.setup({
        icons_enabled = true,
        options = {
          theme = my_lualine_theme,
          component_separators = { left = "", right = "" },
          section_separators = { left = "", right = "" },
        },
        sections = {
          lualine_a = { mode },
          lualine_b = { branch },
          lualine_c = { diff, diagnostics },
          lualine_x = {
            {
              lazy_status.updates,
              cond = lazy_status.has_updates,
              color = { fg = colors.yellow },
            },
            { "filetype" },
          },
          lualine_y = {
            { "progress", separator = " ", padding = { left = 1, right = 0 } },
            { "location", padding = { left = 0, right = 1 } },
          },
          lualine_z = {},
        },
      })
    end

    _G.SetyReloadLualine()
  end,
}
