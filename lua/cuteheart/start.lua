-- The screen that Neovim shows when it starts without a file
local M = {}

local config = require("cuteheart.config")
local namespace = vim.api.nvim_create_namespace("cuteheart-start")

local function telescope(picker)
  return function() require("telescope.builtin")[picker]() end
end

local menu = {
  { "Find file", "f", telescope("find_files") },
  { "Search in files", "g", telescope("live_grep") },
  { "Recent files", "r", telescope("oldfiles") },
  { "New file", "n", function() vim.cmd.enew() end },
  { "Config", "c", function()
    vim.cmd.edit(vim.fn.fnameescape(vim.fs.joinpath(vim.fn.stdpath("config"), "lua/cuteheart/config.lua")))
  end },
  { "Quit", "q", function() vim.cmd("confirm qall") end },
}

-- How the screen looks at this time
---@param date { month: integer, day: integer, hour: integer } as from os.date("*t")
---@param holidays boolean the option from config.lua
function M.scene(date, holidays)
  local hour = date.hour
  local holiday = holidays
    and ((date.month == 12 and date.day >= 6) or (date.month == 1 and date.day <= 6))
  if hour >= 23 or hour < 6 then
    return { mood = "asleep", hat = holiday, season = "night", greeting = "It's late. Save and get some sleep." }
  elseif holiday then
    return { mood = "happy", hat = true, season = "holiday", greeting = "Happy holidays" }
  end
  local greeting = hour >= 18 and "Good evening" or hour >= 12 and "Good afternoon" or "Good morning"
  return { mood = "happy", hat = false, greeting = greeting }
end

local HEART_WIDTH, LOGO_WIDTH = 32, 35
local width_of = vim.api.nvim_strwidth

-- Splits a note into at most three lines
local function wrap(text, width)
  local lines = { "" }
  for word in text:gmatch("%S+") do
    local line = lines[#lines]
    if line == "" then
      lines[#lines] = word
    elseif width_of(line .. " " .. word) <= width then
      lines[#lines] = line .. " " .. word
    else
      table.insert(lines, word)
    end
  end
  local cut = #lines > 3
  lines = vim.list_slice(lines, 1, 3)
  for i, line in ipairs(lines) do
    if width_of(line) > width or (cut and i == 3) then
      while width_of(line) > width - 1 do
        line = vim.fn.strcharpart(line, 0, vim.fn.strchars(line) - 1)
      end
      lines[i] = line .. "…"
    end
  end
  return lines
end

-- A page collects pieces of text as { column, text, highlight } for each row
local function new_page()
  local page = { rows = {} }
  function page.put(row, column, text, group)
    page.rows[row] = page.rows[row] or {}
    table.insert(page.rows[row], { column, text, group })
  end
  function page.pixels(row, column, lines)
    for i, line in ipairs(lines) do
      for _, piece in ipairs(line) do
        page.put(row + i - 1, column + piece[1], piece[2], piece[3])
      end
    end
  end
  return page
end

local function put_logo(page, row, column)
  local mascot = require("cuteheart.mascot")
  local p = require("cuteheart.palette")[require("cuteheart.highlights").variant()]
  page.pixels(row, column, mascot.half_blocks(mascot.sprites.logo, { B = p.raspberry }))
end

local function put_menu(page, row, column, width, selected)
  page.menu_row, page.menu_column = row, column + 2
  for i, item in ipairs(menu) do
    local label, key = item[1], item[2]
    local on = i == selected
    local text = "  " .. label .. (" "):rep(width - 5 - #label)
    page.put(row + i - 1, column, text, on and "CuteheartStartSelected" or "CuteheartStartText")
    page.put(row + i - 1, column + width - 3, key, on and "CuteheartStartSelectedKey" or "CuteheartStartKey")
    if on then
      page.put(row + i - 1, column + width - 2, "  ", "CuteheartStartSelected")
    end
  end
end

local function put_frame(page, row, column, width, height)
  local line = ("─"):rep(width - 2)
  page.put(row, column, "╭" .. line .. "╮", "CuteheartStartFrame")
  for i = 1, height - 2 do
    page.put(row + i, column, "│", "CuteheartStartFrame")
    page.put(row + i, column + width - 1, "│", "CuteheartStartFrame")
  end
  page.put(row + height - 1, column, "╰" .. line .. "╯", "CuteheartStartFrame")
end

local function put_note(page, row, column, lines)
  page.put(row, column, "Today's note", "CuteheartStartMuted")
  for i, line in ipairs(lines) do
    page.put(row + i, column, line, "CuteheartStartNote")
  end
end

local function put_footer(page, row, width, footer)
  page.put(row, math.max(math.floor((width - width_of(footer)) / 2), 0), footer, "CuteheartStartMuted")
end

-- Heart on the left, the rest on the right
local function wide_page(state, width, height)
  local page = new_page()
  local mascot = require("cuteheart.mascot")
  local scene = state.scene
  local gap = math.min(10, width - HEART_WIDTH - 42)
  local total = HEART_WIDTH + gap + 42
  local left = math.floor((width - total) / 2)
  local right = left + HEART_WIDTH + gap
  local note = wrap(state.note, total - 6)

  -- 14 rows for the heart with a hat, then the frame and the footer
  local frame = #note + 3
  local spare = height - 14 - frame - 1
  local above_footer = spare >= 5 and 2 or 1
  local above_frame = math.max(math.min(spare - above_footer, 3), 1)
  local top = math.max(math.ceil((spare - above_footer - above_frame) / 2), 0)

  local pixels = mascot.heart(scene.mood, scene.hat)
  page.pixels(top + (scene.hat and 0 or 3), left, mascot.half_blocks(pixels, mascot.colors))
  if scene.mood == "asleep" then
    page.put(top + 3, left + HEART_WIDTH, "z", "CuteheartStartMuted")
    page.put(top + 2, left + HEART_WIDTH + 2, "z", "CuteheartStartMuted")
    page.put(top, left + HEART_WIDTH + 4, "Z", "CuteheartStartMuted")
  end

  put_logo(page, top + 2, right + 2)
  page.put(top + 6, right + 2, scene.greeting, "CuteheartStartMuted")
  put_menu(page, top + 8, right, 42, state.selected)

  local row = top + 14 + above_frame
  put_frame(page, row, left, total, frame)
  put_note(page, row + 1, left + 3, note)
  local round_left, round_right = vim.fn.nr2char(0xE0B6), vim.fn.nr2char(0xE0B4)
  page.put(row + 1, left + total - 14, round_left, "CuteheartStartFrame")
  page.put(row + 1, left + total - 13, "l next", "CuteheartStartButton")
  page.put(row + 1, left + total - 7, round_right, "CuteheartStartFrame")
  put_footer(page, row + frame + above_footer, width, state.footer)
  return page
end

-- Without the heart. What does not fit is left out, the menu always stays.
local function narrow_page(state, width, height)
  local page = new_page()
  local menu_width, frame_width = math.max(math.min(40, width), 22), math.min(52, width)
  local note = wrap(state.note, math.max(frame_width - 6, 1))
  local frame = #note + 4
  local parts
  for _, try in ipairs({
    { logo = true, note = true, footer = true, gap = 2 },
    { logo = true, note = true, footer = true, gap = 1 },
    { logo = true, note = true, gap = 1 },
    { logo = true, gap = 1 },
    { gap = 1 },
  }) do
    try.height = #menu
      + (try.logo and 6 or 0)
      + (try.note and try.gap + frame or 0)
      + (try.footer and try.gap + 1 or 0)
    parts = try
    if try.height <= height and (width >= LOGO_WIDTH or not try.logo) then
      break
    end
  end

  local row = math.max(math.min(1, height - parts.height), 0)
  if parts.logo then
    local column = math.floor((width - LOGO_WIDTH) / 2)
    put_logo(page, row, column)
    page.put(row + 4, column, state.scene.greeting, "CuteheartStartMuted")
    row = row + 6
  end
  put_menu(page, row, math.max(math.floor((width - menu_width) / 2), 0), menu_width, state.selected)
  row = row + #menu
  if parts.note then
    row = row + parts.gap
    local left = math.floor((width - frame_width) / 2)
    put_frame(page, row, left, frame_width, frame)
    put_note(page, row + 1, left + 3, note)
    page.put(row + #note + 2, left + 3, "l next", "CuteheartStartKey")
    row = row + frame
  end
  if parts.footer then
    put_footer(page, row + parts.gap, width, state.footer)
  end
  return page
end

function M.page(state, width, height)
  if width >= 80 and height >= 23 then -- 23 rows and the command line
    return wide_page(state, width, height)
  end
  return narrow_page(state, width, height)
end

local function footer()
  local ok, lazy = pcall(require, "lazy")
  if not ok then
    return ""
  end
  local stats = lazy.stats()
  local text = ("%d plugins"):format(stats.count)
  if stats.startuptime > 0 then -- known a moment after the first drawing
    text = text .. (", ready in %.0f ms"):format(stats.startuptime)
  end
  return text
end

local function draw(state)
  local win = vim.fn.bufwinid(state.buf)
  if win == -1 then
    return
  end
  state.footer = footer()
  local page = M.page(state, vim.api.nvim_win_get_width(win), vim.api.nvim_win_get_height(win))
  state.menu_row, state.menu_column = page.menu_row, page.menu_column

  local lines, marks = {}, {}
  for row = 0, vim.tbl_count(page.rows) > 0 and vim.fn.max(vim.tbl_keys(page.rows)) or 0 do
    local pieces = page.rows[row] or {}
    table.sort(pieces, function(a, b) return a[1] < b[1] end)
    local line, column = "", 0
    for _, piece in ipairs(pieces) do
      line = line .. (" "):rep(piece[1] - column)
      table.insert(marks, { row, #line, #line + #piece[2], piece[3] })
      line = line .. piece[2]
      column = math.max(piece[1], column) + width_of(piece[2])
    end
    table.insert(lines, line)
  end

  vim.bo[state.buf].modifiable = true
  vim.api.nvim_buf_set_lines(state.buf, 0, -1, false, lines)
  vim.bo[state.buf].modifiable = false
  vim.bo[state.buf].modified = false
  vim.api.nvim_buf_clear_namespace(state.buf, namespace, 0, -1)
  for _, mark in ipairs(marks) do
    vim.api.nvim_buf_set_extmark(state.buf, namespace, mark[1], mark[2], { end_col = mark[3], hl_group = mark[4] })
  end
  vim.api.nvim_win_set_cursor(win, { state.menu_row + state.selected, state.menu_column })
  vim.api.nvim_win_call(win, function() vim.fn.winrestview({ topline = 1, leftcol = 0 }) end)
end

-- No statusline and no cursor position while the start screen is the only window
local function update_statusline(state)
  local windows = vim.tbl_filter(function(win)
    return vim.api.nvim_win_get_config(win).relative == ""
  end, vim.api.nvim_tabpage_list_wins(0))
  local alone = #windows == 1 and vim.api.nvim_win_get_buf(windows[1]) == state.buf
  local wanted = alone and 0 or state.laststatus
  if vim.o.laststatus ~= wanted then
    vim.o.laststatus = wanted
  end
  vim.o.ruler = not alone and state.ruler
end

local function set_keymaps(state)
  local function map(key, action, desc)
    vim.keymap.set("n", key, action, { buffer = state.buf, nowait = true, silent = true, desc = desc })
  end
  for _, item in ipairs(menu) do
    map(item[2], item[3], item[1])
  end
  map("<CR>", function() menu[state.selected][3]() end, "Open the selected item")
  map("l", function()
    state.note = require("cuteheart.notes").next(state.scene.season)
    draw(state)
  end, "Next note")
end

---@param win integer window with an empty buffer, which the start screen replaces
function M.open(win)
  local scene = M.scene(os.date("*t") --[[@as osdate]], config.holidays)
  local state = {
    buf = vim.api.nvim_create_buf(false, true),
    scene = scene,
    note = require("cuteheart.notes").next(scene.season),
    selected = 1,
    laststatus = vim.o.laststatus,
    ruler = vim.o.ruler,
  }
  local empty = vim.api.nvim_win_get_buf(win)
  vim.api.nvim_win_set_buf(win, state.buf)
  vim.api.nvim_buf_delete(empty, {})
  vim.bo[state.buf].bufhidden = "wipe"
  vim.bo[state.buf].filetype = "cuteheart"
  for option, value in pairs({
    number = false, relativenumber = false, cursorline = false, wrap = false, list = false,
    spell = false, signcolumn = "no", foldcolumn = "0", colorcolumn = "", statuscolumn = "",
    fillchars = vim.o.fillchars .. ",eob: ", scrolloff = 0, sidescrolloff = 0,
  }) do
    vim.wo[win][0][option] = value -- only for this buffer in this window
  end
  set_keymaps(state)

  local group = vim.api.nvim_create_augroup("cuteheart-start", { clear = true })
  local function on(events, callback, options)
    vim.api.nvim_create_autocmd(events, vim.tbl_extend("force", { group = group, callback = callback }, options or {}))
  end
  local function refresh()
    if vim.api.nvim_buf_is_valid(state.buf) then
      update_statusline(state)
      draw(state)
    end
  end

  -- The selected row replaces the cursor
  local guicursor = vim.o.guicursor
  local function hide_cursor()
    vim.o.guicursor = guicursor .. ",n:block-CuteheartStartCursor"
  end
  local function show_cursor()
    vim.o.guicursor = guicursor
  end

  on("BufEnter", hide_cursor, { buffer = state.buf })
  on("BufLeave", show_cursor, { buffer = state.buf })
  on("CursorMoved", function()
    local row = vim.api.nvim_win_get_cursor(0)[1] - state.menu_row
    state.selected = math.min(math.max(row, 1), #menu)
    draw(state)
  end, { buffer = state.buf })
  on({ "VimResized", "WinResized", "WinEnter", "TabEnter" }, refresh)
  on("ColorScheme", vim.schedule_wrap(refresh)) -- after lualine, which shows its line again
  on("User", refresh, { pattern = "LazyVimStarted" })
  on("BufWipeout", function()
    vim.api.nvim_del_augroup_by_id(group)
    show_cursor()
    vim.o.laststatus = state.laststatus
    vim.o.ruler = state.ruler
  end, { buffer = state.buf })

  if vim.api.nvim_get_current_win() == win then
    hide_cursor()
  end
  refresh()
end

-- The first window, if there is nothing in it yet
local function empty_window()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.api.nvim_win_get_config(win).relative == "" then
      local buf = vim.api.nvim_win_get_buf(win)
      local empty = vim.api.nvim_buf_get_name(buf) == ""
        and vim.bo[buf].buftype == ""
        and not vim.bo[buf].modified
        and vim.api.nvim_buf_line_count(buf) == 1
        and vim.api.nvim_buf_get_lines(buf, 0, 1, false)[1] == ""
      return empty and win or nil
    end
  end
end

function M.setup()
  if not config.start_screen then
    return
  end
  local group = vim.api.nvim_create_augroup("cuteheart-start-setup", { clear = true })
  local stdin = false
  vim.api.nvim_create_autocmd("StdinReadPre", { group = group, callback = function() stdin = true end })
  vim.api.nvim_create_autocmd("VimEnter", {
    group = group,
    once = true,
    callback = function()
      local win = empty_window()
      if win and not stdin and vim.fn.argc() == 0 and #vim.api.nvim_list_uis() > 0 then
        M.open(win)
      end
    end,
  })
end

return M
