-- The big faint heart behind the code. It is a floating window that holds only
-- background colors, made almost invisible with 'winblend'.
local M = {}

local config = require("cuteheart.config")
local mascot = require("cuteheart.mascot")
local namespace = vim.api.nvim_create_namespace("cuteheart-heart")

M.BLEND = { kiss = 92, cherry = 84 } -- a lower number is a stronger heart and weaker text
M.MIN_WIDTH, M.MIN_HEIGHT = 70, 24 -- of the code window

local enabled = false
local host -- the code window with the heart
local heart = {} -- { buf, win, drawn, mood }

local function is_code(win)
  if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_config(win).relative ~= "" then
    return false
  end
  local buf = vim.api.nvim_win_get_buf(win)
  local buftype = vim.bo[buf].buftype
  return (buftype == "" or buftype == "acwrite") and vim.bo[buf].filetype ~= "cuteheart" and not vim.wo[win].diff
end

-- The current code window. The heart also stays there while a plugin has the focus.
local function find_host()
  local current = vim.api.nvim_get_current_win()
  if is_code(current) then
    return current
  end
  local here = host and is_code(host) and vim.api.nvim_win_get_tabpage(host) == vim.api.nvim_get_current_tabpage()
  return here and host or nil
end

---@return integer rows for the code, without the bar with the file name
local function code_height(win)
  return vim.api.nvim_win_get_height(win) - vim.fn.getwininfo(win)[1].winbar
end

-- Sad as long as there is an error, warnings do not count. While you type, the heart
-- can only cheer up: unfinished code is full of errors, so they wait for Normal mode.
local function find_mood()
  local errors = vim.diagnostic.count(vim.api.nvim_win_get_buf(host), { severity = vim.diagnostic.severity.ERROR })
  local sad = config.moods and next(errors) ~= nil
  local typing = vim.api.nvim_get_mode().mode:sub(1, 1) == "i"
  return sad and (heart.mood == "sad" or not typing) and "sad" or "happy"
end

local function close()
  if heart.win and vim.api.nvim_win_is_valid(heart.win) then
    vim.api.nvim_win_close(heart.win, true)
  end
  heart.win = nil
end

local function draw(rows, name)
  if not (heart.buf and vim.api.nvim_buf_is_valid(heart.buf)) then
    heart.buf = vim.api.nvim_create_buf(false, true)
    heart.drawn = nil
  end
  if heart.drawn == name then
    return
  end
  heart.drawn = name
  local lines = {}
  for y = 1, #rows do
    lines[y] = (" "):rep(2 * #rows[y])
  end
  vim.api.nvim_buf_clear_namespace(heart.buf, namespace, 0, -1)
  vim.api.nvim_buf_set_lines(heart.buf, 0, -1, false, lines)
  for y, runs in ipairs(mascot.backgrounds(rows, mascot.colors)) do
    for _, run in ipairs(runs) do
      vim.api.nvim_buf_set_extmark(heart.buf, namespace, y - 1, run[1], { end_col = run[2], hl_group = run[3] })
    end
  end
end

local function update()
  host = enabled and vim.o.termguicolors and find_host() or nil
  local height = host and code_height(host) or 0
  if not host or height < M.MIN_HEIGHT or vim.api.nvim_win_get_width(host) < M.MIN_WIDTH then
    close()
    return
  end

  local hat = require("cuteheart.start").scene(os.date("*t") --[[@as osdate]], config.holidays).hat
  hat = hat and height >= #mascot.sprites.happy + mascot.HAT_ABOVE
  heart.mood = find_mood()
  local rows = mascot.heart(heart.mood, hat)
  draw(rows, heart.mood .. (hat and " with a hat" or ""))

  -- Halfway down, and right of the middle, where the lines of code are usually over.
  -- Counted from the bottom, because the bar with the file name is at the top.
  local width = 2 * #rows[1]
  local layout = {
    relative = "win",
    win = host,
    anchor = "SE",
    row = vim.api.nvim_win_get_height(host) - math.floor((height - #rows) / 2),
    col = vim.api.nvim_win_get_width(host) - math.floor((vim.api.nvim_win_get_width(host) - width) / 4),
    width = width,
    height = #rows,
    style = "minimal",
    border = "none",
    focusable = false,
    mouse = false,
    zindex = 1,
  }
  if heart.win and vim.api.nvim_win_is_valid(heart.win) then
    if vim.api.nvim_win_get_tabpage(heart.win) == vim.api.nvim_get_current_tabpage() then
      vim.api.nvim_win_set_config(heart.win, layout)
    else
      close() -- a window cannot move to another tab page
    end
  end
  if not (heart.win and vim.api.nvim_win_is_valid(heart.win)) then
    layout.noautocmd = true
    heart.win = vim.api.nvim_open_win(heart.buf, false, layout)
    vim.wo[heart.win].winhighlight = "Normal:Normal,NormalFloat:Normal"
  end
  vim.wo[heart.win].winblend = M.BLEND[require("cuteheart.highlights").variant()]
end

-- Many events come at once, one update after all of them is enough
local waiting = false
local function request()
  if waiting then
    return
  end
  waiting = true
  vim.schedule(function()
    waiting = false
    if vim.fn.getcmdwintype() == "" then -- no windows can open there
      update()
    end
  end)
end

function M.toggle()
  enabled = not enabled
  request()
end

function M.setup()
  enabled = config.heart_behind_code
  local group = vim.api.nvim_create_augroup("cuteheart-heart", { clear = true })
  vim.api.nvim_create_autocmd(
    { "VimEnter", "WinEnter", "WinClosed", "WinResized", "VimResized", "TabEnter", "BufWinEnter", "FileType", "TermOpen", "CmdwinLeave" },
    { group = group, callback = request }
  )
  vim.api.nvim_create_autocmd({ "DiagnosticChanged", "InsertLeave" }, {
    group = group,
    callback = function()
      if heart.win and host and vim.api.nvim_win_is_valid(host) and find_mood() ~= heart.mood then
        request()
      end
    end,
  })
  vim.api.nvim_create_autocmd("OptionSet", { group = group, pattern = { "diff", "winbar", "termguicolors" }, callback = request })
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = group,
    callback = function()
      heart.drawn = nil -- the colors are gone, draw again
      request()
    end,
  })
  vim.api.nvim_create_user_command("CuteheartMascot", M.toggle, { desc = "Show or hide the heart behind the code" })
end

return M
