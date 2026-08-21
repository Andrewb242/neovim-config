-- GitHub Copilot as inline ghost text.
--
-- Deliberately *not* wired into blink.cmp as a completion source: Copilot's
-- value is multi-line suggestions, and a completion menu row can only show the
-- first line of one. blink's own ghost_text is off (plugins/completion.lua), so
-- the two never draw in the same place.
--
-- Requires a one-time `:Copilot auth` and an active Copilot subscription.
return {
  "zbirenbaum/copilot.lua",
  cmd = "Copilot",
  event = "InsertEnter",
  keys = {
    {
      "<leader>ua",
      function()
        require("copilot.suggestion").toggle_auto_trigger()
        -- toggle_auto_trigger is buffer-local, so report which buffer it hit.
        vim.notify(
          "Copilot auto-trigger " .. (vim.b.copilot_suggestion_auto_trigger and "on" or "off") .. " (this buffer)",
          vim.log.levels.INFO
        )
      end,
      desc = "Toggle Copilot auto-trigger",
    },
    {
      "<leader>uC",
      function()
        require("copilot.command").toggle()
      end,
      desc = "Toggle Copilot",
    },
  },
  opts = {
    -- The panel is a separate split of 10 alternative completions. The inline
    -- suggestion plus <M-]>/<M-[> cycling covers the same ground without it.
    panel = { enabled = false },

    suggestion = {
      enabled = true,
      auto_trigger = true,
      -- Suppress ghost text while the blink.cmp menu is open, so accepting a
      -- normal completion never races a Copilot suggestion.
      hide_during_completion = true,
      debounce = 75,
      keymap = {
        -- Alt-based, to stay clear of blink's <C-y>/<C-n>/<C-p>/<C-e> and of
        -- <Tab>, which completion.lua deliberately leaves for snippet jumps
        -- and indentation.
        accept = "<M-l>",
        accept_word = "<M-w>",
        accept_line = "<M-L>",
        next = "<M-]>",
        prev = "<M-[>",
        dismiss = "<C-]>",
      },
    },

    -- NB: a "*" entry is consulted *before* the plugin's own internal_filetypes
    -- table, so it re-enables everything that ships disabled by default. Any
    -- filetype that should stay off has to be listed here explicitly.
    filetypes = {
      -- Off by default upstream, but worth suggesting into.
      markdown = true,
      gitcommit = true,
      gitrebase = true,
      yaml = true,
      -- Read-only buffers: nothing to complete.
      help = false,
      -- Never send these to a remote model.
      dotenv = false,
      -- Filetype-less buffers are usually scratch, pagers or credential files.
      [""] = false,
      ["*"] = true,
    },

    should_attach = function(_, bufname)
      -- Belt and braces alongside the filetypes table above: .env* and private
      -- keys frequently load with no filetype at all, or as `sh`.
      if bufname:match("%.env") or bufname:match("%.pem$") or bufname:match("id_[rd]sa") then
        return false
      end
      return true
    end,
  },
}
