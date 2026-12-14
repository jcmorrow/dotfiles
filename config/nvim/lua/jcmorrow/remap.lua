local vim = vim

local function vim_opt_toggle(opt, on, off, name)
  local message = name
  if vim.opt[opt]:get() == off then
    vim.opt[opt] = on
    message = message .. " enabled"
  else
    vim.opt[opt] = off
    message = message .. " disabled"
  end
  vim.notify(message)
end

vim.keymap.set("n", "<C-n>", function()
  Snacks.explorer()
end)

vim.keymap.set("n", "<C-,>", function()
  local file = vim.fn.expand("%")
  if file == "" then
    return
  end
  Snacks.explorer.reveal({ file = file })
end)

vim.keymap.set("n", "<C-.>", function()
  vim_opt_toggle("number", true, false, "Line number")
end)
vim.keymap.set("n", "<leader>u", vim.cmd.UndotreeToggle)

-- keep page up/down in the middle of the screen
vim.keymap.set("n", "<C-u>", "<C-u>zz")
vim.keymap.set("n", "<C-d>", "<C-d>zz")
-- keep search matches in the middle of the screen
vim.keymap.set("n", "n", "nzzzv")
vim.keymap.set("n", "N", "Nzzzv")

vim.keymap.set("x", "<leader>p", '"_dP')

vim.keymap.set("n", "gd", vim.lsp.buf.definition)
vim.keymap.set("n", "gr", vim.lsp.buf.references)

-- space space go to previous buffer
vim.keymap.set("n", "<leader><leader>", "<c-^>")

-- space s replace all instances of word under cursor
vim.keymap.set(
  "n",
  "<leader>s",
  ":%s/\\<<C-r><C-w>\\>/<C-r><C-w>/gI<Left><Left><Left>"
)

vim.keymap.set("n", "<leader>e", function()
  vim.diagnostic.goto_next()
  vim.diagnostic.open_float()
end, { noremap = true, silent = true })

vim.keymap.set("n", "<leader>E", function()
  vim.diagnostic.goto_prev()
  vim.diagnostic.open_float()
end, { noremap = true, silent = true })

vim.keymap.set("n", "<leader>pp", function()
  require("snacks").picker.projects()
end, { noremap = true })

vim.keymap.set("n", "<leader>S", function()
  Snacks.picker.lsp_workspace_symbols()
end, { noremap = true })
