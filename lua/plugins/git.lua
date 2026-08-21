return {
  -- Git hunk state. The sign column is off (options.lua), so hunks are shown
  -- by highlighting the line *number* instead of a gutter sign.
  --
  -- No blame here: mini.diff (unlike gitsigns) has no blame_line or
  -- current_line_blame -- <leader>gb/<leader>gB are just gone, not replaced.
  {
    "nvim-mini/mini.diff",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      view = { style = "number" },
    },
    config = function(_, opts)
      local diff = require("mini.diff")
      diff.setup(opts)

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("config_minidiff_keys", { clear = true }),
        callback = function(event)
          local buf = event.buf
          local function map(keys, fn, desc, mode)
            vim.keymap.set(mode or "n", keys, fn, { buffer = buf, desc = "Git: " .. desc })
          end
          local function hunk_at_cursor(mode)
            return function()
              local line = vim.fn.line(".")
              diff.do_hunks(buf, mode, { line_start = line, line_end = line })
            end
          end

          map("]h", function()
            if vim.wo.diff then
              vim.cmd.normal({ "]c", bang = true })
            else
              diff.goto_hunk("next")
            end
          end, "Next hunk")

          map("[h", function()
            if vim.wo.diff then
              vim.cmd.normal({ "[c", bang = true })
            else
              diff.goto_hunk("prev")
            end
          end, "Previous hunk")

          map("<leader>gp", diff.toggle_overlay, "Preview hunk")
          map("<leader>gs", hunk_at_cursor("apply"), "Stage hunk")
          map("<leader>gr", hunk_at_cursor("reset"), "Reset hunk")
          map("<leader>gS", function()
            diff.do_hunks(buf, "apply")
          end, "Stage buffer")
        end,
      })
    end,
  },

  -- Whole-tree and historical diffs -- the gap gitsigns leaves. gitsigns is
  -- per-hunk and per-buffer; diffview handles "what changed across this whole
  -- branch" and "how did this file get this way".
  {
    "sindrets/diffview.nvim",
    cmd = {
      "DiffviewOpen",
      "DiffviewClose",
      "DiffviewFileHistory",
      "DiffviewFocusFiles",
      "DiffviewToggleFiles",
      "DiffviewRefresh",
    },
    keys = {
      { "<leader>gv", "<cmd>DiffviewOpen<cr>", desc = "Diff working tree" },
      { "<leader>gV", "<cmd>DiffviewClose<cr>", desc = "Close diff view" },
      { "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", desc = "History of this file" },
      { "<leader>gH", "<cmd>DiffviewFileHistory<cr>", desc = "History of repo" },
      {
        "<leader>gh",
        "<Esc><cmd>'<,'>DiffviewFileHistory<cr>",
        mode = "v",
        desc = "History of selection",
      },
      {
        "<leader>gm",
        "<cmd>DiffviewOpen origin/HEAD...HEAD<cr>",
        desc = "Diff branch vs origin/HEAD",
      },
    },
    opts = {
      -- mini.icons' nvim-web-devicons mock (plugins/tree.lua) covers the
      -- file panel's filetype icons.
      use_icons = true,

      enhanced_diff_hl = true,

      view = {
        default = { layout = "diff2_horizontal", winbar_info = true },
        -- diff3 puts the merge base between the two sides, which is what makes
        -- a conflict readable. Diagnostics on a half-merged file are noise.
        merge_tool = {
          layout = "diff3_horizontal",
          disable_diagnostics = true,
          winbar_info = true,
        },
        file_history = { layout = "diff2_horizontal", winbar_info = true },
      },

      file_panel = {
        listing_style = "tree",
        win_config = { position = "left", width = 35 },
      },

      hooks = {
        diff_buf_read = function()
          -- relativenumber is on globally, but in a diff you read the two
          -- sides against each other by absolute line, not by jump distance.
          vim.opt_local.number = true
          vim.opt_local.relativenumber = false
          vim.opt_local.wrap = false
          vim.opt_local.list = false
        end,
      },

      keymaps = {
        view = {
          { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diff view" } },
          { "n", "<leader>gV", "<cmd>DiffviewClose<cr>", { desc = "Close diff view" } },
        },
        file_panel = {
          { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diff view" } },
        },
        file_history_panel = {
          { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close diff view" } },
        },
      },
    },
  },
}
