-- Downloads lazy.nvim, the plugin manager, when Neovim starts for the first time
local path = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"

local function git(...)
  local ok, result = pcall(function(...)
    return vim.system({ "git", ... }, { text = true }):wait()
  end, ...)
  if not ok then
    return false, "Is git installed?"
  end
  return result.code == 0, vim.trim(result.stderr or "")
end

-- The version from lazy-lock.json. A newer one would change that file right away.
local function locked_commit()
  local file = vim.fs.joinpath(vim.fn.stdpath("config"), "lazy-lock.json")
  local ok, lock = pcall(function()
    return vim.json.decode(table.concat(vim.fn.readfile(file), "\n"))
  end)
  return ok and lock["lazy.nvim"] and lock["lazy.nvim"].commit or nil
end

---@return boolean ready false when the download failed
return function()
  if not vim.uv.fs_stat(path) then
    local ok, message = git("clone", "--filter=blob:none", "--branch=stable", "https://github.com/folke/lazy.nvim.git", path)
    if not ok then
      vim.fn.delete(path, "rf") -- an unfinished download would stop the next try
      vim.notify("cuteheart could not download its plugins. Start Neovim again to retry.\n" .. message, vim.log.levels.ERROR)
      return false
    end
    local commit = locked_commit()
    if commit then
      git("-C", path, "checkout", "--quiet", commit)
    end
  end
  vim.opt.rtp:prepend(path)
  return true
end
