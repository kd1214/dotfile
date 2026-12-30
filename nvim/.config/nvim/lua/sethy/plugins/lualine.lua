return {
  "nvim-lualine/lualine.nvim",
  event = "VeryLazy",
  config = function()
    local lualine = require("lualine")
    local lazy_status = require("lazy.status")
    local c = require("sethy.palette")

    local surface = "NONE"
    local my_lualine_theme = {
      normal = {
        a = { fg = c.bg, bg = c.green, gui = "bold" },
        b = { fg = c.fg, bg = surface },
        c = { fg = c.fg, bg = surface },
      },
      insert = {
        a = { fg = c.bg, bg = c.cyan, gui = "bold" },
        b = { fg = c.fg, bg = surface },
      },
      visual = {
        a = { fg = c.bg, bg = c.purple, gui = "bold" },
        b = { fg = c.fg, bg = surface },
      },
      replace = {
        a = { fg = c.bg, bg = c.red, gui = "bold" },
        b = { fg = c.fg, bg = surface },
      },
      command = {
        a = { fg = c.bg, bg = c.yellow, gui = "bold" },
        b = { fg = c.fg, bg = surface },
      },
      inactive = {
        a = { fg = c.comment, bg = surface },
        b = { fg = c.comment, bg = surface },
        c = { fg = c.comment, bg = surface },
        x = { fg = c.comment, bg = surface },
        y = { fg = c.comment, bg = surface },
        z = { fg = c.comment, bg = surface },
      },
    }

    lualine.setup({
      icons_enabled = true,
      options = {
        theme = my_lualine_theme,
        component_separators = { left = "", right = "" },
        section_separators = { left = "", right = "" },
      },
      sections = {
        lualine_a = { { "mode", separator = { right = "" } } },
        lualine_b = { { "branch", icon = { "", color = { fg = c.cyan } }, separator = { right = " " } } },
        lualine_c = {
          { "diff", colored = true, symbols = { added = " ", modified = " ", removed = " " } },
          {
            "diagnostics",
            sources = { "nvim_diagnostic" },
            sections = { "error", "warn", "info" },
            symbols = { error = "󰅙 ", warn = "󰀪 ", info = "󰈐 ", hint = "󰠠 " },
            colored = true,
            update_in_insert = false,
            always_visible = false,
            diagnostics_color = {
              error = { fg = c.error },
              warn = { fg = c.warn },
              info = { fg = c.cyan },
              hint = { fg = c.green },
            },
          },
        },
        lualine_x = {
          { lazy_status.updates, cond = lazy_status.has_updates, color = { fg = c.yellow } },
          { "filetype" },
        },
        lualine_y = {
          { "progress", separator = " ", padding = { left = 1, right = 0 } },
          { "location", padding = { left = 0, right = 1 } },
        },
        lualine_z = {},
      },
    })
  end,
}
