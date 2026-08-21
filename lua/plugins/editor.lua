return {
  -- mini.diff and diffview live in plugins/git.lua.

  -- A real diagnostics list matters more than usual without a sign column.
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = { focus = true },
    keys = {
      { "<leader>xx", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Buffer diagnostics" },
      { "<leader>xX", "<cmd>Trouble diagnostics toggle<cr>", desc = "Workspace diagnostics" },
      { "<leader>xs", "<cmd>Trouble symbols toggle<cr>", desc = "Symbols" },
      { "<leader>xl", "<cmd>Trouble lsp toggle<cr>", desc = "LSP references/definitions" },
      { "<leader>xq", "<cmd>Trouble qflist toggle<cr>", desc = "Quickfix list" },
    },
  },

  {
    "nvim-mini/mini.pairs",
    event = "InsertEnter",
    config = function()
      require("mini.pairs").setup()
    end,
  },

  -- Pairs with undofile = true in options.lua.
  {
    "mbbill/undotree",
    cmd = { "UndotreeToggle", "UndotreeShow" },
    keys = {
      { "<leader>uu", "<cmd>UndotreeToggle<cr>", desc = "Toggle undo tree" },
    },
    init = function()
      vim.g.undotree_WindowLayout = 2
      vim.g.undotree_SetFocusWhenToggle = 1
    end,
  },

  -- Session per cwd, like persistence.nvim: autoread picks up ./Session.vim
  -- on start, autowrite saves it back on exit. <leader>sl (restore last) and
  -- <leader>sd (don't save) dropped -- no mini.sessions equivalent; use
  -- <leader>ss to pick any saved session instead.
  {
    "nvim-mini/mini.sessions",
    event = "BufReadPre",
    opts = { autoread = true, autowrite = true },
    keys = {
      {
        "<leader>ss",
        function()
          require("mini.sessions").select()
        end,
        desc = "Select session",
      },
    },
  },
}
