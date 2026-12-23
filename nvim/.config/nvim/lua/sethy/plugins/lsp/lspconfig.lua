return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    "mason-org/mason.nvim",
    "saghen/blink.cmp",
    { "b0o/SchemaStore.nvim", lazy = true },
  },
  config = function()
    -- NOTE: LSP Custom Keybinds
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("UserLspConfig", { clear = true }),
      callback = function(ev)
        -- Buffer local mappings
        local opts = { buffer = ev.buf, silent = true }

        -- Keymaps
        opts.desc = "Show LSP references"
        vim.keymap.set("n", "grr", function()
          require("snacks").picker.lsp_references()
        end, opts)

        opts.desc = "Go to declaration"
        vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)

        opts.desc = "Show LSP definitions"
        vim.keymap.set("n", "gd", function()
          require("snacks").picker.lsp_definitions()
        end, opts)

        opts.desc = "Show LSP implementations"
        vim.keymap.set("n", "gri", function()
          require("snacks").picker.lsp_implementations()
        end, opts)

        opts.desc = "Show LSP type definitions"
        vim.keymap.set("n", "grt", function()
          require("snacks").picker.lsp_type_definitions()
        end, opts)

        opts.desc = "Code action"
        vim.keymap.set({ "n", "v" }, "gra", function()
          vim.lsp.buf.code_action()
        end, opts)
        vim.keymap.set({ "n", "v" }, "<leader>ca", function()
          vim.lsp.buf.code_action()
        end, opts)

        opts.desc = "Rename"
        vim.keymap.set("n", "grn", vim.lsp.buf.rename, opts)
        vim.keymap.set("n", "<leader>cr", vim.lsp.buf.rename, opts)

        opts.desc = "Line diagnostics"
        vim.keymap.set("n", "<leader>cd", function()
          vim.diagnostic.open_float()
        end, opts)

        opts.desc = "Hover"
        vim.keymap.set("n", "K", function()
          vim.lsp.buf.hover()
        end, opts)

        opts.desc = "Signature help"
        vim.keymap.set("i", "<C-s>", function()
          vim.lsp.buf.signature_help()
        end, opts)

        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method("textDocument/inlayHint") then
          vim.lsp.inlay_hint.enable(true, { bufnr = ev.buf })
        end
      end,
    })

    -- NOTE: Diagnostic Setup
    -- Define sign icons for each severity
    local signs = {
      [vim.diagnostic.severity.ERROR] = "󰅙 ",
      [vim.diagnostic.severity.WARN] = "󰀪 ",
      [vim.diagnostic.severity.HINT] = "󰠠 ",
      [vim.diagnostic.severity.INFO] = "󰈐 ",
    }
    local float_hl = {
      [vim.diagnostic.severity.ERROR] = "DiagnosticFloatingError",
      [vim.diagnostic.severity.WARN] = "DiagnosticFloatingWarn",
      [vim.diagnostic.severity.HINT] = "DiagnosticFloatingHint",
      [vim.diagnostic.severity.INFO] = "DiagnosticFloatingInfo",
    }
    -- update diagnostic config function
    vim.diagnostic.config({
      severity_sort = true,
      signs = {
        text = signs,
        severity = { min = vim.diagnostic.severity.INFO },
      },
      -- Keep code lines clean and unshifted; full diagnostics appear in a K-style float.
      virtual_text = false,
      virtual_lines = false,
      underline = {
        severity = { min = vim.diagnostic.severity.INFO },
      },
      update_in_insert = false,
      float = {
        focusable = true,
        style = "minimal",
        border = "rounded",
        source = true,
        header = "",
        max_width = 80,
        prefix = function(diag)
          return signs[diag.severity] or "", float_hl[diag.severity]
        end,
      },
    })

    -- Auto-open a K-style diagnostic float on CursorHold without shifting code lines.
    vim.api.nvim_create_autocmd("CursorHold", {
      group = vim.api.nvim_create_augroup("UserDiagnosticFloat", { clear = true }),
      callback = function()
        if not vim.diagnostic.is_enabled({ bufnr = 0 }) then
          return
        end
        -- Skip when inside a float or when an LSP preview float (e.g. K hover) is open.
        if vim.api.nvim_win_get_config(0).relative ~= "" then
          return
        end
        local existing_float = vim.b.lsp_floating_preview
        if existing_float and vim.api.nvim_win_is_valid(existing_float) then
          return
        end
        vim.diagnostic.open_float({
          scope = "line",
          severity = { min = vim.diagnostic.severity.INFO },
          focusable = false,
          focus_id = "diag_hover",
          close_events = { "BufLeave", "CursorMoved", "InsertEnter", "FocusLost" },
        })
      end,
    })

    -- Jump between ERROR diagnostics only (skipping warnings/info/hints).
    vim.keymap.set("n", "]e", function()
      vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR })
    end, { desc = "Next error" })
    vim.keymap.set("n", "[e", function()
      vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR })
    end, { desc = "Prev error" })

    -- NOTE: Setup servers
    local capabilities = vim.lsp.protocol.make_client_capabilities()
    -- blink cmp
    capabilities = require("blink.cmp").get_lsp_capabilities(capabilities)

    -- Global LSP settings (applied to all servers)
    vim.lsp.config("*", {
      capabilities = capabilities,
    })

    -- Configure and enable LSP servers
    -- lua_ls (workspace library & vim globals are managed by lazydev.nvim)
    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          completion = {
            callSnippet = "Replace",
          },
        },
      },
    })

    -- emmet_language_server
    vim.lsp.config("emmet_language_server", {
      filetypes = {
        "css",
        "html",
        "javascript",
        "javascriptreact",
        "less",
        "sass",
        "scss",
        "svelte",
        "typescriptreact",
      },
      init_options = {
        includeLanguages = {},
        excludeLanguages = {},
        extensionsPath = {},
        preferences = {},
        showAbbreviationSuggestions = true,
        showExpandedAbbreviation = "always",
        showSuggestionsAsSnippets = false,
        syntaxProfiles = {},
        variables = {},
      },
    })

    -- ts_ls (TypeScript/JavaScript)
    vim.lsp.config("ts_ls", {
      filetypes = {
        "javascript",
        "javascriptreact",
        "typescript",
        "typescriptreact",
      },
      single_file_support = true,
      init_options = {
        preferences = {
          includeCompletionsForModuleExports = true,
          includeCompletionsForImportStatements = true,
        },
      },
      settings = {
        typescript = {
          inlayHints = {
            includeInlayParameterNameHints = "all",
            includeInlayVariableTypeHints = true,
            includeInlayFunctionParameterTypeHints = true,
          },
        },
        javascript = {
          validate = {
            enable = true,
          },
          inlayHints = {
            includeInlayParameterNameHints = "all",
            includeInlayVariableTypeHints = true,
          },
        },
      },
    })

    -- Rust is started by rustaceanvim, with clippy. Inlay hints still turn on here.

    -- gopls
    vim.lsp.config("gopls", {
      settings = {
        gopls = {
          analyses = {
            unusedparams = true,
          },
          staticcheck = true,
          gofumpt = true,
        },
      },
    })

    -- css
    vim.lsp.config("cssls", {
      filetypes = { "css", "scss", "less" },
      init_options = { provideFormatter = true },
      single_file_support = true,
      settings = {
        css = {
          lint = {
            unknownAtRules = "ignore",
          },
          validate = true,
        },
        scss = {
          lint = {
            unknownAtRules = "ignore",
          },
          validate = true,
        },
        less = {
          lint = {
            unknownAtRules = "ignore",
          },
          validate = true,
        },
      },
    })

    -- tailwind
    vim.lsp.config("tailwindcss", {
      filetypes = {
        "html",
        "css",
        "javascript",
        "typescript",
        "javascriptreact",
        "typescriptreact",
        "svelte",
        "vue",
        "astro",
      },
      init_options = {
        userLanguages = {
          astro = "html",
        },
      },
    })

    -- astro
    vim.lsp.config("astro", {
      filetypes = { "astro" },

      init_options = {
        typescript = {
          tsdk = vim.fn.stdpath("data") .. "/mason/packages/typescript-language-server/node_modules/typescript/lib",
        },
      },
    })

    -- jsonls (with SchemaStore)
    vim.lsp.config("jsonls", {
      settings = {
        json = {
          schemas = require("schemastore").json.schemas(),
          validate = { enable = true },
        },
      },
    })

    -- yamlls (with SchemaStore)
    vim.lsp.config("yamlls", {
      settings = {
        yaml = {
          schemaStore = {
            enable = false,
            url = "",
          },
          schemas = require("schemastore").yaml.schemas(),
        },
      },
    })

    -- Instead of using mason enable all configured LSP via `automatic_enable=true`
    -- Prefer more control by enable manual server call below via vim.lsp.enable("")
    -- mason config: lua/sethy/plugins/lsp/mason.lua:22
    vim.lsp.enable({
      "lua_ls",
      "cssls",
      "emmet_language_server",
      "ts_ls",
      "gopls",
      "astro",
      "tailwindcss",
      "marksman",
      "jsonls",
      "yamlls",
    })
  end,
}
