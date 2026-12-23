if vim.fn.has("nvim-0.12") == 0 then
  vim.api.nvim_echo({ { "cuteheart needs Neovim 0.12 or newer", "ErrorMsg" } }, true, {})
  return
end

require("cuteheart.options")
require("cuteheart.diagnostics")
require("cuteheart.variant").start() -- before the plugins, so they start in the right colors

-- Plugin Management (Lazy.nvim)
if not require("cuteheart.bootstrap")() then
  return
end

require("cuteheart.backdrop").setup() -- lazy.nvim may open its window right away

local icons = require("cuteheart.icons")
require("lazy").setup("plugins", {
  install = { colorscheme = { "cuteheart" } }, -- for the window of the first installation
  rocks = { enabled = false }, -- no plugin here needs luarocks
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
