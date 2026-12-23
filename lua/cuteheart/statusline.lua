-- Parts of the statusline that lualine does not have: mode hearts, the heart
-- meter, names of plugin windows, and hiding parts when there is little room.
local M = {}

local icons = require("cuteheart.icons")

local modes = {
  normal = { label = "NORMAL", icon = icons.heart },
  insert = { label = "INSERT", icon = icons.heart_plus },
  visual = { label = "VISUAL", icon = icons.heart_multiple },
  command = { label = "COMMAND", icon = icons.heart_circle },
  replace = { label = "REPLACE", icon = icons.heart_broken },
  terminal = { label = "TERMINAL", icon = icons.prompt },
}

local mode_by_letter = {
  n = "normal",
  i = "insert",
  v = "visual",
  V = "visual",
  ["\22"] = "visual", -- Ctrl+v
  s = "visual", -- select mode
  S = "visual",
  ["\19"] = "visual",
  c = "command",
  r = "command", -- "press enter" and other prompts
  R = "replace",
  t = "terminal",
  ["!"] = "terminal",
}

---@param mode string? as returned by nvim_get_mode()
---@return { label: string, icon: string }
function M.mode(mode)
  mode = mode or vim.api.nvim_get_mode().mode
  -- "nt" is normal mode in a terminal, "Rv" is still replace: the first letter decides
  return modes[mode_by_letter[mode:sub(1, 1)] or "normal"]
end

local METER_HEARTS = 8

-- Place in the file as a life bar: how many hearts are full, half full and empty
---@return integer full, integer half, integer empty
function M.hearts(line, line_count)
  local halves = math.floor(2 * METER_HEARTS * line / math.max(line_count, 1))
  local full = math.floor(halves / 2)
  local half = halves % 2
  return full, half, METER_HEARTS - full - half
end

local METER_WIDTH = 2 * METER_HEARTS + 2
local CHANGES_WIDTH = 12 -- room for something like "+12 ~3 -4"
local GAP = 8 -- empty space that stays between the left and the right side

-- What fits next to the parts that are always there. The heart meter goes
-- first, then the branch and changes, then the file type.
---@param columns integer width of the editor
---@param always integer width of the parts that are always there
---@param filetype integer width of the file type
---@param branch integer width of the branch name, 0 without a repo
function M.layout(columns, always, filetype, branch)
  local room = columns - always
  local git = branch > 0 and branch + 4 + CHANGES_WIDTH or 0
  return {
    filetype = room >= filetype,
    git = room >= filetype + git + GAP,
    meter = room >= filetype + git + GAP + METER_WIDTH,
  }
end

local function is_file()
  return vim.bo.buftype == "" or vim.bo.buftype == "acwrite"
end

local plugin_names = {
  cuteheart = "Start screen",
  NvimTree = "File tree",
  lazy = "lazy.nvim",
  mason = "mason.nvim",
  lazygit = "Lazygit",
  undotree = "Undo history",
  UndotreeDiff = "Changes",
  checkhealth = "Health",
  qf = "Quickfix",
}

-- File name, or a readable name of a plugin window
function M.name()
  local filetype = vim.bo.filetype
  if filetype == "TelescopePrompt" then
    local ok, state = pcall(require, "telescope.actions.state")
    local picker = ok and state.get_current_picker(vim.api.nvim_get_current_buf())
    return picker and picker.prompt_title or "Telescope"
  elseif filetype == "trouble" then
    local mode = (vim.w.trouble or {}).mode or "trouble"
    return mode:sub(1, 1):upper() .. mode:sub(2)
  elseif plugin_names[filetype] then
    return plugin_names[filetype]
  elseif vim.bo.buftype == "terminal" then
    return "Terminal"
  end
  local name = vim.fs.basename(vim.api.nvim_buf_get_name(0))
  return name ~= "" and name or "[No Name]"
end

local function position()
  return ("%d:%d"):format(vim.fn.line("."), vim.fn.charcol("."))
end

local function branch()
  return require("lualine.components.branch.git_branch").get_branch() or ""
end

local function current_layout()
  local width = vim.api.nvim_strwidth
  local always = width(M.mode().label) + 5 + width(M.name()) + 4 + width(position()) + 3
  local errors = #vim.diagnostic.get(0, { severity = { min = vim.diagnostic.severity.WARN } })
  if errors > 0 then
    always = always + 10
  end
  return M.layout(vim.o.columns, always, is_file() and width(vim.bo.filetype) + 4 or 0, width(branch()))
end

local function shows(part)
  return function()
    return current_layout()[part]
  end
end

local function file_shows(part)
  return function()
    return is_file() and current_layout()[part]
  end
end

local function meter(part)
  return function()
    local full, half, empty = M.hearts(vim.fn.line("."), vim.api.nvim_buf_line_count(0))
    if part == "filled" then
      return (icons.heart .. " "):rep(full) .. (icons.heart_half .. " "):rep(half)
    end
    return (icons.heart_outline .. " "):rep(empty)
  end
end

local function is_file_window(win)
  if vim.api.nvim_win_get_config(win).relative ~= "" then
    return false -- a float
  end
  local buftype = vim.bo[vim.api.nvim_win_get_buf(win)].buftype
  return buftype == "" or buftype == "acwrite" or buftype == "terminal"
end

-- Windows of plugins with a title above them. The rest of the bar takes its
-- color from the window, so these need PANEL in their 'winhighlight'.
local panels = { trouble = true, undotree = true, UndotreeDiff = true }
M.PANEL = "WinBar:CuteheartPanelTitle,WinBarNC:CuteheartPanelTitle"

local function is_panel()
  return panels[vim.bo.filetype] and vim.api.nvim_win_get_config(0).relative == ""
end

-- Name above the current window. Empty, so no bar at all, for other plugin
-- windows and when there is only one file window.
function M.window_name()
  if is_panel() then
    return M.name()
  end
  local windows = vim.tbl_filter(is_file_window, vim.api.nvim_tabpage_list_wins(0))
  if #windows < 2 or not vim.list_contains(windows, vim.api.nvim_get_current_win()) then
    return ""
  end
  return vim.bo.buftype == "terminal" and "terminal" or M.name()
end

local function window_bar(group)
  local function color()
    return is_panel() and "CuteheartPanelTitle" or group
  end
  return { lualine_c = { { M.window_name, color = color, padding = { left = 2, right = 1 } } } }
end

-- Colors are highlight groups from highlights.lua, so they follow the variant
function M.lualine()
  return {
    options = {
      theme = "cuteheart",
      globalstatus = true,
      section_separators = { left = icons.round_right, right = icons.round_left },
      component_separators = "",
    },
    sections = {
      lualine_a = {
        function()
          local mode = M.mode()
          return mode.icon .. " " .. mode.label
        end,
      },
      lualine_b = {},
      lualine_c = {
        { M.name, color = "CuteheartName" },
        {
          function() return icons.heart end, -- the file is not saved
          cond = function() return is_file() and vim.bo.modified end,
          color = "CuteheartHeart",
          padding = { right = 1 },
        },
        {
          "branch",
          icon = { icons.branch, color = "CuteheartMuted" },
          cond = shows("git"),
        },
        {
          "diff",
          source = function() -- counted by gitsigns, also before saving
            local status = vim.b.gitsigns_status_dict
            return status and { added = status.added, modified = status.changed, removed = status.removed }
          end,
          cond = file_shows("git"),
          diff_color = { added = "CuteheartAdded", modified = "CuteheartChanged", removed = "CuteheartRemoved" },
        },
        {
          "diagnostics",
          cond = is_file,
          sections = { "error", "warn" },
          symbols = { error = icons.heart_broken .. " ", warn = icons.warning .. " " },
          diagnostics_color = { error = "CuteheartRemoved", warn = "CuteheartWarning" },
        },
      },
      lualine_x = {
        { meter("filled"), cond = file_shows("meter"), color = "CuteheartHeart", padding = 0 },
        { meter("empty"), cond = file_shows("meter"), color = "CuteheartMuted", padding = { right = 1 } },
        { "filetype", cond = file_shows("filetype") },
      },
      lualine_y = {},
      lualine_z = { position },
    },
    winbar = window_bar("WinBar"),
    inactive_winbar = window_bar("WinBarNC"),
  }
end

return M
