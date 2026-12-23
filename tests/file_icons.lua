-- Run from the repo root:
--   nvim --clean --headless --cmd "set rtp^=." -l tests/file_icons.lua
local closest = require("cuteheart.file_icons").closest
local palette = require("cuteheart.palette")
local failures, checks = {}, 0

local function check(ok, message)
  checks = checks + 1
  if not ok then
    table.insert(failures, message)
  end
end

for hex, expected in pairs({
  ["#000000"] = "ash", ["#ffffff"] = "ash", ["#6d8086"] = "ash", [""] = "ash",
  ["#ff0000"] = "error", ["#e37933"] = "coral", ["#ffbc03"] = "warning", ["#89e051"] = "mint",
  ["#519aba"] = "info", ["#a074c4"] = "violet", ["#f55385"] = "raspberry",
}) do
  check(closest(hex) == expected, ("%s: got %s, expected %s"):format(hex, closest(hex), expected))
end

-- Every color that exists ends up in the palette
for r = 0, 255, 51 do
  for g = 0, 255, 51 do
    for b = 0, 255, 51 do
      local hex = ("#%02x%02x%02x"):format(r, g, b)
      local name = closest(hex)
      check(palette.kiss[name] and palette.cherry[name], hex .. ": no color " .. tostring(name))
    end
  end
end

if #failures > 0 then
  io.stdout:write(table.concat(failures, "\n") .. "\n")
  io.stdout:write(("FAILED: %d of %d checks\n"):format(#failures, checks))
  os.exit(1)
end
io.stdout:write(("OK: %d checks\n"):format(checks))
