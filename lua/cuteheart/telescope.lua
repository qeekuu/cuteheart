-- Details of Telescope's look that its options do not cover
local M = {}

local titles = { "prompt_border", "results_border", "preview_border" }

-- Titles on the left, like in the other windows
local function move_titles(picker)
  for _, name in ipairs(titles) do
    local border = picker[name]
    local title = border and border._border_win_options and border._border_win_options.title
    if type(title) == "string" and title ~= "" then
      border:change_title("", "NW")
      border:change_title(title, "NW")
    end
  end
end

-- Matched letters are raspberry everywhere. In the selected row they have the
-- color of the text, so they also get a line under them.
local function underline_matches()
  local namespace = vim.api.nvim_create_namespace("cuteheart-telescope")
  local selection = vim.api.nvim_create_namespace("telescope_selection")
  local matching = vim.api.nvim_create_namespace("telescope_matching")
  vim.api.nvim_set_decoration_provider(namespace, {
    on_win = function(_, _, buf)
      if vim.bo[buf].filetype ~= "TelescopeResults" then
        return false
      end
      local selected = vim.api.nvim_buf_get_extmarks(buf, selection, 0, -1, { limit = 1 })[1]
      if not selected then
        return false
      end
      local row = selected[2]
      for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(buf, matching, { row, 0 }, { row, -1 }, { details = true })) do
        vim.api.nvim_buf_set_extmark(buf, namespace, row, mark[3], {
          end_row = mark[4].end_row,
          end_col = mark[4].end_col,
          hl_group = "CuteheartUnderline",
          ephemeral = true,
          priority = 5000, -- above the selection
        })
      end
      return false
    end,
  })
end

function M.setup()
  local group = vim.api.nvim_create_augroup("cuteheart-telescope", { clear = true })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "TelescopePrompt",
    callback = function(args)
      local win = vim.fn.bufwinid(args.buf)
      if win ~= -1 then
        require("cuteheart.backdrop").open(win)
      end
      vim.schedule(function() -- Telescope registers the picker a moment later
        local picker = require("telescope.actions.state").get_current_picker(args.buf)
        if picker then
          move_titles(picker)
        end
      end)
    end,
  })
  vim.api.nvim_create_autocmd("User", {
    group = group,
    pattern = "TelescopePreviewerLoaded",
    callback = function()
      vim.wo.number = true
    end,
  })
  underline_matches()
end

return M
