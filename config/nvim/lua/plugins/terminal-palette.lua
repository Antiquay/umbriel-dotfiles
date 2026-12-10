return {
  { "LazyVim/LazyVim", opts = { colorscheme = "terminal-palette" } },
  {
    "nvim-lualine/lualine.nvim",
    opts = function(_, opts)
      local mode = { fg = 15, bg = 25, gui = "bold" }
      local body = { fg = 15, bg = 234 }
      opts.options.theme = {
        normal = { a = mode, b = body, c = body },
        insert = { a = { fg = 15, bg = 22, gui = "bold" } },
        visual = { a = { fg = 15, bg = 53, gui = "bold" } },
        replace = { a = { fg = 15, bg = 52, gui = "bold" } },
        command = { a = { fg = 15, bg = 58, gui = "bold" } },
      }
    end,
  },
}
