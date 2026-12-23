-- Checks what is drawn over the lines of undotree.
-- Run: nvim --clean --headless --cmd "set rtp^=." -l tests/undo_history.lua
local overlay = require("cuteheart.undo_history").overlay
local icons = require("cuteheart.icons")
local checks, failures = 0, {}

local function check(name, line, expected)
  checks = checks + 1
  local found = vim.tbl_map(function(piece)
    return piece[1] .. piece[2]
  end, overlay(line))
  if not vim.deep_equal(found, expected) then
    table.insert(failures, ("%s: %s"):format(name, vim.inspect(found)))
  end
end

local heart = icons.heart
check("plain state", "*    4 (1 sec ago)", { "0•" })
check("saved state", "*    4 s (1 sec ago)", { "0" .. heart })
check("current state", "*    >12< (1 sec ago)", { "0" .. heart, "5 ", "8 " })
check("current saved state", "*    >4< s (1 sec ago)", { "0" .. heart, "5 ", "7 " })
check("oldest state", "*    0 (Orig)", { "0•" })
check("state on a branch", "| *    4 (1 sec ago)", { "0│", "2•" })
check("fork", "|/", { "0│", "1╱" })
check("merge", "|\\", { "0│", "1╲" })
check("empty line", "", {})

if #failures > 0 then
  print("FAILED:\n" .. table.concat(failures, "\n"))
  os.exit(1)
end
print("OK: " .. checks .. " checks")
