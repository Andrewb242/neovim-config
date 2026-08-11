return {
  "ellisonleao/gruvbox.nvim",
  priority = 1000, -- load before other UI plugins that reference highlight groups
  config = function()
    require("gruvbox").setup({
      transparent_mode = true, -- keep the terminal's own background
      contrast = "hard",
    })
    vim.cmd.colorscheme("gruvbox")
  end,
}
