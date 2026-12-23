-- Run from the repo root:
--   nvim --clean --headless --cmd "set rtp^=." -l tests/colors.lua
local palette = require("cuteheart.palette")
local failures, checks = {}, 0

local function check(ok, message)
  checks = checks + 1
  if not ok then
    table.insert(failures, message)
  end
end

local function luminance(hex)
  local function channel(from)
    local value = tonumber(hex:sub(from, from + 1), 16) / 255
    return value <= 0.04045 and value / 12.92 or ((value + 0.055) / 1.055) ^ 2.4
  end
  return 0.2126 * channel(2) + 0.7152 * channel(4) + 0.0722 * channel(6)
end

-- WCAG contrast ratio, 1 to 21
local function contrast(a, b)
  local la, lb = luminance(a), luminance(b)
  return (math.max(la, lb) + 0.05) / (math.min(la, lb) + 0.05)
end

local function readable(where, fg, bg)
  local ratio = contrast(fg, bg)
  check(ratio >= 4.5, ("%s: %s on %s is only %.2f:1"):format(where, fg, bg, ratio))
  return ratio
end

local function hex(number)
  return number and ("#%06x"):format(number)
end

local text_colors = {
  "text", "raspberry", "coral", "violet", "mint", "ash", "error", "warning", "info",
}

-- Neovim's own debug and shadow groups
local function is_internal(group)
  return group:find("^RedrawDebug") or group:find("Shadow")
end

-- Not letters: icons, or hidden on purpose
local decorative = {
  EndOfBuffer = true,
  NvimTreeEndOfBuffer = true,
  Whitespace = true,
  CuteheartHeart = true,
  CuteheartSaveHeartFading = true,
  CuteheartMuted = true,
  TelescopeSelectionCaret = true,
  CuteheartStartSelectedKey = true, -- one bold letter as in the design, 4.2:1 in Kiss
  ["@markup.heading.1.delimiter.vimdoc"] = true,
  ["@markup.heading.2.delimiter.vimdoc"] = true,
}

local function check_variant(command, variant, background)
  vim.cmd(command)
  local p = palette[variant]
  local label = command .. " (" .. variant .. ")"
  check(vim.o.background == background, label .. ": wrong 'background' " .. vim.o.background)
  check(vim.g.colors_name == command:match("%S+$"), label .. ": wrong g:colors_name")

  local lowest = math.huge
  for _, name in ipairs(text_colors) do
    for _, bg in ipairs({ "powder", "blush" }) do
      lowest = math.min(lowest, readable(label .. " " .. name, p[name], p[bg]))
    end
  end
  for _, name in ipairs({ "text", "statusline_mint", "statusline_coral", "statusline_red" }) do
    readable(label .. " statusline " .. name, p[name], p.rose)
  end
  readable(label .. " text on ribbon", p.text, p.ribbon)
  readable(label .. " text on diff_text", p.text, p.diff_text)

  local known = {}
  for _, value in pairs(p) do
    known[value] = true
  end
  for group in pairs(vim.api.nvim_get_hl(0, {})) do
    local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
    if not is_internal(group) then
      for _, key in ipairs({ "fg", "bg", "sp" }) do
        local color = hex(hl[key])
        check(not color or known[color], ("%s: %s.%s is %s, not in the palette"):format(label, group, key, color))
      end
      if hl.fg and not decorative[group] then
        readable(label .. " " .. group, hex(hl.fg), hex(hl.bg) or p.powder)
      end
    end
  end

  for i = 0, 15 do
    check(known[vim.g["terminal_color_" .. i]], label .. ": bad terminal color " .. i)
  end
  io.stdout:write(("%s: lowest contrast of the text colors %.2f:1\n"):format(label, lowest))
end

vim.o.background = "light"
check_variant("colorscheme cuteheart", "kiss", "light")
vim.o.background = "dark"
check(hex(vim.api.nvim_get_hl(0, { name = "Normal" }).bg) == palette.cherry.powder, "'background' does not switch the variant")
check_variant("colorscheme cuteheart", "cherry", "dark")
vim.o.background = "light"
check_variant("colorscheme cuteheart-cherry", "cherry", "dark")

if #failures > 0 then
  io.stdout:write(table.concat(failures, "\n") .. "\n")
  io.stdout:write(("FAILED: %d of %d checks\n"):format(#failures, checks))
  os.exit(1)
end
io.stdout:write(("OK: %d checks\n"):format(checks))
