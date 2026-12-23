-- General Keymappings
local map = vim.keymap.set

-- Move between windows (Alt + hjkl)
map('n', '<A-h>', '<C-w>h', { desc = "Window left" })
map('n', '<A-j>', '<C-w>j', { desc = "Window below" })
map('n', '<A-k>', '<C-w>k', { desc = "Window above" })
map('n', '<A-l>', '<C-w>l', { desc = "Window right" })

-- Move lines (Alt + Up/Down), like in VS Code
map('n', '<A-Up>', '<cmd>m .-2<CR>==', { silent = true, desc = "Move line up" })
map('n', '<A-Down>', '<cmd>m .+1<CR>==', { silent = true, desc = "Move line down" })
map('i', '<A-Up>', '<Esc><cmd>m .-2<CR>==gi', { silent = true, desc = "Move line up" })
map('i', '<A-Down>', '<Esc><cmd>m .+1<CR>==gi', { silent = true, desc = "Move line down" })
map('v', '<A-Up>', ":m '<-2<CR>gv=gv", { silent = true, desc = "Move line up" })
map('v', '<A-Down>', ":m '>+1<CR>gv=gv", { silent = true, desc = "Move line down" })

-- LSP hover docs
map('n', 'gh', "<cmd>lua vim.lsp.buf.hover()<CR>", { desc = "Show docs" })

-- Go to definition
map('n', "gd", "<cmd>lua vim.lsp.buf.definition()<CR>", { desc = "Go to definition" })

-- Show errors
map('n', "ge", "<cmd>lua vim.diagnostic.open_float()<CR>", { desc = "Show error details" })

-- Switch between Kiss (light) and Cherry (dark) until Neovim closes
map('n', '<leader>k', function() require("cuteheart.variant").toggle() end, { desc = "Switch Kiss / Cherry" })
