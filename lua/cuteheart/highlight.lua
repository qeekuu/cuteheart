-- Sets a highlight group. Terminals without truecolor get the closest of their 256 colors.
local STEPS = { 0, 95, 135, 175, 215, 255 } -- of red, green and blue in the colors 16 to 231

local function closest_step(value)
  local best = 1
  for i, step in ipairs(STEPS) do
    if math.abs(step - value) < math.abs(STEPS[best] - value) then
      best = i
    end
  end
  return best
end

-- Backgrounds of a diff, picked by hand. The closest ones would all be the same gray.
local palette = require("cuteheart.palette")
local known = {
  [palette.kiss.diff_add] = 194,
  [palette.kiss.diff_change] = 230,
  [palette.kiss.diff_delete] = 224,
  [palette.kiss.diff_text] = 222,
  [palette.cherry.diff_add] = 23,
  [palette.cherry.diff_change] = 58,
  [palette.cherry.diff_delete] = 52,
  [palette.cherry.diff_text] = 94,
}

local M = {}

---@param hex string "#rrggbb"
---@return integer 16 to 255
function M.closest(hex)
  if known[hex] then
    return known[hex]
  end
  local r, g, b = tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16)
  local function distance(x, y, z)
    return (r - x) ^ 2 + (g - y) ^ 2 + (b - z) ^ 2
  end
  local i, j, k = closest_step(r), closest_step(g), closest_step(b)
  local gray = math.min(math.max(math.floor((r + g + b) / 3 / 10 - 0.3), 0), 23) -- 232 to 255
  local level = 8 + 10 * gray
  if distance(level, level, level) < distance(STEPS[i], STEPS[j], STEPS[k]) then
    known[hex] = 232 + gray
  else
    known[hex] = 16 + 36 * (i - 1) + 6 * (j - 1) + k - 1
  end
  return known[hex]
end

---@param name string
---@param style table as for nvim_set_hl()
function M.set(name, style)
  local fg, bg = style.fg, style.bg
  if fg or bg then
    style = vim.tbl_extend("keep", {
      ctermfg = fg and fg ~= "NONE" and M.closest(fg) or nil,
      ctermbg = bg and bg ~= "NONE" and M.closest(bg) or nil,
    }, style)
  end
  vim.api.nvim_set_hl(0, name, style)
end

return M
