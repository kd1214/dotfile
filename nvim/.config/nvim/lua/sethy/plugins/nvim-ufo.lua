return {
  -- Setup Folding with nvim-ufo
  {
    "kevinhwang91/nvim-ufo",
    event = "BufReadPost",
    dependencies = {
      "kevinhwang91/promise-async",
    },
    config = function()
      require("ufo").setup({
        -- treesitter not required
        -- ufo uses the same query files for folding (queries/<lang>/folds.scm)
        -- performance and stability are better than `foldmethod=nvim_treesitter#foldexpr()`-
        provider_selector = function(_, _, _)
          return { "treesitter", "indent" }
        end,
        open_fold_hl_timeout = 0, -- Disable highlight timeout after opening
      })

      -- Fold options live in core/options.lua; za already toggles at cursor.
      vim.keymap.set("n", "zR", require("ufo").openAllFolds, { desc = "Open all folds" })
      vim.keymap.set("n", "zM", require("ufo").closeAllFolds, { desc = "Close all folds" })
    end,
  },
}
