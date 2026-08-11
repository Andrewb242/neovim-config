return {
  -- Git hunk state. The sign column is off (options.lua), so hunks are shown
  -- by highlighting the line *number* instead of a gutter sign.
  {
    "lewis6991/gitsigns.nvim",
    event = { "BufReadPre", "BufNewFile" },
    opts = {
      signcolumn = false,
      numhl = true,
      current_line_blame = false,
      current_line_blame_opts = { delay = 300, virt_text_pos = "eol" },
      on_attach = function(buf)
        local gs = require("gitsigns")
        local function map(keys, fn, desc, mode)
          vim.keymap.set(mode or "n", keys, fn, { buffer = buf, desc = "Git: " .. desc })
        end

        map("]h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "]c", bang = true })
          else
            gs.nav_hunk("next")
          end
        end, "Next hunk")

        map("[h", function()
          if vim.wo.diff then
            vim.cmd.normal({ "[c", bang = true })
          else
            gs.nav_hunk("prev")
          end
        end, "Previous hunk")

        map("<leader>gp", gs.preview_hunk, "Preview hunk")
        map("<leader>gs", gs.stage_hunk, "Stage hunk")
        map("<leader>gr", gs.reset_hunk, "Reset hunk")
        map("<leader>gS", gs.stage_buffer, "Stage buffer")
        map("<leader>gd", gs.diffthis, "Diff this")
        map("<leader>gb", function()
          gs.blame_line({ full = true })
        end, "Blame line")
        map("<leader>gB", gs.toggle_current_line_blame, "Toggle line blame")
      end,
    },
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
      -- oil.nvim already pulls in nvim-web-devicons, so the file panel's
      -- filetype icons resolve.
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
