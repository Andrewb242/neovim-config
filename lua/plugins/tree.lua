    return {
      "stevearc/oil.nvim",
      lazy = false,
      dependencies = { "nvim-tree/nvim-web-devicons" },
      opts = {},
      keys = {
        -- Now appears in your <leader> menu!
        { "<leader>-", "<cmd>Oil<CR>", desc = "Open parent directory (Oil)" },
        -- OR use 'o':
        -- { "<leader>o", "<cmd>Oil<CR>", desc = "Open parent directory (Oil)" },
      },
    }
