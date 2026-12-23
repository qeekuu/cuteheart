-- Three small hearts float up next to the cursor line after a file is saved
local M = {}

local namespace = vim.api.nvim_create_namespace("cuteheart-save-hearts")

-- { start in ms, highlight, hearts as { column, rows above the cursor line } }
M.FRAMES = {
  { 0, "CuteheartSaveHeart", { { 0, 0 } } },
  { 120, "CuteheartSaveHeart", { { 0, 0 }, { 3, 1 } } },
  { 240, "CuteheartSaveHeart", { { 0, 1 }, { 3, 2 }, { 6, 1 } } },
  { 380, "CuteheartSaveHeartFading", { { 0, 2 }, { 3, 3 }, { 6, 2 } } },
}
M.END = 500
local WIDTH, RISE = 7, 3

-- The first free column next to the lines where the hearts fly, nil without room.
-- The hearts never cover code. They may cover the end of a long error message.
local function free_column(win, buf, first, last)
  local info, view = vim.fn.getwininfo(win)[1], vim.fn.winsaveview()
  local code, all = 0, 0
  for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, first, last + 1, false)) do
    local width = vim.fn.strdisplaywidth(line) - view.leftcol
    code = math.max(code, width)
    local row = first + i - 1
    for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(buf, -1, { row, 0 }, { row, -1 }, { details = true, type = "virt_text" })) do
      if mark[4].virt_text_pos == "eol" then
        for _, chunk in ipairs(mark[4].virt_text) do
          width = width + vim.api.nvim_strwidth(chunk[1])
        end
        width = width + 1
      end
    end
    all = math.max(all, width)
  end
  local last_column = info.width - info.textoff - WIDTH - 1
  if code + 2 > last_column then
    return nil
  end
  return math.max(math.min(all + 2, last_column), 0)
end

local playing = false

---@param win integer the current window
function M.play(win)
  if playing then
    return
  end
  local buf = vim.api.nvim_win_get_buf(win)
  local row = vim.api.nvim_win_get_cursor(win)[1] - 1
  local top = math.max(vim.fn.line("w0", win) - 1, row - RISE)
  local column = free_column(win, buf, top, row)
  if not column then
    return
  end
  playing = true

  local function clear()
    if vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_clear_namespace(buf, namespace, 0, -1)
    end
  end
  local function draw(frame)
    clear()
    if not vim.api.nvim_buf_is_valid(buf) then
      return
    end
    for _, heart in ipairs(frame[3]) do
      local line = math.max(row - heart[2], top) -- not above the first line
      if line < vim.api.nvim_buf_line_count(buf) then
        vim.api.nvim_buf_set_extmark(buf, namespace, line, 0, {
          virt_text = { { require("cuteheart.icons").heart, frame[2] } },
          virt_text_win_col = column + heart[1],
          hl_mode = "combine",
        })
      end
    end
  end

  draw(M.FRAMES[1])
  for i = 2, #M.FRAMES do
    vim.defer_fn(function() draw(M.FRAMES[i]) end, M.FRAMES[i][1])
  end
  vim.defer_fn(function()
    clear()
    playing = false
  end, M.END)
end

function M.setup()
  if not require("cuteheart.config").save_hearts then
    return
  end
  vim.api.nvim_create_autocmd("BufWritePost", {
    group = vim.api.nvim_create_augroup("cuteheart-save-hearts", { clear = true }),
    callback = function(args)
      -- Later, because :wa visits every file. Only the one you look at gets hearts.
      vim.schedule(function()
        if vim.api.nvim_get_current_buf() == args.buf and vim.bo[args.buf].buftype == "" then
          M.play(vim.api.nvim_get_current_win())
        end
      end)
    end,
  })
end

return M
