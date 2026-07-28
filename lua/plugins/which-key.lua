return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  init = function()
    vim.opt.timeout = true
    vim.opt.timeoutlen = 300 -- Popup appears after 300ms
  end,
  opts = {
    -- No colorscheme plugin, so keep the popup plain.
    preset = "classic",
    icons = { mappings = false },
    spec = {
      { "<leader>b", group = "buffer" },
      { "<leader>c", group = "code" },
      { "<leader>f", group = "find" },
      { "<leader>g", group = "git" },
      { "<leader>s", group = "session" },
      { "<leader>u", group = "toggle/ui" },
      { "<leader>x", group = "diagnostics" },
      { "[", group = "prev" },
      { "]", group = "next" },
      { "g", group = "goto" },
    },
  },
}
