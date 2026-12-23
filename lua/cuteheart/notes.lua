-- Little notes for the start screen
local M = {}

M.day = {
  "This code likes you too.",
  "Small steps still move the cursor.",
  "Commit first, then go hug someone.",
  "Your future self says thanks for the comment.",
  "A clean diff is a love letter.",
  "Even the longest function started with one line.",
  "Nobody remembers the bug. Everybody remembers the fix.",
  "Drink some water. The compiler can wait.",
  "You are allowed to delete code you worked hard on.",
  "A good name is half of the documentation.",
  "You have fixed harder things than this.",
  "Be kind to old code. Someone was learning there.",
  "A failing test is an honest friend.",
  "Stretch your back. The brackets will stay closed.",
  "It is fine not to know yet.",
  "Ask the question. Someone else is wondering too.",
  "A small function is a small promise, kept.",
  "Your pace is a good pace.",
  "Done and rested beats perfect and tired.",
  "Every expert has searched for that error too.",
  "Take the long way once, then write it down.",
  "This little heart believes in you.",
}

M.night = {
  "The bug will still be there tomorrow. You need rest today.",
  "Sleep is the best debugger you have.",
  "Write one line for tomorrow's you and close the lid.",
  "The stars are out. Your branch will wait.",
  "Tired eyes write long bugs.",
  "Save the file, dim the screen, breathe out.",
  "Tomorrow you will see it in five minutes.",
}

M.holiday = {
  "Wrap your functions like gifts: small and with a clear name.",
  "May your tests be green and your tea be warm.",
  "No deploys today. Doctor Heart's orders.",
  "Unwrap one small feature at a time.",
  "The best present is a message to someone you miss.",
  "Let the build rest. The cookies are ready.",
  "A new year is just a fresh branch.",
}

-- One note per line. Empty lines and lines that start with # do not count.
---@param path string
---@return string[]
function M.read(path)
  local file = io.open(path, "r")
  if not file then
    return {}
  end
  local notes = {}
  for line in file:lines() do
    line = vim.trim((line:gsub("%c", " ")))
    if line ~= "" and line:sub(1, 1) ~= "#" then
      table.insert(notes, line)
    end
  end
  file:close()
  return notes
end

-- Night and holiday notes come up in two of three draws, the usual ones in the rest
---@param season "night"|"holiday"|nil
---@param own string[] notes of the user
---@param last string? the note that must not come up again
---@param random fun(n: integer): integer from 1 to n
function M.pick(season, own, last, random)
  local pool = vim.list_extend(vim.list_slice(M.day), own)
  if season and random(3) > 1 then
    pool = M[season]
  end
  pool = vim.tbl_filter(function(note) return note ~= last end, pool)
  return pool[random(#pool)]
end

local function state_file()
  return vim.fs.joinpath(vim.fn.stdpath("state"), "cuteheart-note")
end

-- Picks a note and remembers it, so the next start shows another one
---@param season "night"|"holiday"|nil
function M.next(season)
  local own = M.read(vim.fs.joinpath(vim.fn.stdpath("config"), require("cuteheart.config").notes_file))
  local note = M.pick(season, own, M.read(state_file())[1], function(n) return vim.fn.rand() % n + 1 end)
  -- Without the file (a read-only disk) a note may repeat, nothing else breaks
  pcall(vim.fn.mkdir, vim.fn.stdpath("state"), "p")
  local file = io.open(state_file(), "w")
  if file then
    file:write(note, "\n")
    file:close()
  end
  return note
end

return M
