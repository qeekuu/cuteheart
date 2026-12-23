-- Checks the lazygit themes against the palette, and the list of config files.
-- Run: nvim --clean --headless --cmd "set rtp^=." -l tests/lazygit.lua
local checks, failures = 0, {}

local function check(ok, message)
  checks = checks + 1
  if not ok then
    table.insert(failures, message)
  end
end

local palette = require("cuteheart.palette")
local names = {} -- the themes with names of colors instead of colors
for _, variant in ipairs({ "kiss", "cherry" }) do
  local by_color = {}
  for name, color in pairs(palette[variant]) do
    if not name:find("^statusline_") then
      by_color[color] = name
    end
  end
  local text = table.concat(vim.fn.readfile("themes/lazygit-" .. variant .. ".yml"), "\n")
  names[variant] = text:gsub("^.-\ngui:", "gui:"):gsub("#%x%x%x%x%x%x", function(color)
    check(by_color[color], ("%s: %s is not in the palette"):format(variant, color))
    return by_color[color]
  end)
end
check(names.kiss == names.cherry, "the two themes use different colors or options")

local files = require("cuteheart.lazygit").files
local own = vim.fn.tempname()
vim.env.LG_CONFIG_FILE = own
check(#files("kiss") == 1, "a config file that does not exist is in the list")
vim.fn.writefile({}, own)
for _, variant in ipairs({ "kiss", "cherry" }) do
  local list = files(variant)
  check(#list == 2 and list[1] == own, variant .. ": your own config is not first")
  check(vim.endswith(list[2] or "", "/themes/lazygit-" .. variant .. ".yml"), variant .. ": wrong theme")
end
vim.fn.delete(own)

if #failures > 0 then
  print("FAILED:\n" .. table.concat(failures, "\n"))
  os.exit(1)
end
print("OK: " .. checks .. " checks")
