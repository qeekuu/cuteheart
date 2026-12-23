-- Checks the heart behind the code: text stays readable and the window stays out of the way.
-- Run: nvim --clean --headless --cmd "set rtp^=." -l tests/heart.lua
local heart = require("cuteheart.heart")
local mascot = require("cuteheart.mascot")
local palette = require("cuteheart.palette")
local checks, failures = 0, {}

local function equal(what, got, expected)
  checks = checks + 1
  if not vim.deep_equal(got, expected) then
    table.insert(failures, ("%s: got %s, expected %s"):format(what, vim.inspect(got), vim.inspect(expected)))
  end
end

-- The window needs a real screen, so this part runs in another Neovim, see the end
local function test_window()
  vim.o.termguicolors, vim.o.hidden = true, true
  vim.cmd.colorscheme("cuteheart")
  heart.setup()

  ---@return integer[] windows with the heart in this tab page
  local function hearts()
    vim.wait(20)
    return vim.tbl_filter(function(win)
      return vim.api.nvim_win_get_config(win).zindex == 1
    end, vim.api.nvim_tabpage_list_wins(0))
  end
  local function resize(command)
    vim.cmd(command)
    vim.cmd("doautocmd WinResized") -- comes by itself only between two keys
  end
  local function parent()
    local win = hearts()[1]
    return win and vim.api.nvim_win_get_config(win).win
  end
  local function fresh()
    vim.cmd("silent! tabonly | silent! only | enew!")
  end

  vim.cmd("doautocmd VimEnter")
  equal("size of the screen", { vim.o.columns, vim.o.lines }, { 160, 60 })
  equal("heart in one window", #hearts(), 1)
  local options = vim.api.nvim_win_get_config(hearts()[1])
  equal("the cursor and the mouse skip it", { options.focusable, options.mouse }, { false, false })

  vim.cmd("vsplit")
  local left = vim.api.nvim_get_current_win()
  equal("heart in the active window", { #hearts(), parent() }, { 1, left })
  vim.cmd("wincmd w")
  local right = vim.api.nvim_get_current_win()
  equal("<C-w>w goes to the other window", right ~= left and right ~= hearts()[1], true)
  equal("the heart goes with it", parent(), right)
  vim.cmd("wincmd w")
  equal("<C-w>w goes back", vim.api.nvim_get_current_win(), left)
  vim.cmd("quit")
  equal("heart after :q", { #hearts(), parent() }, { 1, right })
  vim.cmd("vsplit | only")
  equal("heart after :only", { #hearts(), parent() }, { 1, vim.api.nvim_get_current_win() })
  equal("windows after :only", #vim.api.nvim_tabpage_list_wins(0), 2)

  fresh()
  resize("vsplit | vertical resize 69")
  equal("no heart in a narrow window", #hearts(), 0)
  resize("vertical resize 70")
  equal("heart in 70 columns", #hearts(), 1)
  fresh()
  resize("split | resize 23")
  equal("no heart in a low window", #hearts(), 0)
  resize("resize 24")
  equal("heart in 24 rows", #hearts(), 1)

  fresh()
  vim.cmd("vsplit | windo diffthis")
  equal("no heart in a diff", #hearts(), 0)
  vim.cmd("windo diffoff | only")
  equal("heart after the diff", #hearts(), 1)
  vim.bo.buftype = "nofile"
  vim.cmd("doautocmd FileType")
  equal("no heart in a plugin window", #hearts(), 0)
  fresh()
  local code = vim.api.nvim_get_current_win()
  equal("heart in the code window", parent(), code)
  vim.cmd("vsplit | enew | setlocal buftype=nofile | doautocmd FileType")
  equal("it waits in the code window", parent(), code)
  fresh()
  vim.cmd("tabnew")
  equal("heart in a new tab page", #hearts(), 1)
  vim.cmd("tabprevious")
  equal("heart in the old tab page", #hearts(), 1)
  vim.cmd("tabnext | tabclose")
  equal("heart after closing a tab page", #hearts(), 1)

  -- Moods. Only the sad heart has a tear
  local function mood()
    local buf = vim.api.nvim_win_get_buf(hearts()[1])
    local marks = vim.api.nvim_buf_get_extmarks(buf, -1, 0, -1, { details = true })
    local tear = vim.iter(marks):any(function(mark) return mark[4].hl_group == "CuteheartBackground8ec5f0" end)
    return tear and "sad" or "happy"
  end
  local severity = vim.diagnostic.severity
  local source = vim.api.nvim_create_namespace("test")
  local function report(buf, ...)
    vim.diagnostic.set(source, buf, vim.tbl_map(function(level)
      return { lnum = 0, col = 0, severity = level, message = "test" }
    end, { ... }))
  end
  fresh()
  local buf = vim.api.nvim_get_current_buf()
  equal("no problems", mood(), "happy")
  report(buf, severity.WARN, severity.INFO, severity.HINT)
  equal("warnings do not count", mood(), "happy")
  report(buf, severity.WARN, severity.ERROR, severity.ERROR)
  equal("errors", mood(), "sad")
  report(buf, severity.ERROR)
  equal("one error left", mood(), "sad")
  report(buf)
  equal("the last error is fixed", mood(), "happy")
  local other = vim.api.nvim_create_buf(true, false)
  report(other, severity.ERROR)
  equal("errors in another file", mood(), "happy")
  vim.cmd.buffer(other)
  equal("in the file with errors", mood(), "sad")
  vim.cmd.buffer(buf)
  equal("back in the good file", mood(), "happy")
  report(other)

  vim.cmd("CuteheartMascot")
  equal("switched off", #hearts(), 0)
  vim.cmd("vsplit")
  equal("stays off", #hearts(), 0)
  vim.cmd("CuteheartMascot")
  equal("switched on", #hearts(), 1)
  vim.cmd("colorscheme cuteheart-cherry")
  equal("Cherry", { #hearts(), vim.wo[hearts()[1]].winblend }, { 1, heart.BLEND.cherry })
  vim.cmd("set background=light")
  equal("Kiss", { #hearts(), vim.wo[hearts()[1]].winblend }, { 1, heart.BLEND.kiss })
  equal("colors after the change", vim.api.nvim_get_hl(0, { name = "CuteheartBackgroundf58fb2" }).bg, 0xf58fb2)
  vim.o.termguicolors = false
  equal("no heart without truecolor", #hearts(), 0)
end

local report_file = vim.env.CUTEHEART_REPORT
if report_file then
  local ok, message = xpcall(test_window, debug.traceback)
  if not ok then
    table.insert(failures, message)
  end
  vim.fn.writefile({ vim.json.encode({ checks = checks, failures = failures }) }, report_file)
  vim.cmd("qall!")
  return
end

-- Contrast of the code under the heart, mixed the way 'winblend' does it
local function rgb(hex)
  return { tonumber(hex:sub(2, 3), 16), tonumber(hex:sub(4, 5), 16), tonumber(hex:sub(6, 7), 16) }
end
local function mix(under, over, blend)
  local a, b = rgb(under), rgb(over)
  for i = 1, 3 do
    a[i] = math.floor((blend * a[i] + (100 - blend) * b[i]) / 100)
  end
  return a
end
local function luminance(color)
  local sum = 0
  for i, weight in ipairs({ 0.2126, 0.7152, 0.0722 }) do
    local c = color[i] / 255
    sum = sum + weight * (c <= 0.03928 and c / 12.92 or ((c + 0.055) / 1.055) ^ 2.4)
  end
  return sum
end
local function contrast(a, b)
  local x, y = luminance(a), luminance(b)
  return (math.max(x, y) + 0.05) / (math.min(x, y) + 0.05)
end
for variant, blend in pairs(heart.BLEND) do
  local p = palette[variant]
  for place, limit in pairs({ powder = 4.5, blush = 4 }) do -- the editor and the cursor line
    local lowest, which = math.huge, ""
    for _, name in ipairs({ "text", "raspberry", "coral", "violet", "mint", "ash", "error", "warning", "info" }) do
      for pixel, color in pairs(mascot.colors) do
        checks = checks + 1
        local value = contrast(mix(p[name], color, blend), mix(p[place], color, blend))
        if value < lowest then
          lowest, which = value, name .. " on pixel " .. pixel
        end
      end
    end
    print(("%s, %s: lowest contrast %.2f:1 (%s)"):format(variant, place, lowest, which))
    if lowest < limit then
      table.insert(failures, variant .. ", " .. place .. ": text under the heart is too weak")
    end
  end
end

report_file = vim.fn.tempname()
local job = vim.fn.jobstart(
  { vim.v.progpath, "--clean", "--cmd", "set rtp^=.", "-c", "lua vim.schedule(function() dofile('tests/heart.lua') end)" },
  { pty = true, width = 160, height = 60, env = { CUTEHEART_REPORT = report_file, TERM = "xterm-256color" } }
)
vim.fn.jobwait({ job }, 20000)
vim.fn.jobstop(job)
if vim.fn.filereadable(report_file) == 1 then
  local report = vim.json.decode(vim.fn.readfile(report_file)[1])
  checks = checks + report.checks
  vim.list_extend(failures, report.failures)
  vim.fn.delete(report_file)
else
  table.insert(failures, "the window part did not finish")
end

if #failures > 0 then
  print("FAILED:\n" .. table.concat(failures, "\n"))
  os.exit(1)
end
print("OK: " .. checks .. " checks")
