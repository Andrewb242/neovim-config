local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
  "stevearc/conform.nvim",
  event = { "BufWritePre" },
  cmd = { "ConformInfo" },
  keys = {
    {
      "<leader>cf",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "v" },
      desc = "Format buffer/selection",
    },
    -- Old binding, kept for muscle memory. <leader>f is the find group.
    {
      "<leader>fm",
      function()
        require("conform").format({ async = true, lsp_format = "fallback" })
      end,
      mode = { "n", "v" },
      desc = "Format buffer/selection",
    },
  },
  opts = {
    -- Assign formatters to filetypes
    formatters_by_ft = {
      lua = { "stylua" },
      python = { "ruff_format", "ruff_organize_imports" },
      rust = { "rustfmt" },
      go = { "goimports", "gofmt" },
      c = { "clang-format" },
      cpp = { "clang-format" },
      sh = { "shfmt" },
      bash = { "shfmt" },
      toml = { "taplo" },

      javascript = prettier,
      typescript = prettier,
      javascriptreact = prettier,
      typescriptreact = prettier,
      css = prettier,
      html = prettier,
      json = prettier,
      jsonc = prettier,
      yaml = prettier,
      markdown = prettier,
      graphql = prettier,

      -- Anything with no formatter of its own still gets trailing
      -- whitespace stripped.
      ["_"] = { "trim_whitespace" },
    },

    -- stylua defaults to 4-space indent; the rest of this config is 2.
    -- (shfmt is not listed here: conform already derives its -i flag from the
    -- buffer's shiftwidth, which config/autocmds.lua sets per filetype.)
    formatters = {
      stylua = { prepend_args = { "--indent-type", "Spaces", "--indent-width", "2" } },
    },

    -- Format automatically on save.
    --
    -- This is a function rather than a table so it can be turned off at
    -- runtime (:FormatToggle) and skipped on very large files. Returning
    -- nil disables formatting for that write.
    format_on_save = function(bufnr)
      if vim.g.disable_autoformat or vim.b[bufnr].disable_autoformat then
        return nil
      end

      -- Bail on huge buffers; a slow formatter here just blocks the write.
      local max_filesize = 512 * 1024
      local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(bufnr))
      if ok and stats and stats.size > max_filesize then
        return nil
      end

      -- 500ms is not enough for a cold-start `prettier` (node), which fails
      -- silently on timeout and looks like "formatting randomly doesn't work".
      return { timeout_ms = 2000, lsp_format = "fallback" }
    end,
  },
  init = function()
    -- Let conform handle gq as well.
    vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"
  end,
  config = function(_, opts)
    require("conform").setup(opts)

    vim.api.nvim_create_user_command("FormatDisable", function(args)
      if args.bang then
        vim.b.disable_autoformat = true
      else
        vim.g.disable_autoformat = true
      end
    end, {
      desc = "Disable format-on-save (! for current buffer only)",
      bang = true,
    })

    vim.api.nvim_create_user_command("FormatEnable", function()
      vim.b.disable_autoformat = false
      vim.g.disable_autoformat = false
    end, { desc = "Re-enable format-on-save" })

    vim.api.nvim_create_user_command("FormatToggle", function()
      vim.g.disable_autoformat = not vim.g.disable_autoformat
      vim.notify("Format on save " .. (vim.g.disable_autoformat and "disabled" or "enabled"))
    end, { desc = "Toggle format-on-save" })
  end,
}
