-- General Keymappings
local map = vim.keymap.set

-- Move between windows (Alt + hjkl)
map('n', '<A-h>', '<C-w>h')
map('n', '<A-j>', '<C-w>j')
map('n', '<A-k>', '<C-w>k')
map('n', '<A-l>', '<C-w>l')

-- Move lines (Alt + Up/Down), like in VS Code
map('n', '<A-Up>', '<cmd>m .-2<CR>==', { silent = true })
map('n', '<A-Down>', '<cmd>m .+1<CR>==', { silent = true })
map('i', '<A-Up>', '<Esc><cmd>m .-2<CR>==gi', { silent = true })
map('i', '<A-Down>', '<Esc><cmd>m .+1<CR>==gi', { silent = true })
map('v', '<A-Up>', ":m '<-2<CR>gv=gv", { silent = true })
map('v', '<A-Down>', ":m '>+1<CR>gv=gv", { silent = true })

-- LSP hover docs
map('n', 'gh', "<cmd>lua vim.lsp.buf.hover()<CR>")

-- Go to definition
map('n', "gd", "<cmd>lua vim.lsp.buf.definition()<CR>")

-- Show errors
map('n', "ge", "<cmd>lua vim.diagnostic.open_float()<CR>")
