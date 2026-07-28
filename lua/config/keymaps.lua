local keymap = vim.keymap


-- Set space as the leader key
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Fast saving and quitting
keymap.set("n", "<leader>w", ":w<CR>", { desc = "Save file" })
keymap.set("n", "<leader>q", ":q<CR>", { desc = "Quit" })

-- Clear search highlights
keymap.set("n", "<leader>nh", ":nohlsearch<CR>", { desc = "Clear highlights" })

-- Easy window navigation
keymap.set("n", "<C-h>", "<C-w>h")
keymap.set("n", "<C-j>", "<C-w>j")
keymap.set("n", "<C-k>", "<C-w>k")
keymap.set("n", "<C-l>", "<C-w>l")


-- Fuzzy find files in project
vim.keymap.set("n", "<leader>ff", function()
  require("telescope.builtin").find_files()
end, { desc = "Find files" })

-- Search for text inside project files
vim.keymap.set("n", "<leader>fg", function()
  require("telescope.builtin").live_grep()
end, { desc = "Find string (grep)" })

-- Browse open buffers
vim.keymap.set("n", "<leader>fb", function()
  require("telescope.builtin").buffers()
end, { desc = "Find buffers" })

