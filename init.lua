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

-- lazy.nvim dims the editor with a full-size window, which must not get a frame
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("cuteheart-lazy", { clear = true }),
  pattern = "lazy_backdrop",
  callback = function(args)
    vim.api.nvim_win_set_config(vim.fn.bufwinid(args.buf), { border = "none" })
  end,
})

require("lazy").setup("plugins", {
  install = { colorscheme = { "cuteheart" } }, -- for the window of the first installation
  ui = { border = "rounded" },
})

require("cuteheart.keymaps")
require("cuteheart.start").setup()
