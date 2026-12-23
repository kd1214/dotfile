return {
  {
    "saghen/blink.cmp",
    version = "v1.*",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      "L3MON4D3/LuaSnip",
      "rafamadriz/friendly-snippets",
    },
    config = function()
      require("blink.cmp").setup({
        fuzzy = {
          implementation = "prefer_rust",
        },
        keymap = {
          preset = "super-tab",
          ["<CR>"] = { "accept", "fallback" },
        },
        completion = {
          menu = {
            auto_show = true,
          },
          documentation = {
            auto_show = true,
          },
          ghost_text = {
            enabled = false,
            show_with_menu = false,
          },
          accept = {
            auto_brackets = {
              enabled = true,
            },
          },
        },
        cmdline = {
          enabled = true,
          keymap = { preset = "cmdline" },
          completion = {
            menu = { auto_show = true },
          },
        },
        sources = {
          default = { "lazydev", "lsp", "path", "buffer", "snippets" },
          providers = {
            lazydev = {
              name = "LazyDev",
              module = "lazydev.integrations.blink",
              score_offset = 100,
            },
            lsp = {
              opts = {
                tailwind_color_icon = "󱓻",
              },
            },
          },
        },
        appearance = {
          use_nvim_cmp_as_default = false,
          nerd_font_variant = "mono",
        },
        snippets = {
          preset = "luasnip",
        },
      })
      require("luasnip.loaders.from_vscode").lazy_load()
    end,
  },
}
