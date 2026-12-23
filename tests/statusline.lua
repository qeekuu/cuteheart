-- Run from the repo root:
--   nvim --clean --headless --cmd "set rtp^=." -l tests/statusline.lua
local statusline = require("cuteheart.statusline")
local failures, checks = {}, 0

local function equal(what, got, expected)
  checks = checks + 1
  if not vim.deep_equal(got, expected) then
    table.insert(failures, ("%s: got %s, expected %s"):format(what, vim.inspect(got), vim.inspect(expected)))
  end
end

-- Heart meter: { line, line count, full, half, empty }
for _, case in ipairs({
  { 1, 1, 8, 0, 0 }, -- an empty file: its only line is the last one
  { 1, 26, 0, 0, 8 },
  { 5, 26, 1, 1, 6 },
  { 13, 26, 4, 0, 4 }, -- the middle
  { 17, 26, 5, 0, 3 },
  { 25, 26, 7, 1, 0 },
  { 26, 26, 8, 0, 0 },
  { 1, 100000, 0, 0, 8 },
  { 99999, 100000, 7, 1, 0 }, -- all hearts only on the very last line
  { 100000, 100000, 8, 0, 0 },
}) do
  local line, count, full, half, empty = unpack(case)
  equal(("hearts on line %d of %d"):format(line, count), { statusline.hearts(line, count) }, { full, half, empty })
end

for mode, label in pairs({
  n = "NORMAL", no = "NORMAL", niI = "NORMAL", nt = "NORMAL",
  i = "INSERT", ic = "INSERT",
  v = "VISUAL", V = "VISUAL", ["\22"] = "VISUAL", s = "VISUAL",
  c = "COMMAND", ["r?"] = "COMMAND",
  R = "REPLACE", Rv = "REPLACE",
  t = "TERMINAL",
}) do
  equal("mode " .. mode, statusline.mode(mode).label, label)
end

-- Order of hiding: hearts, branch and changes, file type
local always, filetype, branch = 34, 7, 4
equal("200 columns", statusline.layout(200, always, filetype, branch), { filetype = true, git = true, meter = true })
equal("80 columns", statusline.layout(80, always, filetype, branch), { filetype = true, git = true, meter = false })
equal("60 columns", statusline.layout(60, always, filetype, branch), { filetype = true, git = false, meter = false })
equal("36 columns", statusline.layout(36, always, filetype, branch), { filetype = false, git = false, meter = false })
equal("no repo", statusline.layout(70, always, filetype, 0), { filetype = true, git = true, meter = true })

-- Names above the windows
vim.cmd("edit one.lua")
equal("one window", statusline.window_name(), "")
vim.cmd("vsplit two.lua")
equal("split, new window", statusline.window_name(), "two.lua")
vim.cmd("wincmd p")
equal("split, old window", statusline.window_name(), "one.lua")
vim.api.nvim_open_win(0, true, { relative = "editor", row = 1, col = 1, width = 10, height = 3 })
equal("float", statusline.window_name(), "")
vim.cmd("close | only | vnew")
vim.bo.buftype = "nofile"
equal("plugin window", statusline.window_name(), "")
vim.cmd("wincmd p")
equal("file next to a plugin window", statusline.window_name(), "")

if #failures > 0 then
  io.stdout:write(table.concat(failures, "\n") .. "\n")
  io.stdout:write(("FAILED: %d of %d checks\n"):format(#failures, checks))
  os.exit(1)
end
io.stdout:write(("OK: %d checks\n"):format(checks))
