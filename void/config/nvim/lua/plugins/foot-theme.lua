-- Palette from ~/.config/foot/foot.ini.
local ansi = {
  "#0b0e14", "#ea6c73", "#7fd962", "#f9af4f",
  "#4d75d4", "#cda1fa", "#90e1c6", "#c7c7c7",
  "#686868", "#f07178", "#aad94c", "#ffb454",
  "#82a5ff", "#d2a6ff", "#95e6cb", "#ffffff",
}
local foreground = "#bfbdb6"
local cursor = "#6b91ed"
local selection = "#213d76"

return {
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight" } },
  {
    "folke/tokyonight.nvim",
    opts = {
      style = "night",
      on_colors = function(colors)
        colors.bg = ansi[1]
        colors.bg_dark = ansi[1]
        colors.bg_float = ansi[1]
        colors.bg_sidebar = ansi[1]
        colors.bg_statusline = ansi[1]
        colors.bg_visual = selection
        colors.fg = foreground
        colors.fg_sidebar = foreground
        colors.fg_float = foreground
        colors.comment = ansi[9]
        colors.red, colors.red1 = ansi[2], ansi[10]
        colors.green, colors.green1, colors.green2 = ansi[3], ansi[11], ansi[11]
        colors.yellow, colors.orange = ansi[12], ansi[4]
        colors.blue, colors.blue0, colors.blue1 = ansi[13], ansi[5], cursor
        colors.blue2, colors.blue5, colors.blue6, colors.blue7 = ansi[13], cursor, ansi[15], selection
        colors.magenta, colors.magenta2, colors.purple = ansi[6], ansi[14], ansi[14]
        colors.cyan, colors.teal = ansi[7], ansi[15]
        for index = 0, 15 do
          vim.g["terminal_color_" .. index] = ansi[index + 1]
        end
      end,
      on_highlights = function(highlights)
        highlights.Normal = { fg = foreground, bg = ansi[1] }
        highlights.Cursor = { fg = ansi[1], bg = cursor }
        highlights.Visual = { fg = "#e4ebff", bg = selection }
      end,
      terminal_colors = false,
    },
  },
}
