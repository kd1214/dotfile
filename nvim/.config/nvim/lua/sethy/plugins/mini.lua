return {
  {
    "nvim-mini/mini.icons",
    lazy = true,
    opts = {},
    init = function()
      package.preload["nvim-web-devicons"] = function()
        require("mini.icons").mock_nvim_web_devicons()
        return package.loaded["nvim-web-devicons"]
      end
    end,
  },
  {
    "nvim-mini/mini.ai",
    event = "VeryLazy",
    opts = function()
      local ai = require("mini.ai")
      return {
        n_lines = 500,
        custom_textobjects = {
          o = ai.gen_spec.treesitter({ -- code block
            a = { "@block.outer", "@conditional.outer", "@loop.outer" },
            i = { "@block.inner", "@conditional.inner", "@loop.inner" },
          }),
          f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }), -- function
          c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }), -- class
          t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" }, -- tags
          d = { "%f[%d]%d+" }, -- digits
          u = ai.gen_spec.function_call(), -- u for "Usage"
          U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }), -- without dot in function name
        },
      }
    end,
  },
  {
    "nvim-mini/mini.pairs",
    event = "InsertEnter",
    opts = {},
  },
  -- Surround
  {
    "nvim-mini/mini.surround",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      custom_surroundings = nil,
      -- gsa iw) surrounds a word. gsd removes. gsr replaces.
      mappings = {
        add = "gsa",
        delete = "gsd",
        find = "gsf",
        find_left = "gsF",
        highlight = "gsh",
        replace = "gsr",
        update_n_lines = "gsn",

        suffix_last = "l",
        suffix_next = "n",
      },
    },
  },
  -- Get rid of whitespace (highlight disabled via MiniTrailspace = {} in colorscheme.lua)
  {
    "nvim-mini/mini.trailspace",
    keys = {
      {
        "<leader>cw",
        function()
          require("mini.trailspace").trim()
        end,
        desc = "Erase Whitespace",
      },
    },
    opts = {
      only_in_normal_buffers = true,
    },
  },
  -- Split & join
  {
    "nvim-mini/mini.splitjoin",
    keys = {
      { "gS", desc = "Split/Join" },
    },
    opts = {
      mappings = { toggle = "gS" },
    },
  },
  -- Mini Notify
  {
    "nvim-mini/mini.notify",
    event = "VeryLazy",
    config = function()
      require("mini.notify").setup({
        content = {
          format = function(notif)
            return notif.msg
          end,
        },
        window = {
          winblend = 0,
          config = function()
            return {
              title = "",
              anchor = "NE",
              border = "rounded",
              row = 1,
              col = vim.o.columns - 1,
            }
          end,
        },
      })
      -- setup() alone is not enough: mini.notify only takes effect once it becomes vim.notify.
      -- Normalize string levels (e.g. snacks.nvim passes "error") to vim.log.levels numbers.
      local mini_notify = require("mini.notify").make_notify()
      vim.notify = function(msg, level, opts)
        if type(level) == "string" then
          level = vim.log.levels[level:upper()]
        end
        if level ~= nil and (type(level) ~= "number" or level < 0 or level > vim.log.levels.OFF) then
          level = nil
        end
        return mini_notify(msg, level, opts)
      end
    end,
  },
}
