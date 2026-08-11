    return {
      {
        "stevearc/oil.nvim",
        lazy = false,
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = {
          win_options = { signcolumn = "auto:2" }, -- room for oil-git-status column
        },
        keys = {
          -- Now appears in your <leader> menu!
          { "<leader>-", "<cmd>Oil<CR>", desc = "Open parent directory (Oil)" },
          -- OR use 'o':
          -- { "<leader>o", "<cmd>Oil<CR>", desc = "Open parent directory (Oil)" },
        },
      },
      -- git status column (M/A/D/??) in oil buffers, so agent-modified files
      -- are visible without leaving the file browser.
      {
        "refractalize/oil-git-status.nvim",
        dependencies = { "stevearc/oil.nvim" },
        event = "VeryLazy",
        opts = {},
      },
    }
