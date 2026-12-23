-- Checks the 256 colors for terminals without truecolor.
-- Run: nvim --clean --headless --cmd "set rtp^=." -l tests/highlight.lua
local closest = require("cuteheart.highlight").closest
local checks, failures = 0, {}

local function check(ok, message)
  checks = checks + 1
  if not ok then
    table.insert(failures, message)
  end
end

for hex, expected in pairs({
  ["#000000"] = 16, ["#ffffff"] = 231, ["#ff0000"] = 196, ["#5f87af"] = 67, -- exactly in the palette
  ["#080808"] = 232, ["#808080"] = 244, ["#eeeeee"] = 255, ["#060606"] = 232,
}) do
  check(closest(hex) == expected, ("%s: got %d, expected %d"):format(hex, closest(hex), expected))
end

for variant, p in pairs(require("cuteheart.palette")) do
  -- Colors that would hide something if they were the same
  for _, names in ipairs({
    { "powder", "blush", "rose", "ribbon" },
    { "powder", "diff_add", "diff_change", "diff_delete", "diff_text" },
    { "text", "raspberry", "ash", "error", "mint" },
  }) do
    local seen = {}
    for _, name in ipairs(names) do
      local color = closest(p[name])
      check(not seen[color], ("%s: %s and %s are both %d"):format(variant, name, seen[color] or "", color))
      seen[color] = name
    end
  end

  -- Every group with a color has the other one too
  vim.o.background = p.background
  vim.cmd.colorscheme("cuteheart")
  for name, style in pairs(vim.api.nvim_get_hl(0, {})) do
    if not name:find("^Nvim") and not name:find("^RedrawDebug") and not name:find("Shadow") and not name:find("%.vimdoc$") then
      check(not style.fg or style.ctermfg, variant .. ": no 256 color for the text of " .. name)
      check(not style.bg or style.ctermbg, variant .. ": no 256 color behind " .. name)
    end
  end
end

if #failures > 0 then
  print("FAILED:\n" .. table.concat(failures, "\n"))
  os.exit(1)
end
print("OK: " .. checks .. " checks")
