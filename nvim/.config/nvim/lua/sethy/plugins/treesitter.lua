return {
  -- NOTE: treesitter CLI installation needed
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      local treesitter = require("nvim-treesitter")

      local ensure_installed = {
        "json",
        "javascript",
        "typescript",
        "tsx",
        "go",
        "yaml",
        "html",
        "css",
        "python",
        "http",
        "prisma",
        "svelte",
        "graphql",
        "bash",
        "lua",
        "markdown",
        "markdown_inline",
        "vim",
        "dockerfile",
        "gitignore",
        "query",
        "vimdoc",
        "c",
        "java",
        "rust",
        "toml",
        "diff",
        "ron",
        "regex",
      }

      local installed = treesitter.get_installed()
      local missing = vim.tbl_filter(function(lang)
        return not vim.tbl_contains(installed, lang)
      end, ensure_installed)
      if #missing > 0 then
        treesitter.install(missing)
      end

      -- Safe FileType autocmd for highlighting + indentation
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("SetyTreesitter", { clear = true }),
        pattern = "*",
        callback = function(args)
          local buf = args.buf
          local ft = vim.bo[buf].filetype

          local lang = vim.treesitter.language.get_lang(ft)
          if not lang then
            return
          end

          -- start treesitter safely
          local ok = pcall(vim.treesitter.start, buf, lang)

          -- enable indentation only when treesitter started (skip yaml/markdown)
          if ok and ft ~= "yaml" and ft ~= "markdown" then
            vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            vim.bo[buf].smartindent = false
            vim.bo[buf].cindent = false
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    event = "VeryLazy",
    opts = {
      move = { set_jumps = true },
    },
    keys = (function()
      local modes = { "n", "x", "o" }
      local specs = {
        { "]f", "goto_next_start", "@function.outer", "Next function start" },
        { "[f", "goto_previous_start", "@function.outer", "Prev function start" },
        { "]F", "goto_next_end", "@function.outer", "Next function end" },
        { "[F", "goto_previous_end", "@function.outer", "Prev function end" },
        { "]a", "goto_next_start", "@parameter.inner", "Next argument" },
        { "[a", "goto_previous_start", "@parameter.inner", "Prev argument" },
        { "]C", "goto_next_start", "@class.outer", "Next class" },
        { "[C", "goto_previous_start", "@class.outer", "Prev class" },
      }
      return vim.tbl_map(function(item)
        return {
          item[1],
          function()
            require("nvim-treesitter-textobjects.move")[item[2]](item[3], "textobjects")
          end,
          mode = modes,
          desc = item[4],
        }
      end, specs)
    end)(),
  },
  {
    "windwp/nvim-ts-autotag",
    ft = { "html", "xml", "javascript", "typescript", "javascriptreact", "typescriptreact", "svelte" },
    config = function()
      require("nvim-ts-autotag").setup({
        opts = {
          enable_close = true,
          enable_rename = true,
          enable_close_on_slash = false,
        },
      })
    end,
  },
}
