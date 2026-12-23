-- Gives lazygit the colors of the current variant and dims the editor behind it
local M = {}

local root = vim.fs.dirname(vim.fs.dirname(vim.fs.dirname(debug.getinfo(1, "S").source:sub(2))))

-- Your own config files, the ones lazygit would read by itself
local function own_files()
  if vim.env.LG_CONFIG_FILE and vim.env.LG_CONFIG_FILE ~= "" then
    return vim.split(vim.env.LG_CONFIG_FILE, ",", { trimempty = true })
  end
  local home = vim.uv.os_homedir()
  local mac = vim.fn.has("mac") == 1 and home .. "/Library/Application Support"
  local folder = vim.env.CONFIG_DIR or (vim.env.XDG_CONFIG_HOME or mac or home .. "/.config") .. "/lazygit"
  return { folder .. "/config.yml" }
end

-- Your config goes first, the theme after it only changes the look
---@param variant "kiss"|"cherry"
---@return string[] only files that exist, lazygit.nvim needs that
function M.files(variant)
  local files = own_files()
  table.insert(files, ("%s/themes/lazygit-%s.yml"):format(root, variant))
  return vim.tbl_filter(function(file)
    return vim.uv.fs_stat(file) ~= nil
  end, files)
end

local function use_theme()
  vim.g.lazygit_config_file_path = M.files(require("cuteheart.highlights").variant())
end

-- lazygit.nvim centers its window over the statusline, this one ends above it
local function fit(win)
  if not vim.api.nvim_win_is_valid(win) then
    return
  end
  local config = vim.api.nvim_win_get_config(win)
  local statusline = vim.o.laststatus > 0 and 1 or 0
  config.row = 1
  config.height = math.max(vim.o.lines - vim.o.cmdheight - statusline - 4, 1) -- the frame and a line around it
  vim.api.nvim_win_set_config(win, config)
end

function M.setup()
  vim.g.lazygit_use_custom_config_file_path = 1
  use_theme()

  local group = vim.api.nvim_create_augroup("cuteheart-lazygit", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = use_theme })
  vim.api.nvim_create_autocmd("FileType", {
    group = group,
    pattern = "lazygit",
    callback = function()
      local win = vim.api.nvim_get_current_win()
      fit(win)
      require("cuteheart.backdrop").open(win)
      local resized
      resized = vim.api.nvim_create_autocmd("VimResized", {
        group = group,
        callback = function()
          if not vim.api.nvim_win_is_valid(win) then
            vim.api.nvim_del_autocmd(resized)
            return
          end
          vim.defer_fn(function() -- the plugin moves its window after 20 ms
            fit(win)
          end, 40)
        end,
      })
    end,
  })
end

return M
