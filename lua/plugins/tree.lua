    return {
      -- Provides file icons for oil.nvim and telescope. Loaded eagerly
      -- (oil.nvim is lazy = false too) with an nvim-web-devicons compat
      -- shim, since oil-git-status and some telescope pickers still call
      -- require("nvim-web-devicons") directly.
      {
        "nvim-mini/mini.icons",
        lazy = false,
        config = function()
          require("mini.icons").setup()
          require("mini.icons").mock_nvim_web_devicons()
        end,
      },
      {
        "stevearc/oil.nvim",
        lazy = false,
        opts = {
          win_options = { signcolumn = "auto:2" }, -- room for oil-git-status column
          view_options = { show_hidden = true },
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
