return {
  {
    "ellisonleao/gruvbox.nvim",
    priority = 1000,
    config = function()
      require("gruvbox").setup({
        transparent_mode = true,
        contrast = "hard",
      })
    end,
  },

  { "RRethy/base16-nvim", priority = 950 },

  { "nvim-mini/mini.nvim", version = "*" },

  {
    "nvim-mini/mini.base16",
    lazy = false,
    priority = 900, -- Runs right after Gruvbox setup finishes
    config = function()
      local status, palette = pcall(require, "matugen_base16")

      if status then
        -- Matugen file found: load mini.base16
        require("mini.base16").setup({
          palette = palette,
          use_cterm = true,
        })
        vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
        vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
        vim.g.colors_name = "matugen"
      else
        -- Matugen file NOT found: fall back to Gruvbox
        vim.cmd.colorscheme("gruvbox")
      end
    end,
  },
}
