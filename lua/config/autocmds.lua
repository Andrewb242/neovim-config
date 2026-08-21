local augroup = function(name)
  return vim.api.nvim_create_augroup("config_" .. name, { clear = true })
end

-- ---------------------------------------------------------------------------
-- Diagnostics
--
-- The sign column is disabled in options.lua, so diagnostics have to show up
-- somewhere else: inline virtual text plus an underline on the offending text.
-- ---------------------------------------------------------------------------
vim.diagnostic.config({
  signs = false,
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  float = {
    border = "rounded",
    source = true,
    header = "",
    prefix = "",
    wrap = true,
    max_width = 80,
  },
  virtual_text = {
    spacing = 2,
    prefix = "»",
    source = "if_many",
  },
})

-- Virtual text truncates long messages; toggle the full multi-line form.
vim.keymap.set("n", "<leader>ud", function()
  local enabled = vim.diagnostic.config().virtual_lines
  vim.diagnostic.config({
    virtual_lines = not enabled and { current_line = true } or false,
    virtual_text = enabled and { spacing = 2, prefix = "»", source = "if_many" } or false,
  })
end, { desc = "Toggle inline diagnostic detail" })

-- ---------------------------------------------------------------------------
-- LSP
-- ---------------------------------------------------------------------------
vim.api.nvim_create_autocmd("LspAttach", {
  group = augroup("lsp_attach"),
  callback = function(event)
    local buf = event.buf
    local function map(keys, fn, desc, mode)
      vim.keymap.set(mode or "n", keys, fn, { buffer = buf, desc = "LSP: " .. desc })
    end

    map("gd", vim.lsp.buf.definition, "Goto definition")
    map("gD", vim.lsp.buf.declaration, "Goto declaration")
    map("gr", vim.lsp.buf.references, "References")
    map("gI", vim.lsp.buf.implementation, "Goto implementation")
    map("gy", vim.lsp.buf.type_definition, "Goto type definition")
    map("K", function()
      vim.lsp.buf.hover({ border = "rounded" })
    end, "Hover docs")
    -- Insert-mode signature help is handled by blink.cmp (<C-k>).

    map("<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action", { "n", "v" })
    map("<leader>cd", vim.diagnostic.open_float, "Line diagnostics")

    local client = vim.lsp.get_client_by_id(event.data.client_id)
    if client and client:supports_method("textDocument/inlayHint") then
      map("<leader>uh", function()
        vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = buf }), { bufnr = buf })
      end, "Toggle inlay hints")
    end
  end,
})

-- ---------------------------------------------------------------------------
-- Quality of life
-- ---------------------------------------------------------------------------

-- Per-filetype indent width, matched to what each formatter emits so that
-- manual editing and format-on-save don't disagree. Everything else keeps the
-- 4-space default from options.lua.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("indent_width"),
  pattern = {
    "lua",
    "javascript",
    "typescript",
    "javascriptreact",
    "typescriptreact",
    "json",
    "jsonc",
    "yaml",
    "html",
    "css",
    "markdown",
    "sh",
    "bash",
    "toml",
  },
  callback = function(event)
    vim.bo[event.buf].shiftwidth = 2
    vim.bo[event.buf].tabstop = 2
    vim.bo[event.buf].softtabstop = 2
  end,
})

-- Briefly highlight yanked text.
vim.api.nvim_create_autocmd("TextYankPost", {
  group = augroup("highlight_yank"),
  callback = function()
    vim.hl.on_yank({ timeout = 150 })
  end,
})

-- Reopen a file where you left it.
vim.api.nvim_create_autocmd("BufReadPost", {
  group = augroup("last_location"),
  callback = function(event)
    local exclude = { "gitcommit", "gitrebase" }
    if vim.tbl_contains(exclude, vim.bo[event.buf].filetype) then
      return
    end
    local mark = vim.api.nvim_buf_get_mark(event.buf, '"')
    local line_count = vim.api.nvim_buf_line_count(event.buf)
    if mark[1] > 0 and mark[1] <= line_count then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- q closes throwaway windows.
vim.api.nvim_create_autocmd("FileType", {
  group = augroup("close_with_q"),
  pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "startuptime" },
  callback = function(event)
    vim.bo[event.buf].buflisted = false
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = event.buf, silent = true })
  end,
})

-- Create missing parent directories on save.
vim.api.nvim_create_autocmd("BufWritePre", {
  group = augroup("auto_create_dir"),
  callback = function(event)
    if event.match:match("^%w%w+://") then
      return
    end
    local file = vim.uv.fs_realpath(event.match) or event.match
    vim.fn.mkdir(vim.fn.fnamemodify(file, ":p:h"), "p")
  end,
})
