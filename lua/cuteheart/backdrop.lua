-- Dims the editor behind a big window
local M = {}

---@param win integer the window that stays bright
function M.open(win)
  if not vim.o.termguicolors then
    return -- it would hide the code instead of dimming it
  end

  local function layout()
    local statusline = vim.o.laststatus > 0 and 1 or 0
    return {
      relative = "editor",
      row = 0,
      col = 0,
      width = vim.o.columns,
      height = math.max(vim.o.lines - vim.o.cmdheight - statusline, 1),
    }
  end

  local buf = vim.api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  local backdrop = vim.api.nvim_open_win(buf, false, vim.tbl_extend("error", layout(), {
    style = "minimal",
    border = "none",
    focusable = false,
    zindex = (vim.api.nvim_win_get_config(win).zindex or 50) - 1,
    noautocmd = true,
  }))
  vim.wo[backdrop].winhighlight = "Normal:CuteheartBackdrop,NormalFloat:CuteheartBackdrop"
  vim.wo[backdrop].winblend = 25

  local group = vim.api.nvim_create_augroup("cuteheart-backdrop-" .. backdrop, { clear = true })
  local function close()
    pcall(vim.api.nvim_del_augroup_by_id, group)
    if vim.api.nvim_win_is_valid(backdrop) then
      vim.api.nvim_win_close(backdrop, true)
    end
  end
  vim.api.nvim_create_autocmd("WinClosed", { group = group, pattern = tostring(win), callback = close })
  -- Also when the window disappeared without that event
  vim.api.nvim_create_autocmd({ "WinEnter", "BufEnter" }, {
    group = group,
    callback = function()
      if not vim.api.nvim_win_is_valid(win) then
        close()
      end
    end,
  })
  vim.api.nvim_create_autocmd("VimResized", {
    group = group,
    callback = function()
      if vim.api.nvim_win_is_valid(backdrop) then
        vim.api.nvim_win_set_config(backdrop, layout())
      end
    end,
  })
  return backdrop
end

-- For the windows of lazy.nvim and mason.nvim. Their own ones cover the statusline.
function M.setup()
  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("cuteheart-backdrop", { clear = true }),
    pattern = { "lazy", "mason" },
    callback = function(args)
      local win = vim.fn.bufwinid(args.buf)
      if win ~= -1 and vim.api.nvim_win_get_config(win).relative ~= "" then
        M.open(win)
      end
    end,
  })
end

return M
