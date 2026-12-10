vim.cmd.colorscheme("vim")
vim.g.colors_name = "terminal-palette"
vim.opt.termguicolors = false

local highlights = {
  Normal = {},
  NormalNC = {},
  NormalFloat = {},
  SignColumn = {},
  EndOfBuffer = { ctermfg = 8 },
  Comment = { ctermfg = 8 },
  String = { ctermfg = 2 },
  Constant = { ctermfg = 3 },
  Statement = { ctermfg = 5, bold = true },
  Identifier = { ctermfg = 4 },
  Function = { ctermfg = 4 },
  Type = { ctermfg = 6 },
  PreProc = { ctermfg = 6 },
  Special = { ctermfg = 3 },
  DiagnosticError = { ctermfg = 1 },
  DiagnosticWarn = { ctermfg = 3 },
  DiagnosticInfo = { ctermfg = 4 },
  DiagnosticHint = { ctermfg = 6 },
  Visual = { ctermbg = 8, ctermfg = 15 },
  Search = { ctermbg = 3, ctermfg = 0 },
  StatusLine = { ctermbg = 0, ctermfg = 7 },
  StatusLineNC = { ctermfg = 8 },
  Pmenu = { ctermbg = 0, ctermfg = 7 },
  PmenuSel = { ctermbg = 4, ctermfg = 0 },
}
for name, highlight in pairs(highlights) do
  vim.api.nvim_set_hl(0, name, highlight)
end
