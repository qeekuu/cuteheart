-- Chooses between Kiss (light) and Cherry (dark)
local M = {}

---@param setting string "auto", "kiss" or "cherry"
---@param hour integer 0 to 23
---@return "kiss"|"cherry"
function M.pick(setting, hour)
  if setting == "kiss" or setting == "cherry" then
    return setting
  end
  return hour >= 6 and hour < 18 and "kiss" or "cherry"
end

---@param variant "kiss"|"cherry"
function M.set(variant)
  vim.g.colors_name = nil -- otherwise changing 'background' loads the colors twice
  -- Setting it, even to the same value, also stops Neovim from following the terminal
  vim.o.background = variant == "kiss" and "light" or "dark"
  vim.cmd.colorscheme("cuteheart")
end

-- Called once at startup. The variant never changes by itself later.
function M.start()
  M.set(M.pick(require("cuteheart.config").variant, tonumber(os.date("%H"))))
end

-- For this session only
function M.toggle()
  M.set(vim.o.background == "light" and "cherry" or "kiss")
end

return M
