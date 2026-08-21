return {
  "nvim-mini/mini.hipatterns",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local hipatterns = require("mini.hipatterns")
    hipatterns.setup({
      highlighters = {
        -- Tailwind class names (bg-red-500 etc.) had a dedicated toggle in
        -- nvim-highlight-colors; mini.hipatterns has no built-in equivalent.
        hex_color = hipatterns.gen_highlighter.hex_color(),
      },
    })
  end,
}
