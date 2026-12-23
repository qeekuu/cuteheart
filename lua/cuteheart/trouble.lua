-- Options of trouble.nvim: the lists of problems and TODO comments
local M = {}

local files = { { "filename", format = "{file_icon} {basename} {count}" } }

M.options = {
  icons = {
    indent = { -- arrows to fold a file, no lines
      fold_open = "▾ ", fold_closed = "▸ ", top = "  ", middle = "  ", last = "  ", ws = "  ",
    },
  },
  win = {
    wo = {
      winhighlight = require("cuteheart.statusline").PANEL
        .. ",Normal:TroubleNormal,NormalNC:TroubleNormalNC,EndOfBuffer:TroubleNormal,CursorLine:CuteheartPanelSelected",
    },
  },
  formatters = {
    severity_icon = function(ctx)
      local name = vim.diagnostic.severity[ctx.item.severity]
      return {
        text = require("cuteheart.diagnostics").icon(ctx.item),
        hl = "Diagnostic" .. name:sub(1, 1) .. name:sub(2):lower(),
      }
    end,
    todo_tag = function(ctx) -- a colored label, the texts start in one column
      local tag = ctx.item.item.tag
      return {
        { text = " " .. tag .. " ", hl = "TodoBg" .. tag },
        { text = (" "):rep(6 - #tag), hl = "TroubleText" },
      }
    end,
    todo_message = function(ctx)
      return { text = ctx.item.item.message, hl = "TroubleText" }
    end,
  },
  modes = {
    diagnostics = { groups = files },
    todo = { groups = files, format = "{todo_tag} {todo_message} {pos}" },
  },
}

-- The selected row has the color of the text, only the TODO label keeps its own
function M.setup()
  require("trouble").setup(M.options)

  local namespace = vim.api.nvim_create_namespace("cuteheart-trouble")
  vim.api.nvim_set_decoration_provider(namespace, {
    on_win = function(_, win, buf)
      if vim.bo[buf].filetype ~= "trouble" then
        return false
      end
      local row = vim.api.nvim_win_get_cursor(win)[1] - 1
      local line = vim.api.nvim_buf_get_lines(buf, row, row + 1, false)[1] or ""
      local _, label = line:find("^%s+%u+  ")
      vim.api.nvim_buf_set_extmark(buf, namespace, row, label or 0, {
        end_col = #line,
        hl_group = "CuteheartSelected",
        ephemeral = true,
        priority = 5000, -- above the colors of trouble.nvim
      })
      return false
    end,
  })
end

return M
