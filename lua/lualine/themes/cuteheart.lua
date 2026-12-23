-- lualine loads this file again after every change of the color scheme
local variant = require("cuteheart.highlights").variant()
local p = require("cuteheart.palette")[variant]

local function mode(color)
  return {
    a = { fg = p.powder, bg = color, gui = "bold" },
    b = { fg = p.text, bg = p.rose },
    c = { fg = p.text, bg = p.rose },
  }
end

return {
  normal = mode(p.raspberry),
  insert = mode(p.mint),
  visual = mode(p.violet),
  command = mode(p.coral),
  replace = mode(p.error),
  terminal = mode(p.info),
}
