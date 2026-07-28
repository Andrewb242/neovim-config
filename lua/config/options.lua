local opt = vim.opt

-- Line Numbers
opt.number = true
opt.relativenumber = true

-- Tabs & Indentation
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

-- Search Behavior
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "split" -- live preview of :s

-- UI Appearance
-- Deliberately monochrome: no truecolor, no cursorline, no sign column.
-- Diagnostics and git hunks are surfaced via virtual text and line-number
-- highlights instead (see config/autocmds.lua and plugins/editor.lua).
opt.termguicolors = false
opt.cursorline = false
opt.signcolumn = "no"
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.winborder = "rounded"
opt.laststatus = 3 -- one statusline for all windows

-- Splits
opt.splitright = true
opt.splitbelow = true

-- Folding (treesitter provides foldexpr; start with everything open)
opt.foldlevel = 99
opt.foldlevelstart = 99
opt.foldenable = true

-- Editing
opt.confirm = true    -- prompt instead of failing on unsaved changes
opt.updatetime = 250  -- faster CursorHold, drives LSP highlights
opt.completeopt = "menu,menuone,noselect"

-- System Integration
opt.clipboard = "unnamedplus" -- Sync with system clipboard
opt.undofile = true           -- Save undo history to file

-- ---------------------------------------------------------------------------
-- Statusline
--
-- Hand-written rather than lualine: plain text only, so it needs no colour
-- scheme to be readable.
-- ---------------------------------------------------------------------------
local modes = {
  n = "NORMAL",
  i = "INSERT",
  v = "VISUAL",
  V = "V-LINE",
  ["\22"] = "V-BLOCK",
  c = "COMMAND",
  R = "REPLACE",
  s = "SELECT",
  t = "TERMINAL",
}

function _G.__statusline_diagnostics()
  local counts = vim.diagnostic.count(0)
  local parts = {}
  local labels = { [vim.diagnostic.severity.ERROR] = "E", [vim.diagnostic.severity.WARN] = "W" }
  for severity, label in pairs(labels) do
    if (counts[severity] or 0) > 0 then
      table.insert(parts, label .. counts[severity])
    end
  end
  return #parts > 0 and (" " .. table.concat(parts, " ") .. " │") or ""
end

function _G.__statusline_git()
  local head = vim.b.gitsigns_head
  return head and (" " .. head .. " │") or ""
end

function _G.__statusline_mode()
  return modes[vim.api.nvim_get_mode().mode] or vim.api.nvim_get_mode().mode
end

opt.statusline = table.concat({
  " %{v:lua.__statusline_mode()} │",
  " %f%m%r%h%w",
  "%=",
  "%{v:lua.__statusline_git()}",
  "%{v:lua.__statusline_diagnostics()}",
  " %{&filetype == '' ? 'none' : &filetype} │",
  " %l:%c │ %P ",
})
