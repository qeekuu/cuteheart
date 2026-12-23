-- Checks the flash of copied text.
-- Run: nvim --clean --headless --cmd "set rtp^=." -l tests/yank_flash.lua
local yank_flash = require("cuteheart.yank_flash")
local checks, failures = 0, {}

-- Runs Normal mode keys and compares the pink ranges, as "from-to" lines
local function check(what, keys, expected)
  checks = checks + 1
  vim.cmd("normal! gg0" .. vim.keycode(keys))
  local found = {}
  for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(0, -1, 0, -1, { details = true })) do
    if mark[4].hl_group == "CuteheartYank" then
      table.insert(found, ("%d:%d-%d:%d"):format(mark[2] + 1, mark[3], mark[4].end_row + 1, mark[4].end_col))
    end
  end
  if not vim.deep_equal(found, expected) then
    table.insert(failures, ("%s: got %s, expected %s"):format(what, vim.inspect(found), vim.inspect(expected)))
  end
end

yank_flash.setup()
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "one two", "three", "four" })
check("a word", "yw", { "1:0-1:4" })
check("a block, instead of the word", "<C-v>jly", { "1:0-1:2", "2:0-2:2" })
vim.wait(yank_flash.TIME + 50)
check("gone after a moment", "", {})
check("deleted text", "x", {})
check("whole lines", "Vjy", { "1:0-3:0" })

if #failures > 0 then
  print("FAILED:\n" .. table.concat(failures, "\n"))
  os.exit(1)
end
print("OK: " .. checks .. " checks")
