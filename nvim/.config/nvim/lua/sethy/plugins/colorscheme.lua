return {
  -- Eldritch Dark theme driven by sethy.palette.
  {
    "eldritch-theme/eldritch.nvim",
    lazy = false,
    priority = 1000,
    config = function()
      local c = require("sethy.palette")
      local util = require("eldritch.util")
      vim.o.background = "dark"
      util.bg = c.bg
      util.fg = c.fg

      require("eldritch").setup({
        transparent = true,
        terminal_colors = true,
        styles = {
          comments = { italic = true },
          keywords = { italic = true },
          functions = {},
          variables = {},
          sidebars = "transparent",
          floats = "transparent",
        },
        sidebars = { "qf", "help" },
        dim_inactive = false,
        on_colors = function(colors)
          local mapped = {
            bg = c.bg,
            fg = c.fg,
            selection = c.selection,
            comment = c.comment,
            red = c.red,
            orange = c.orange,
            yellow = c.yellow,
            green = c.green,
            purple = c.purple,
            cyan = c.cyan,
            pink = c.pink,
            bright_red = c.red,
            bright_green = c.green,
            bright_yellow = c.yellow,
            bright_blue = c.purple,
            bright_magenta = c.pink,
            bright_cyan = c.cyan,
            bright_white = c.fg,
            menu = c.bg,
            visual = c.selection,
            gutter_fg = c.selection,
            nontext = c.selection,
            white = c.fg,
            black = c.bg,
            git = { change = c.cyan, add = c.green, delete = c.error },
            gitSigns = { change = c.cyan, add = c.green, delete = c.error },
            bg_dark = c.cursorline,
            bg_highlight = c.status,
            terminal_black = c.cursorline,
            fg_dark = c.fg,
            fg_gutter = c.cursorline,
            dark3 = c.cursorline,
            dark5 = c.cursorline,
            bg_visual = c.selection,
            dark_cyan = c.cyan,
            magenta = c.pink,
            magenta2 = c.pink,
            magenta3 = c.pink,
            dark_yellow = c.yellow,
            dark_green = c.green,
            bg_popup = c.status,
            bg_statusline = c.status,
            bg_search = c.selection,
            fg_sidebar = c.fg,
            fg_float = c.fg,
            border = c.cursorline,
            border_highlight = c.comment,
          }
          for key, value in pairs(mapped) do
            colors[key] = value
          end
          util.bg = c.bg
          util.fg = c.fg
          colors.diff = {
            add = util.darken(c.green, 0.15),
            delete = util.darken(c.error, 0.15),
            change = util.darken(c.cyan, 0.15),
            text = c.cyan,
          }
          colors.delta = {
            add = util.darken(c.green, 0.45),
            delete = util.darken(c.error, 0.45),
          }
        end,
        on_highlights = function(hl, _)
          local mapped = {
            DiffChange = { bg = c.cyan, fg = c.bg },
            DiffDelete = { bg = c.error, fg = c.bg },
            DiffAdd = { bg = c.green, fg = c.bg },
            CursorLine = { bg = c.cursorline },
            LineNr = { fg = c.selection },
            Cursor = { bg = c.cursor },
            lCursor = { bg = c.cursor },
            CursorIM = { bg = c.cursor },
            ["@markup.strong"] = { fg = c.cursor, bold = true },
            ["@markup.raw.markdown_inline"] = { fg = c.pink },
            Folded = { bg = "NONE" },
            SpellBad = { sp = c.error, undercurl = true, bold = true, italic = true },
            SpellCap = { sp = c.warn, undercurl = true, bold = true, italic = true },
            SpellLocal = { sp = c.warn, undercurl = true, bold = true, italic = true },
            SpellRare = { sp = c.purple, undercurl = true, bold = true, italic = true },
            RenderMarkdownCode = { bg = c.codeblock },
            RenderMarkdownQuote = { fg = c.warn },
            NormalFloat = { bg = "NONE" },
            FloatBorder = { fg = c.green, bg = "NONE" },
            FloatTitle = { fg = c.green, bg = "NONE" },
            FloatFooter = { fg = c.green, bg = "NONE" },
            Visual = { bg = c.selection, fg = c.bg },
            PreProc = { fg = c.orange },
            ["@operator"] = { fg = c.green },
            DiagnosticVirtualTextError = { bg = "NONE", fg = c.error },
            DiagnosticVirtualTextWarn = { bg = "NONE", fg = c.warn },
            DiagnosticVirtualTextInfo = { bg = "NONE", fg = c.cyan },
            DiagnosticVirtualTextHint = { bg = "NONE", fg = c.green },
            DiagnosticVirtualTextOk = { bg = "NONE", fg = c.green },
            DiagnosticInfo = { fg = c.cyan },
            DiagnosticHint = { fg = c.green },
            LspInlayHint = { fg = c.comment, bg = "NONE", italic = true },
            MiniIconsGrey = { fg = c.comment },
            MiniIconsGreen = { fg = c.green },
            MiniIconsCyan = { fg = c.cyan },
            MiniIconsAzure = { fg = c.cyan },
            MiniIconsBlue = { fg = c.purple },
            MiniIconsPurple = { fg = c.purple },
            MiniIconsYellow = { fg = c.yellow },
            MiniIconsOrange = { fg = c.red },
            MiniIconsRed = { fg = c.error },
            DiagnosticWarn = { fg = c.warn },
            DiagnosticOk = { fg = c.purple },
            DiagnosticError = { fg = c.error },
            ColorColumn = { bg = c.cursorline },
            StatusLine = { fg = c.fg, bg = "NONE" },
            StatusLineNC = { fg = c.comment, bg = "NONE" },
            WinBar = { bg = "NONE" },
            WinBarNC = { bg = "NONE" },
            WinBar1 = { fg = c.cyan },
            WinBar3 = { fg = c.cursor, bold = true },
            TabLine = { fg = c.comment, bg = "NONE" },
            TabLineFill = { bg = "NONE" },
            TabLineSel = { fg = c.bg, bg = c.green, bold = true },
            BlinkCmpKindDict = { fg = c.selection },
            SnacksPickerGitStatusUntracked = { fg = c.comment },
            SnacksPickerGitStatusIgnored = { fg = c.comment },
            SnacksPickerPathIgnored = { fg = c.comment },
            SnacksPickerPathHidden = { fg = c.comment },
          }
          local picker_body = { fg = c.fg, bg = "NONE" }
          local picker_border = { fg = c.green, bg = "NONE" }
          local picker_line = { fg = c.fg, bg = c.cursorline }
          for _, name in ipairs({
            "SnacksPicker",
            "SnacksPickerList",
            "SnacksPickerInput",
            "SnacksPickerPreview",
            "SnacksPickerBox",
          }) do
            mapped[name] = picker_body
            mapped[name .. "Border"] = picker_border
            mapped[name .. "Title"] = name == "SnacksPickerPreview" and { fg = c.cyan, bg = "NONE" } or picker_border
            mapped[name .. "Footer"] = picker_border
            mapped[name .. "CursorLine"] = picker_line
          end
          local heading_accents = { c.purple, c.green, c.cyan, c.pink, c.yellow, c.red }
          for i, bg in ipairs({ c.h1, c.h2, c.h3, c.h4, c.h5, c.h6 }) do
            mapped["Headline" .. i .. "Bg"] = { fg = c.fg, bg = bg }
            mapped["Headline" .. i .. "Fg"] = { fg = heading_accents[i], bold = true }
            mapped["@markup.heading." .. i .. ".markdown"] = {
              fg = c.heading_fg,
              bg = heading_accents[i],
              bold = true,
            }
          end
          for group, props in pairs(mapped) do
            hl[group] = props
          end
        end,
      })
      vim.cmd.colorscheme("eldritch")
    end,
  },
}
