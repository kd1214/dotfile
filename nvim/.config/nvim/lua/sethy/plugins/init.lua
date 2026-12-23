return {
  { "nvim-lua/plenary.nvim", lazy = true }, -- multiple plugins need
  -- fixes undefined globals
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        {
          path = "${3rd}/plenary.nvim/lua",
          words = { "plenary" },
        },
      },
    },
  },
}
