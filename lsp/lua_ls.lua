-- Per-server overrides, merged on top of nvim-lspconfig's defaults.
-- Workspace libraries are handled dynamically by lazydev.nvim.
return {
  settings = {
    Lua = {
      runtime = { version = "LuaJIT" },
      diagnostics = {
        -- Neovim injects `vim` as a global.
        globals = { "vim" },
        disable = { "missing-fields" },
      },
      workspace = { checkThirdParty = false },
      hint = { enable = true },
      -- stylua owns formatting.
      format = { enable = false },
      telemetry = { enable = false },
    },
  },
}
