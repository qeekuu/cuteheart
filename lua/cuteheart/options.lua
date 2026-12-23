-- General Settings
local opt = vim.opt
opt.number = true           -- Show line numbers
-- opt.relativenumber = true-- Show relative line numbers
opt.signcolumn = "yes"      -- Always there, so the text does not jump
opt.cursorline = true	    -- Light the cursor line
opt.mouse = "a"             -- Enable mouse support
opt.guicursor = {           -- Cursor shapes per mode, in the color of the Cursor group
  "n-v-c-sm:block-Cursor",
  "i-ci-ve:ver25-Cursor",
  "r-cr-o:hor20-Cursor",
  "t:block-blinkon500-blinkoff500-TermCursor",
}
if vim.env.COLORTERM == "truecolor" or vim.env.COLORTERM == "24bit" then
  opt.termguicolors = true  -- Neovim does it too, but too late for the first installation
end
opt.winborder = "rounded"   -- Frame of floating windows
opt.pumborder = "rounded"   -- Frame of the command-line completion
opt.fillchars = {           -- Thick lines between windows
  vert = "┃", horiz = "━", horizup = "┻", horizdown = "┳",
  vertleft = "┫", vertright = "┣", verthoriz = "╋",
}
opt.showmode = false        -- The statusline shows the mode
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
