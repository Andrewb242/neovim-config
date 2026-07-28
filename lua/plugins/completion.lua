return {
  "saghen/blink.cmp",
  event = { "InsertEnter", "CmdlineEnter" },
  version = "*", -- release tag: downloads a prebuilt binary instead of building
  dependencies = { "rafamadriz/friendly-snippets" },
  opts = {
    -- <C-y> accept, <C-n>/<C-p> cycle, <C-e> dismiss.
    -- Leaves <Tab> alone for snippet jumping and indentation.
    keymap = { preset = "default" },

    appearance = {
      -- No colorscheme plugin here, so lean on the terminal's own colours.
      nerd_font_variant = "mono",
    },

    completion = {
      documentation = {
        auto_show = true,
        auto_show_delay_ms = 200,
        window = { border = "rounded" },
      },
      menu = { border = "rounded" },
      ghost_text = { enabled = false },
    },

    signature = {
      enabled = true,
      window = { border = "rounded" },
    },

    sources = {
      default = { "lazydev", "lsp", "path", "snippets", "buffer" },
      providers = {
        lazydev = {
          name = "LazyDev",
          module = "lazydev.integrations.blink",
          score_offset = 100,
        },
      },
    },

    cmdline = {
      keymap = { preset = "cmdline" },
      completion = { menu = { auto_show = true } },
    },

    fuzzy = { implementation = "prefer_rust_with_warning" },
  },
  opts_extend = { "sources.default" },
}
