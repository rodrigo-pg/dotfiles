local gold = "#EBC06D" -- Melange's bright yellow

return {
  "sphamba/smear-cursor.nvim",
  event = "VeryLazy",
  opts = {
    cursor_color = gold,
    cursor_color_insert_mode = gold,
    vertical_bar_cursor = false,
    smear_insert_mode = false,
    smear_to_cmd = false,
    min_horizontal_distance_smear = 3,
    min_vertical_distance_smear = 2,
    max_length = 6,
    never_draw_over_target = true,
    particles_enabled = true,
    particle_max_num = 12,
    particles_per_second = 40,
    particles_per_length = 0.6,
    particle_max_lifetime = 110,
    particle_gravity = 0,
  },
  config = function(_, opts)
    local function highlight_cursor()
      vim.api.nvim_set_hl(0, "MelangeCaret", { fg = "#292522", bg = gold })
    end

    highlight_cursor()
    vim.api.nvim_create_autocmd("ColorScheme", {
      group = vim.api.nvim_create_augroup("DotfilesCaret", { clear = true }),
      callback = highlight_cursor,
    })
    -- The block marks the current character; the bar marks the insertion point.
    vim.opt.guicursor:append({ "n:block-MelangeCaret", "i-ci:ver25-MelangeCaret" })
    require("smear_cursor").setup(opts)
  end,
}
