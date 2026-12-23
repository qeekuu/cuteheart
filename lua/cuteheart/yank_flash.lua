-- Copied text turns pink for a moment
local M = {}

M.TIME = 200 -- ms

function M.setup()
  if not require("cuteheart.config").yank_flash then
    return
  end
  local flash = vim.hl.hl_op or vim.hl.on_yank -- the first one replaces the other in Neovim 0.13
  vim.api.nvim_create_autocmd("TextYankPost", {
    group = vim.api.nvim_create_augroup("cuteheart-yank-flash", { clear = true }),
    callback = function()
      flash({ higroup = "CuteheartYank", timeout = M.TIME })
    end,
  })
end

return M
