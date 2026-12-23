-- Run from the repo root:
--   nvim --clean --headless --cmd "set rtp^=." -l tests/variant.lua
local variant = require("cuteheart.variant")
local palette = require("cuteheart.palette")
local failures, checks = {}, 0

local function equal(what, got, expected)
  checks = checks + 1
  if got ~= expected then
    table.insert(failures, ("%s: got %s, expected %s"):format(what, tostring(got), tostring(expected)))
  end
end

for hour = 0, 23 do
  local expected = hour >= 6 and hour <= 17 and "kiss" or "cherry"
  equal(("auto at %d:00"):format(hour), variant.pick("auto", hour), expected)
  equal(("kiss at %d:00"):format(hour), variant.pick("kiss", hour), "kiss")
  equal(("cherry at %d:00"):format(hour), variant.pick("cherry", hour), "cherry")
end

local function background()
  return ("#%06x"):format(vim.api.nvim_get_hl(0, { name = "Normal" }).bg)
end

variant.set("kiss")
equal("kiss is on", background(), palette.kiss.powder)
equal("terminal colors are ignored", vim.api.nvim_get_option_info2("background", {}).was_set, true)
variant.toggle()
equal("switched to cherry", background(), palette.cherry.powder)
variant.toggle()
equal("switched back to kiss", background(), palette.kiss.powder)
vim.cmd.colorscheme("cuteheart-cherry")
variant.toggle()
equal("switched from cuteheart-cherry", background(), palette.kiss.powder)

if #failures > 0 then
  io.stdout:write(table.concat(failures, "\n") .. "\n")
  io.stdout:write(("FAILED: %d of %d checks\n"):format(#failures, checks))
  os.exit(1)
end
io.stdout:write(("OK: %d checks\n"):format(checks))
