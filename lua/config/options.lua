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

-- UI Appearance
opt.termguicolors = false
opt.cursorline = false
opt.signcolumn = "no"

-- System Integration
opt.clipboard = "unnamedplus" -- Sync with system clipboard
opt.undofile = true          -- Save undo history to file
