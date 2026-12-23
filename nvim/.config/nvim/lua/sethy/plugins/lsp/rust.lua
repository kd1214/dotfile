return {
  {
    "mrcjkb/rustaceanvim",
    version = "^9",
    lazy = false,
    init = function()
      vim.g.rustaceanvim = {
        server = {
          default_settings = {
            ["rust-analyzer"] = {
              check = {
                command = "clippy",
                -- Match Zed's rust-analyzer config to silence noisy dev-time lints.
                ignore = {
                  "unused_imports",
                  "unused_variables",
                  "unused_must_use",
                  "dead_code",
                },
              },
              diagnostics = {
                -- Let clippy handle style lints instead of duplicating them natively.
                styleLints = { enable = false },
              },
            },
          },
        },
      }
    end,
  },
  {
    "saecki/crates.nvim",
    event = { "BufRead Cargo.toml" },
    opts = {
      lsp = {
        enabled = true,
        actions = true,
        completion = true,
        hover = true,
      },
      completion = {
        crates = {
          enabled = true,
        },
      },
    },
  },
}
