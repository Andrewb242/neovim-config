-- Some Mason packages need a toolchain this machine may not have; asking
-- Mason to install them anyway just produces a failed install on every start.
--
--   go       -> gopls, goimports        (`sudo apt install golang-go`)
--   pip/venv -> ruff, basedpyright,     (`sudo apt install python3-venv`)
--               clang-format
local function has_go()
  return vim.fn.executable("go") == 1
end

-- Mason installs pypi packages into a venv, which needs ensurepip. Debian
-- splits that out into python3-venv and it is frequently missing.
local has_pip = (function()
  local cached
  return function()
    if cached == nil then
      cached = vim.fn.executable("python3") == 1
        and vim.system({ "python3", "-c", "import ensurepip" }):wait().code == 0
    end
    return cached
  end
end)()

local function optional_servers()
  local servers = {}
  if has_go() then
    table.insert(servers, "gopls")
  end
  if has_pip() then
    vim.list_extend(servers, { "basedpyright", "ruff" })
  end
  return servers
end

local function optional_tools()
  local tools = {}
  if has_go() then
    table.insert(tools, "goimports")
  end
  if has_pip() then
    table.insert(tools, "clang-format")
  end
  return tools
end

return {
  {
    "mason-org/mason.nvim",
    version = "^2.0.0",
    -- Loaded eagerly and early: its job is to put ~/.local/share/nvim/mason/bin
    -- on PATH, which nvim-treesitter (tree-sitter CLI) and conform (stylua,
    -- prettierd, ...) both depend on at startup.
    lazy = false,
    priority = 200,
    build = ":MasonUpdate",
    opts = {
      ui = { border = "rounded" },
    },
  },

  -- Non-LSP binaries: formatters and anything else conform/lint needs.
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    dependencies = { "mason-org/mason.nvim" },
    event = "VeryLazy",
    -- A function, not a table: optional_tools() shells out to python3, and
    -- evaluating that while lazy.nvim parses the spec would put a synchronous
    -- subprocess spawn (~150ms) on the startup path.
    opts = function()
      return {
        ensure_installed = vim.list_extend({
          "stylua",
          "prettierd",
          "shfmt",
          "taplo",
          -- Required by nvim-treesitter's `main` branch to compile parsers.
          "tree-sitter-cli",
        }, optional_tools()),
        run_on_start = true,
        start_delay = 2000,
      }
    end,
  },

  {
    "neovim/nvim-lspconfig",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      "mason-org/mason.nvim",
      { "mason-org/mason-lspconfig.nvim", version = "^2.0.0" },
    },
    config = function()
      -- Applied to every server on top of nvim-lspconfig's defaults and any
      -- per-server file in ~/.config/nvim/lsp/.
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local ok, blink = pcall(require, "blink.cmp")
      if ok then
        capabilities = blink.get_lsp_capabilities(capabilities)
      end
      vim.lsp.config("*", { capabilities = capabilities })

      require("mason-lspconfig").setup({
        ensure_installed = vim.list_extend({
          "lua_ls",
          "vtsls",
          "html",
          "cssls",
          "jsonls",
          "yamlls",
          "clangd",
          -- rust_analyzer is deliberately absent: rustaceanvim owns it.
          -- Enabling it here too would attach two clients to every .rs buffer.
        }, optional_servers()),
        -- Calls vim.lsp.enable() for each installed server.
        automatic_enable = {
          exclude = {
            -- rustaceanvim owns this one.
            "rust_analyzer",
            -- nvim-lspconfig ships an `lsp/stylua.lua` (`stylua --lsp`), so
            -- installing the stylua *formatter* via Mason is otherwise enough
            -- to get it auto-enabled as a language server too. conform already
            -- runs stylua; a second copy as an LSP formatting provider just
            -- competes with it.
            "stylua",
            "stylua3p_ls",
          },
        },
      })
    end,
  },

  -- Makes lua_ls aware of the Neovim runtime and installed plugins while
  -- editing this config, without hardcoding a workspace.library list.
  {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = {
      library = {
        { path = "${3rd}/luv/library", words = { "vim%.uv" } },
      },
    },
  },

  -- Rust gets its own plugin rather than a plain rust_analyzer setup: it
  -- handles the rust-analyzer handshake, :RustLsp code actions and cargo
  -- integration properly.
  {
    "mrcjkb/rustaceanvim",
    version = "^6",
    lazy = false, -- it registers its own rust filetype hooks; don't add `ft`
  },
}
