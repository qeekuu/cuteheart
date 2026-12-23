-- File icons in the colors of the palette, for the tree, Telescope and the statusline
local M = {}

local char = vim.fn.nr2char

-- Icons that differ from nvim-web-devicons
local by_extension = {
  rs = { icon = char(0xF323), name = "Rs" }, -- Ferris the crab
  goose = { icon = char(0xF01E5), name = "Goose" }, -- a duck, Nerd Fonts have no goose
}
local by_filename = {
  ["notes.txt"] = { icon = char(0xF01EE), name = "CuteheartNotes" }, -- little letters
  ["readme.md"] = { icon = char(0xF48A), name = "Md" }, -- like other Markdown files
}

-- Colors picked by hand, by the name that nvim-web-devicons gives the icon
local chosen = {
  Rs = "coral",
  Goose = "info",
  CuteheartNotes = "raspberry",
  Lua = "violet",
  Java = "coral",
  Json = "coral",
  Toml = "ash",
  Md = "info",
  Txt = "ash",
  License = "ash",
  Default = "ash",
}

-- The palette color closest to the original one
---@param hex string
---@return string name in palette.lua
function M.closest(hex)
  local r, g, b = hex:match("^#(%x%x)(%x%x)(%x%x)$")
  if not r then
    return "ash"
  end
  r, g, b = tonumber(r, 16) / 255, tonumber(g, 16) / 255, tonumber(b, 16) / 255
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local delta = max - min
  if delta < 0.15 then
    return "ash" -- gray, black and white
  end
  local hue
  if max == r then
    hue = 60 * (((g - b) / delta) % 6)
  elseif max == g then
    hue = 60 * ((b - r) / delta + 2)
  else
    hue = 60 * ((r - g) / delta + 4)
  end
  if hue < 10 or hue >= 350 then return "error" end
  if hue < 38 then return "coral" end
  if hue < 65 then return "warning" end
  if hue < 185 then return "mint" end
  if hue < 240 then return "info" end
  if hue < 300 then return "violet" end
  return "raspberry"
end

function M.apply()
  local devicons = require("nvim-web-devicons")
  local palette = require("cuteheart.palette")[require("cuteheart.highlights").variant()]
  local function paint(icon)
    if icon.name then
      local color = chosen[icon.name] or M.closest(icon.color or "")
      require("cuteheart.highlight").set("DevIcon" .. icon.name, { fg = palette[color] })
    end
  end
  for _, icon in pairs(devicons.get_icons()) do
    paint(icon)
  end
  paint({ name = "Default" })
end

function M.setup()
  local devicons = require("nvim-web-devicons")
  devicons.setup({
    override_by_extension = by_extension,
    override_by_filename = by_filename,
  })
  devicons.set_icon_by_filetype({ goose = "goose" })
  M.apply()
  -- The plugin brings its own colors back on both events, so this must come after setup()
  local group = vim.api.nvim_create_augroup("cuteheart-file-icons", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = M.apply })
  vim.api.nvim_create_autocmd("OptionSet", { group = group, pattern = "background", callback = M.apply })
end

return M
