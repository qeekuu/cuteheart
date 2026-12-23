-- Run from the repo root:
--   nvim --clean --headless --cmd "set rtp^=." -l tests/start.lua
local start = require("cuteheart.start")
local notes = require("cuteheart.notes")
local mascot = require("cuteheart.mascot")
local variant = require("cuteheart.variant")
local failures, checks = {}, 0

local function equal(what, got, expected)
  checks = checks + 1
  if not vim.deep_equal(got, expected) then
    table.insert(failures, ("%s: got %s, expected %s"):format(what, vim.inspect(got), vim.inspect(expected)))
  end
end

-- Time of day and holidays: { month, day, hour, variant, mood, hat, greeting }
local late = "It's late. Save and get some sleep."
for _, case in ipairs({
  { 5, 10, 5, "cherry", "asleep", false, late },
  { 5, 10, 6, "kiss", "happy", false, "Good morning" },
  { 5, 10, 11, "kiss", "happy", false, "Good morning" },
  { 5, 10, 12, "kiss", "happy", false, "Good afternoon" },
  { 5, 10, 17, "kiss", "happy", false, "Good afternoon" },
  { 5, 10, 18, "cherry", "happy", false, "Good evening" },
  { 5, 10, 22, "cherry", "happy", false, "Good evening" },
  { 5, 10, 23, "cherry", "asleep", false, late },
  { 5, 10, 0, "cherry", "asleep", false, late },
  { 12, 5, 10, "kiss", "happy", false, "Good morning" },
  { 12, 6, 10, "kiss", "happy", true, "Happy holidays" },
  { 12, 24, 19, "cherry", "happy", true, "Happy holidays" },
  { 12, 24, 23, "cherry", "asleep", true, late },
  { 1, 6, 10, "kiss", "happy", true, "Happy holidays" },
  { 1, 7, 10, "kiss", "happy", false, "Good morning" },
}) do
  local month, day, hour = case[1], case[2], case[3]
  local label = ("%d-%02d %d:00"):format(month, day, hour)
  local scene = start.scene({ month = month, day = day, hour = hour }, true)
  equal(label .. " variant", variant.pick("auto", hour), case[4])
  equal(label .. " heart", { scene.mood, scene.hat, scene.greeting }, { case[5], case[6], case[7] })
end
equal("holidays off", start.scene({ month = 12, day = 24, hour = 10 }, false).greeting, "Good morning")
equal("holidays off, hat", start.scene({ month = 12, day = 24, hour = 10 }, false).hat, false)

-- Sprites
for name, size in pairs({ happy = { 32, 22 }, sad = { 32, 22 }, asleep = { 32, 22 }, hat = { 32, 9 }, logo = { 35, 7 } }) do
  local rows = mascot.sprites[name]
  equal(name .. " height", #rows, size[2])
  for y, row in ipairs(rows) do
    equal(("%s row %d width"):format(name, y), #row, size[1])
    equal(("%s row %d colors"):format(name, y), row:find("[^.BplPdrtRDow#]"), nil)
  end
end
equal("heart lines", #mascot.half_blocks(mascot.heart("happy", false), mascot.colors), 11)
equal("heart lines with the hat", #mascot.half_blocks(mascot.heart("asleep", true), mascot.colors), 14)
equal("the hat does not change the heart", mascot.heart("happy", false), mascot.sprites.happy)

-- Notes
local function random(n) return vim.fn.rand() % n + 1 end
for _, season in ipairs({ "day", "night", "holiday" }) do
  local last, special = nil, 0
  for _ = 1, 600 do
    local note = notes.pick(season ~= "day" and season or nil, { "my own" }, last, random)
    if note == last or note == nil then
      equal(season .. " note repeats", note, "another one")
    end
    special = special + (vim.list_contains(notes[season], note) and 1 or 0)
    last = note
  end
  equal(season .. " notes come up most of the time", special > 300, true)
end
local seen = {}
for i = 1, #notes.day + 1 do
  seen[notes.pick(nil, { "my own" }, nil, function() return i end)] = true
end
equal("own notes are in the pool", seen["my own"], true)
equal("example file", #notes.read("notes.example.txt"), 2)
equal("missing file", notes.read("no-such-file.txt"), {})
for _, season in ipairs({ "day", "night", "holiday" }) do
  for _, note in ipairs(notes[season]) do
    equal("fits in one line: " .. note, #note <= 74, true)
  end
end

-- Every size: nothing overlaps, sticks out or falls below the window
local long = ("A very long note of my own "):rep(12)
for width = 20, 200, 3 do
  for height = 6, 60 do
    for _, note in ipairs({ notes.day[1], long }) do
      for _, hat in ipairs({ true, false }) do
        local state = {
          scene = { mood = "asleep", hat = hat, greeting = late },
          note = note, footer = "26 plugins, ready in 100 ms", selected = 1,
        }
        local page = start.page(state, width, height)
        local problem
        for row, pieces in pairs(page.rows) do
          table.sort(pieces, function(a, b) return a[1] < b[1] end)
          local column = 0
          for _, piece in ipairs(pieces) do
            if piece[1] < column then problem = "overlap in row " .. row end
            column = piece[1] + vim.api.nvim_strwidth(piece[2])
          end
          if width >= 22 and column > width then problem = "row " .. row .. " is too wide" end
          if row < 0 or row >= height then problem = "row " .. row .. " is outside" end
        end
        equal(("page %dx%d"):format(width, height), problem, nil)
      end
    end
  end
end

if #failures > 0 then
  io.stdout:write(table.concat(vim.list_slice(failures, 1, 20), "\n") .. "\n")
  io.stdout:write(("FAILED: %d of %d checks\n"):format(#failures, checks))
  os.exit(1)
end
io.stdout:write(("OK: %d checks\n"):format(checks))
