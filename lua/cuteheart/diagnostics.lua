-- How errors, warnings and hints look in the code and in the window of `ge`
local icons = require("cuteheart.icons")
local severity = vim.diagnostic.severity
local M = {}

local symbols = {
  [severity.ERROR] = icons.heart_broken,
  [severity.WARN] = icons.warning,
  [severity.INFO] = icons.info,
  [severity.HINT] = icons.hint,
}

---@param diagnostic { severity: integer }
function M.icon(diagnostic)
  return symbols[diagnostic.severity]
end

-- "Lua Diagnostics.  undefined-field"
local function origin(diagnostic)
  local parts = { diagnostic.source, diagnostic.code and tostring(diagnostic.code) }
  return table.concat(vim.tbl_values(parts), "  ")
end

-- A red frame when the line has an error, the usual one otherwise
local function float()
  local errors = vim.diagnostic.get(0, { lnum = vim.fn.line(".") - 1, severity = severity.ERROR })
  local border
  if #errors > 0 then
    border = vim.tbl_map(function(character)
      return { character, "CuteheartErrorBorder" }
    end, { "╭", "─", "╮", "│", "╯", "─", "╰", "│" })
  end
  return {
    border = border,
    title = { { " Diagnostics ", #errors > 0 and "CuteheartErrorTitle" or "FloatTitle" } },
    header = "",
    prefix = "",
    -- The icon is a part of the text, so the next lines can start under the text
    format = function(diagnostic)
      local text = M.icon(diagnostic) .. " " .. diagnostic.message:gsub("\n", "\n  ")
      return origin(diagnostic) ~= "" and text .. "\n  " or text
    end,
    suffix = function(diagnostic)
      return origin(diagnostic), "CuteheartFloatMuted"
    end,
  }
end

vim.diagnostic.config({
  severity_sort = true, -- errors first
  underline = true,
  signs = false, -- the sign column is for the bars of gitsigns
  virtual_text = {
    spacing = 2,
    -- Only the most serious message of a line is shown, so only its icon too
    prefix = function(diagnostic, i, total)
      return i == total and M.icon(diagnostic) or ""
    end,
  },
  float = float,
})

return M
