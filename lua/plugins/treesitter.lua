-- nvim-treesitter is on the `main` branch, which has no `configs` module and
-- no `highlight = { enable = true }` option: highlighting is turned on per
-- buffer with vim.treesitter.start(). Most snippets you'll find online target
-- the old `master` API and will error here.
--
-- The plugin does not support lazy-loading (see its README), hence lazy = false.

local parsers = {
  "bash",
  "c",
  "cpp",
  "css",
  "diff",
  "gitcommit",
  "go",
  "gomod",
  "html",
  "javascript",
  "json",
  "lua",
  "luadoc",
  "markdown",
  "markdown_inline",
  "python",
  "query",
  "regex",
  "rust",
  "toml",
  "tsx",
  "typescript",
  "vim",
  "vimdoc",
  "yaml",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup({})

    -- Install any missing parsers, but not on the startup path: checking and
    -- fetching 25 parsers is the single most expensive thing this config does.
    vim.api.nvim_create_autocmd("VimEnter", {
      once = true,
      callback = function()
        vim.schedule(function()
          local installed = {}
          for _, lang in ipairs(require("nvim-treesitter.config").get_installed("parsers")) do
            installed[lang] = true
          end
          local missing = vim.tbl_filter(function(lang)
            return not installed[lang]
          end, parsers)
          if #missing > 0 then
            require("nvim-treesitter").install(missing)
          end
        end)
      end,
    })

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("config_treesitter", { clear = true }),
      callback = function(event)
        local ft = vim.bo[event.buf].filetype
        local lang = vim.treesitter.language.get_lang(ft)
        if not lang or not pcall(vim.treesitter.language.add, lang) then
          return
        end

        -- Highlighting.
        pcall(vim.treesitter.start, event.buf, lang)

        -- Folds. Everything starts unfolded; see foldlevel in options.lua.
        local win = vim.fn.bufwinid(event.buf)
        if win ~= -1 then
          vim.wo[win][0].foldmethod = "expr"
          vim.wo[win][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
        end

        -- Treesitter indentation, where queries exist for it.
        vim.bo[event.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
      end,
    })
  end,
}
