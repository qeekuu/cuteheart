require("cuteheart.options")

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

require("lazy").setup("plugins")

require("cuteheart.keymaps")
