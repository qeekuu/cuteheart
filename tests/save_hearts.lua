-- Checks the hearts after saving a file.
-- Run: nvim --clean --headless --cmd "set rtp^=." -l tests/save_hearts.lua
local save_hearts = require("cuteheart.save_hearts")
local namespace = vim.api.nvim_create_namespace("cuteheart-save-hearts")
local checks, failures = 0, {}

local function equal(what, got, expected)
  checks = checks + 1
  if not vim.deep_equal(got, expected) then
    table.insert(failures, ("%s: got %s, expected %s"):format(what, vim.inspect(got), vim.inspect(expected)))
  end
end

-- Hearts as "line:column"
local function hearts(buf)
  local places = vim.tbl_map(function(mark)
    return mark[2] + 1 .. ":" .. mark[4].virt_text_win_col
  end, vim.api.nvim_buf_get_extmarks(buf or 0, namespace, 0, -1, { details = true }))
  table.sort(places)
  return places
end
local function finish()
  vim.wait(save_hearts.END + 60)
end

save_hearts.setup()
local folder = vim.fn.tempname()
vim.fn.mkdir(folder)
vim.cmd.edit(folder .. "/one.txt")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "1", "22", "a longer line", "4444", "5", ("x"):rep(78) })
vim.api.nvim_win_set_cursor(0, { 5, 0 })

vim.cmd("silent write")
equal("nothing while writing", hearts(), {})
vim.wait(30)
equal("first heart, right of the longest line around", hearts(), { "5:15" })
local tick, cursor = vim.b.changedtick, vim.api.nvim_win_get_cursor(0)
vim.cmd("silent write")
vim.wait(130)
equal("saving again does not start over", #hearts(), 2)
vim.wait(120)
equal("three hearts", hearts(), { "3:18", "4:15", "4:21" })
finish()
equal("all gone", hearts(), {})
equal("the file and the cursor stay the same", { vim.b.changedtick, vim.api.nvim_win_get_cursor(0), vim.bo.modified }, { tick, cursor, false })

vim.api.nvim_win_set_cursor(0, { 1, 0 })
vim.cmd("silent write")
vim.wait(270)
equal("in the first line", hearts(), { "1:3", "1:6", "1:9" })
finish()

vim.api.nvim_win_set_cursor(0, { 6, 0 })
vim.cmd("silent write")
vim.wait(30)
equal("no room, no hearts", hearts(), {})

vim.api.nvim_win_set_cursor(0, { 1, 0 })
local one = vim.api.nvim_get_current_buf()
vim.o.hidden = true
vim.cmd.edit(folder .. "/two.txt")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "two" })
local two = vim.api.nvim_get_current_buf()
vim.api.nvim_buf_set_lines(one, 0, 1, false, { "changed" })
vim.cmd("silent wall")
vim.wait(30)
equal(":wa, only in the current file", { #hearts(one), #hearts(two) }, { 0, 1 })
vim.cmd("silent bwipeout!")
finish() -- the file is gone while its hearts still fly
vim.cmd("silent write")
vim.wait(30)
equal("works again", #hearts(), 1)
vim.api.nvim_buf_set_lines(0, 0, -1, false, {})
finish()
equal("lines deleted during the flight", { hearts(), vim.v.errmsg }, { {}, "" })
vim.fn.delete(folder, "rf")

if #failures > 0 then
  print("FAILED:\n" .. table.concat(failures, "\n"))
  os.exit(1)
end
print("OK: " .. checks .. " checks")
