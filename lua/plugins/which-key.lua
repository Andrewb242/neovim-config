return {
  "folke/which-key.nvim",
  event = "VeryLazy",
  init = function()
    vim.opt.timeout = true
    vim.opt.timeoutlen = 300 -- Popup appears after 300ms
  end,
  opts = {
    -- Configuration options go here if needed (defaults work great!)
  },
}
