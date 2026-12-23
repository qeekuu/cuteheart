-- Pixel art: the heart, its moods, the Santa hat and the logo.
-- One character is one pixel, "." is transparent.
local M = {}

-- The same in Kiss and Cherry
M.colors = {
  B = "#c2255c",
  p = "#f58fb2",
  l = "#ffd3e2",
  d = "#e0709a",
  ["#"] = "#4d1f36",
  w = "#fff4f8",
  r = "#d9487f",
  t = "#8ec5f0", -- a tear
  R = "#d7263d",
  D = "#a3172b",
  o = "#d79ab2",
}

M.sprites = {
  happy = {
    ".....BBBBB............BBBBB.....",
    "..BBBpppppBBB......BBBpppppBBB..",
    ".BppppplllppdB....BppppppppppdB.",
    ".BppplllpppppdB..BpppppppppppdB.",
    "BpppllpppppppppBBpppppppppppppdB",
    "BppllpppppppppppppppppppppppppdB",
    "BpplppppppppppppppppppppppppppdB",
    ".BpppppppppppppppppppppppppppdB.",
    ".BpppppppppppppppppppppppppppdB.",
    "..Bpppppppw#ppppppppw#ppppppdB..",
    "..Bppppppp##pppppppp##ppppppdB..",
    "...Bpppppppppp#pp#pppppppppdB...",
    "....Bpprrrppppp##ppppprrrpdB....",
    ".....BpppppppppppppppppppdB.....",
    "......BBpppppppppppppppdBB......",
    "........BpppppppppppppdB........",
    ".........BpppppppppppdB.........",
    "..........BBpppppppdBB..........",
    "............BpppppdB............",
    ".............BpppdB.............",
    "..............BpdB..............",
    "...............BB...............",
  },
  sad = {
    ".....BBBBB............BBBBB.....",
    "..BBBpppppBBB......BBBpppppBBB..",
    ".BppppplllppdB....BppppppppppdB.",
    ".BppplllpppppdB..BpppppppppppdB.",
    "BpppllpppppppppBBpppppppppppppdB",
    "BppllpppppppppppppppppppppppppdB",
    "Bpplppppppp#pppppppp#pppppppppdB",
    ".Bppppppp##pppppppppp##ppppppdB.",
    ".BpppppppppppppppppppppppppppdB.",
    "..Bppppppp##pppppppp##ppppppdB..",
    "..Bpppppppw#ppppppppw#ppppppdB..",
    "...BpppppppppppppppppppppppdB...",
    "....Bpprrtppppp##ppppprrrpdB....",
    ".....Bppptpppp#pp#pppppppdB.....",
    "......BBptpppppppppppppdBB......",
    "........BpppppppppppppdB........",
    ".........BpppppppppppdB.........",
    "..........BBpppppppdBB..........",
    "............BpppppdB............",
    ".............BpppdB.............",
    "..............BpdB..............",
    "...............BB...............",
  },
  asleep = {
    ".....BBBBB............BBBBB.....",
    "..BBBpppppBBB......BBBpppppBBB..",
    ".BppppplllppdB....BppppppppppdB.",
    ".BppplllpppppdB..BpppppppppppdB.",
    "BpppllpppppppppBBpppppppppppppdB",
    "BppllpppppppppppppppppppppppppdB",
    "BpplppppppppppppppppppppppppppdB",
    ".BpppppppppppppppppppppppppppdB.",
    ".BpppppppppppppppppppppppppppdB.",
    "..BpppppppppppppppppppppppppdB..",
    "..Bpppppp#pp#pppppp#pp#pppppdB..",
    "...Bpppppp##pppppppp##pppppdB...",
    "....BpprrrpppppppppppprrrpdB....",
    ".....Bppppppppp##ppppppppdB.....",
    "......BBpppppppppppppppdBB......",
    "........BpppppppppppppdB........",
    ".........BpppppppppppdB.........",
    "..........BBpppppppdBB..........",
    "............BpppppdB............",
    ".............BpppdB.............",
    "..............BpdB..............",
    "...............BB...............",
  },
  hat = {
    ".........DDDDDD.................",
    ".......DDRRRRRRDD...............",
    "......DRRRRRRRRRRDD..oo.........",
    ".....DRRRRRRRRRRDDRDowwo........",
    "....DRRRRRRRRRRD.DDowwwwo.......",
    "..ooooooooooooooo..owwwwo.......",
    ".owwwwwwwwwwwwwwwo..owwo........",
    ".owwwwwwwwwwwwwwwo...oo.........",
    "..ooooooooooooooo...............",
  },
  logo = {
    ".........B......B................B.",
    ".........B......B................B.",
    "BBB.B.B.BBB.BBB.BBB.BBB.BBB.BBB.BBB",
    "B...B.B..B..B.B.B.B.B.B...B.B....B.",
    "B...B.B..B..BBB.B.B.BBB.BBB.B....B.",
    "B...B.B..B..B...B.B.B...B.B.B....B.",
    "BBB.BBB..BB.BBB.B.B.BBB.BBB.B....BB",
  },
}

-- The hat starts this many pixels above the heart and covers its top
M.HAT_ABOVE = 6

---@param mood "happy"|"sad"|"asleep"
---@param hat boolean
---@return string[] rows of pixels, HAT_ABOVE more of them with the hat
function M.heart(mood, hat)
  local rows = vim.list_slice(M.sprites[mood])
  if not hat then
    return rows
  end
  for _ = 1, M.HAT_ABOVE do
    table.insert(rows, 1, ("."):rep(#rows[1]))
  end
  for y, layer in ipairs(M.sprites.hat) do
    rows[y] = rows[y]:gsub("()(.)", function(x, below)
      local pixel = layer:sub(x, x)
      return pixel ~= "." and pixel or below
    end)
  end
  return rows
end

local function highlight(fg, bg)
  local name = "CuteheartPixel" .. fg:sub(2) .. (bg and "On" .. bg:sub(2) or "")
  require("cuteheart.highlight").set(name, { fg = fg, bg = bg })
  return name
end

-- Two rows of pixels fit in one line of text: "▀" has the color of the upper
-- pixel and the background of the lower one.
---@param rows string[]
---@param colors table<string, string>
---@return { [1]: integer, [2]: string, [3]: string }[][] lines of { column, text, highlight }
function M.half_blocks(rows, colors)
  local lines = {}
  for y = 1, #rows, 2 do
    local line = {}
    for x = 1, #rows[y] do
      local upper = colors[rows[y]:sub(x, x)]
      local lower = rows[y + 1] and colors[rows[y + 1]:sub(x, x)]
      if upper and upper == lower then
        table.insert(line, { x - 1, "█", highlight(upper) })
      elseif upper then
        table.insert(line, { x - 1, "▀", highlight(upper, lower) })
      elseif lower then
        table.insert(line, { x - 1, "▄", highlight(lower) })
      end
    end
    table.insert(lines, line)
  end
  return lines
end

-- One pixel is a background two columns wide, for the heart behind the code
---@param rows string[]
---@param colors table<string, string>
---@return { [1]: integer, [2]: integer, [3]: string }[][] lines of { from, to, highlight }
function M.backgrounds(rows, colors)
  local lines = {}
  for y, row in ipairs(rows) do
    local line = {}
    local x = 1
    while x <= #row do
      local pixel = row:sub(x, x)
      local last = x
      while row:sub(last + 1, last + 1) == pixel do
        last = last + 1
      end
      if colors[pixel] then
        local name = "CuteheartBackground" .. colors[pixel]:sub(2)
        require("cuteheart.highlight").set(name, { bg = colors[pixel] })
        table.insert(line, { 2 * (x - 1), 2 * last, name })
      end
      x = last + 1
    end
    lines[y] = line
  end
  return lines
end

return M
