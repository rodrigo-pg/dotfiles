return {
  "gen740/SmoothCursor.nvim",
  event = "VeryLazy",
  main = "smoothcursor",
  opts = {
    cursor = "●",
    texthl = "CursorLineNr", -- Match Melange's amber line number.
    threshold = 5,
    speed = 45,
    priority = 5, -- Keep diagnostic and Git signs ahead of the dot.
    disable_float_win = true,
    disabled_filetypes = { "lazy", "mason", "snacks_dashboard", "snacks_picker_list", "snacks_terminal" },
  },
}
