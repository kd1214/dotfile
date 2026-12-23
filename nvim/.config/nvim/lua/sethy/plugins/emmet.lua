return {
  "olrtg/nvim-emmet",
  keys = {
    {
      "<leader>ce",
      function()
        require("nvim-emmet").wrap_with_abbreviation()
      end,
      mode = { "n", "v" },
      ft = { "html", "css", "scss", "less", "javascriptreact", "typescriptreact", "vue", "svelte" },
      desc = "Emmet wrap",
    },
  },
}
