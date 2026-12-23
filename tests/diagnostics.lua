-- Run from the repo root:
--   nvim --clean --headless --cmd "set rtp^=." -l tests/diagnostics.lua
require("cuteheart.diagnostics")
local icons = require("cuteheart.icons")
local severity = vim.diagnostic.severity
local failures, checks = {}, 0

local function equal(what, got, expected)
  checks = checks + 1
  if not vim.deep_equal(got, expected) then
    table.insert(failures, ("%s: got %s, expected %s"):format(what, vim.inspect(got), vim.inspect(expected)))
  end
end

vim.api.nvim_buf_set_lines(0, 0, -1, false, { "one", "two", "three" })
local namespace = vim.api.nvim_create_namespace("test")
vim.diagnostic.set(namespace, 0, {
  { lnum = 0, col = 0, severity = severity.HINT, message = "a hint", source = "Test", code = 12 },
  { lnum = 0, col = 0, severity = severity.ERROR, message = "first\nsecond", source = "Test", code = "bad" },
  { lnum = 1, col = 0, severity = severity.WARN, message = "a warning" },
})

local function float(line)
  vim.api.nvim_win_set_cursor(0, { line, 0 })
  local buf, win = vim.diagnostic.open_float()
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  local border = vim.api.nvim_win_get_config(win).border
  vim.api.nvim_win_close(win, true)
  return lines, type(border[1]) == "table" and border[1][2] or nil
end

vim.o.winborder = "rounded"
local lines, frame = float(1)
equal("error float", lines, {
  icons.heart_broken .. " first", "  second", "  Test  bad",
  icons.hint .. " a hint", "  Test  12",
})
equal("frame with an error", frame, "CuteheartErrorBorder")
lines, frame = float(2)
equal("warning float", lines, { icons.warning .. " a warning" })
equal("frame without an error", frame, nil)

local signs, texts = {}, {}
for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(0, -1, 0, -1, { details = true })) do
  local details = mark[4]
  if details.sign_text then signs[vim.trim(details.sign_text)] = true end
  if details.virt_text then
    texts[mark[2] + 1] = table.concat(vim.tbl_map(function(chunk) return chunk[1] end, details.virt_text))
  end
end
equal("signs", signs, { [icons.heart_broken] = true, [icons.hint] = true, [icons.warning] = true })
equal("text after line 1", vim.trim(texts[1]), icons.heart_broken .. " first  second") -- Neovim joins lines with two spaces
equal("text after line 2", vim.trim(texts[2]), icons.warning .. " a warning")

if #failures > 0 then
  io.stdout:write(table.concat(failures, "\n") .. "\n")
  io.stdout:write(("FAILED: %d of %d checks\n"):format(#failures, checks))
  os.exit(1)
end
io.stdout:write(("OK: %d checks\n"):format(checks))
