-- General Settings
local opt = vim.opt
opt.number = true           -- Show line numbers
-- opt.relativenumber = true-- Show relative line numbers
opt.cursorline = true	    -- Light the cursor line
opt.mouse = "a"             -- Enable mouse support
opt.clipboard = "unnamedplus" -- copy to system storage

opt.autoindent = true       -- Enable automatic indentation
opt.smarttab = true         -- Smart tabbing
opt.tabstop = 2             -- Number of spaces a <Tab> counts for
opt.shiftwidth = 2          -- Number of spaces for autoindent
opt.softtabstop = 2         -- Number of spaces for <Tab> when editing
opt.backspace = "indent,eol,start"

opt.ignorecase = true 	    -- Case insensitive search
opt.smartcase = true        -- Upper case if written
opt.wildmenu = true         -- Command-line completion menu
opt.wildmode = "full"       -- Full menu on completion
opt.completeopt:remove("preview")

-- Recognise .goose files
vim.filetype.add({ extension = { goose = "goose" } })
