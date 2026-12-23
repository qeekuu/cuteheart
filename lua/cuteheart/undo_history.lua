-- Hearts and colors for undotree, which has no options for them. The text of
-- its window stays the same, only the look on the screen changes.
local M = {}

local icons = require("cuteheart.icons")
local namespace = vim.api.nvim_create_namespace("cuteheart-undo-history")

local graph = { ["|"] = "│", ["/"] = "╱", ["\\"] = "╲" }

-- What to draw over a line such as "| *    >12< s (2 minutes ago)"
---@param line string
---@return { [1]: integer, [2]: string, [3]: string }[] list of { column, text, highlight }
function M.overlay(line)
  local pieces = {}
  local number = line:find("[>%d]")
  local current = line:find(">%d+<") ~= nil
  local saved = line:find("%d<? s %(") ~= nil
  for column = 1, (number or #line + 1) - 1 do
    local character = line:sub(column, column)
    if character == "*" then
      local heart = current or saved
      table.insert(pieces, {
        column - 1,
        heart and icons.heart or "•",
        heart and "CuteheartUndoHeart" or "UndotreeBranch",
      })
    elseif graph[character] then
      table.insert(pieces, { column - 1, graph[character], "UndotreeBranch" })
    end
  end
  if current then -- the heart and the bold number say it better than > and <
    table.insert(pieces, { line:find(">") - 1, " ", "UndotreeSeq" })
    table.insert(pieces, { line:find("<") - 1, " ", "UndotreeSeq" })
  end
  return pieces
end

local function draw(win, buf, top, bottom)
  local selected = vim.api.nvim_win_get_cursor(win)[1] - 1
  for i, line in ipairs(vim.api.nvim_buf_get_lines(buf, top, bottom + 1, false)) do
    local row = top + i - 1
    -- Colors the part of the line between the two () of the pattern
    local function color(pattern, group)
      local from, to = line:match(pattern)
      if from then
        vim.api.nvim_buf_set_extmark(buf, namespace, row, from - 1, { end_col = to - 1, hl_group = group, ephemeral = true })
      end
    end
    color("()%d+()", line:find(">%d") and "UndotreeCurrent" or "UndotreeSeq")
    color("%d<? ()s() %(", "UndotreeSaved")
    color("()%(.*%)()", row == selected and "CuteheartSelected" or "UndotreeTimeStamp")
    for _, piece in ipairs(M.overlay(line)) do
      vim.api.nvim_buf_set_extmark(buf, namespace, row, piece[1], {
        virt_text = { { piece[2], piece[3] } },
        virt_text_pos = "overlay",
        hl_mode = "combine", -- keep the background of the selected row
        ephemeral = true,
      })
    end
  end
end

function M.setup()
  vim.api.nvim_set_decoration_provider(namespace, {
    on_win = function(_, win, buf, top, bottom)
      if vim.bo[buf].filetype == "undotree" then
        draw(win, buf, top, bottom)
      end
      return false
    end,
  })

  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("cuteheart-undo-history", { clear = true }),
    pattern = { "undotree", "UndotreeDiff" },
    callback = function(args)
      vim.schedule(function() -- the window opens after this event
        local win = vim.fn.bufwinid(args.buf)
        if win ~= -1 then
          vim.wo[win][0].winhighlight = require("cuteheart.statusline").PANEL .. ",Normal:NormalFloat,CursorLine:CuteheartPanelSelected"
        end
      end)
    end,
  })
end

return M
