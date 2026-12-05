require("jcmorrow.set")
require("jcmorrow.remap")
vim.cmd([[
  autocmd BufReadPre * if getfsize(expand("%")) > 10000000 | syntax off | endif
]])

-- Rosé Pine follows `background`, which Neovim sets by asking the terminal
-- whether its background is light or dark: Dawn in light mode, Moon in dark.
require("rose-pine").setup({
  variant = "auto",
  dark_variant = "moon",
  styles = {
    bold = true,
    italic = true,
    transparency = false,
  },
})

vim.cmd([[colorscheme rose-pine]])
