-- Details of the completion menu and documentation windows that have no option
local M = {}

local function matches(line)
  local entry = require("cmp").get_active_entry()
  -- Not a documented function of nvim-cmp, so nothing depends on it but the line
  local ok, found = pcall(function() return entry:get_view_matches(line) end)
  return ok and found or {}
end

local namespace = vim.api.nvim_create_namespace("cuteheart-completion")

-- Colors a part of a line until the next redraw
local function mark(buf, row, from, to, group)
  vim.api.nvim_buf_set_extmark(buf, namespace, row, from, {
    end_col = to,
    hl_group = group,
    ephemeral = true,
    priority = 5000, -- above the colors of nvim-cmp
  })
end

-- The selected row has the color of the text and a line under the matching letters
local function draw_selected(win, buf)
  if not vim.wo[win].cursorline then
    return -- nothing is selected yet
  end
  local row = vim.api.nvim_win_get_cursor(win)[1] - 1
  local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
  mark(buf, row, 0, #line, "CuteheartSelected")
  for _, match in ipairs(matches(line:sub(2))) do -- one space of padding comes first
    mark(buf, row, match.word_match_start, math.min(match.word_match_end + 1, #line), "CuteheartUnderline")
  end
end

-- The line between the code and the text of the documentation is gray
local function draw_separators(buf, top, bottom)
  for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, top, bottom + 1, false)) do
    if line:sub(1, 3) == "─" and line:gsub("─", "") == "" then
      mark(buf, top + i - 1, 0, #line, "CuteheartFloatMuted")
    end
  end
end

function M.setup()
  vim.api.nvim_set_decoration_provider(namespace, {
    on_win = function(_, win, buf, top, bottom)
      local filetype = vim.bo[buf].filetype
      if filetype == "cmp_menu" then
        draw_selected(win, buf)
      elseif filetype == "cmp_docs" or (filetype == "markdown" and vim.bo[buf].buftype == "nofile") then
        draw_separators(buf, top, bottom)
      end
      return false
    end,
  })
end

return M
