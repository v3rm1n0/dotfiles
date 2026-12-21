
vim.g.base46_cache = vim.fn.stdpath "data" .. "/base46/"
vim.g.mapleader = " "

-- nvchad.au registers its reload autocmd from a glob over stdpath("config"), which is empty
-- with the wrapper; nvim >= 0.13 rejects an empty pattern list. autocmds.lua has a replacement.
package.preload["nvchad.au"] = function()
  local create = vim.api.nvim_create_autocmd
  vim.api.nvim_create_autocmd = function(event, opts)
    if type(opts.pattern) == "table" and #opts.pattern == 0 then
      return -1
    end
    return create(event, opts)
  end

  local file = vim.api.nvim_get_runtime_file("lua/nvchad/au.lua", false)[1]
  local ok, err = pcall(dofile, file)
  vim.api.nvim_create_autocmd = create
  assert(ok, err)
  return true
end

-- bootstrap lazy and all plugins
local lazypath = vim.fn.stdpath "data" .. "/lazy/lazy.nvim"

if not vim.uv.fs_stat(lazypath) then
  local repo = "https://github.com/folke/lazy.nvim.git"
  vim.fn.system { "git", "clone", "--filter=blob:none", repo, "--branch=stable", lazypath }
end

vim.opt.rtp:prepend(lazypath)

local lazy_config = require "configs.lazy"

-- load plugins
require("lazy").setup({
  {
    "NvChad/NvChad",
    lazy = false,
    branch = "v2.5",
    import = "nvchad.plugins",
  },

  { import = "plugins" },
}, lazy_config)

-- load theme
dofile(vim.g.base46_cache .. "defaults")
dofile(vim.g.base46_cache .. "statusline")

require "options"
require "autocmds"

vim.schedule(function()
  require "mappings"
end)
