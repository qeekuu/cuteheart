require("cuteheart.options")
require("cuteheart.diagnostics")
require("cuteheart.variant").start() -- before the plugins, so they start in the right colors

-- Plugin Management (Lazy.nvim)
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({
      "git", "clone", "--filter=blob:none",
      "https://github.com/folke/lazy.nvim.git",
      "--branch=stable", lazypath,
    })
end
vim.opt.rtp:prepend(lazypath) -- Adds the downloaded manager to Neovim's runtimepath

require("cuteheart.backdrop").setup() -- lazy.nvim may open its window right away

local icons = require("cuteheart.icons")
require("lazy").setup("plugins", {
  install = { colorscheme = { "cuteheart" } }, -- for the window of the first installation
  ui = {
    border = "rounded",
    backdrop = 100, -- off, cuteheart.backdrop dims the editor and leaves the statusline bright
    icons = {
      loaded = icons.heart,
      not_loaded = icons.heart_outline,
      debug = icons.heart .. " ",
      list = { icons.heart, "➜", icons.heart_outline, "‒" },
    },
  },
})

require("cuteheart.keymaps")
require("cuteheart.start").setup()
require("cuteheart.heart").setup()
require("cuteheart.save_hearts").setup()
require("cuteheart.yank_flash").setup()
