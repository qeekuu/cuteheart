-- Run from the repo root:
--   nvim --clean --headless --cmd "set rtp^=." -l tests/backdrop.lua
local backdrop = require("cuteheart.backdrop")
local failures, checks = {}, 0

local function equal(what, got, expected)
  checks = checks + 1
  if not vim.deep_equal(got, expected) then
    table.insert(failures, ("%s: got %s, expected %s"):format(what, vim.inspect(got), vim.inspect(expected)))
  end
end

local function float()
  local buf = vim.api.nvim_create_buf(false, true)
  return vim.api.nvim_open_win(buf, true, { relative = "editor", row = 2, col = 2, width = 20, height = 5, zindex = 60 })
end

vim.o.termguicolors = true
vim.o.winborder = "rounded"
vim.o.laststatus = 3

local win = float()
local dim = backdrop.open(win)
local config = vim.api.nvim_win_get_config(dim)
equal("under the window", config.zindex, 59)
equal("covers all but the statusline and command line", { config.width, config.height }, { vim.o.columns, vim.o.lines - 2 })
equal("no frame", config.border, "none")
equal("does not take the focus", vim.api.nvim_get_current_win(), win)
vim.api.nvim_win_close(win, true)
equal("closes with the window", vim.api.nvim_win_is_valid(dim), false)

local first, second = float(), float()
local dim_first, dim_second = backdrop.open(first), backdrop.open(second)
vim.api.nvim_win_close(second, true)
equal("another window does not close it", vim.api.nvim_win_is_valid(dim_first), true)
equal("closes only its own", vim.api.nvim_win_is_valid(dim_second), false)
vim.cmd("noautocmd call nvim_win_close(" .. first .. ", v:true)")
vim.cmd("new")
equal("closes when the event was missed", vim.api.nvim_win_is_valid(dim_first), false)

vim.o.termguicolors = false
equal("not without true colors", backdrop.open(float()), nil)

if #failures > 0 then
  io.stdout:write(table.concat(failures, "\n") .. "\n")
  io.stdout:write(("FAILED: %d of %d checks\n"):format(#failures, checks))
  os.exit(1)
end
io.stdout:write(("OK: %d checks\n"):format(checks))
