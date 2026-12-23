require("cuteheart.options")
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

require("lazy").setup("plugins", {
  install = { colorscheme = { "cuteheart" } }, -- for the window of the first installation
})

require("cuteheart.keymaps")
require("cuteheart.start").setup()
