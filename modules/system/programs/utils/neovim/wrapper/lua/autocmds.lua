require "nvchad.autocmds"
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight when yanking (copying) text",
  group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
  callback = function ()
    vim.hl.on_yank()
  end
})

local cfgdir = vim.uv.fs_realpath(require("nix-info").settings.config_directory)
if cfgdir then
  vim.api.nvim_create_autocmd("BufWritePost", {
    desc = "Reload NvChad config on save",
    group = vim.api.nvim_create_augroup("ReloadConfig", { clear = true }),
    pattern = cfgdir .. "/lua/*.lua",
    callback = function(opts)
      local file = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(opts.buf))
      local module = file:sub(#cfgdir + 6, -5):gsub("/", "."):gsub("%.init$", "")
      require("nvchad.utils").reload(module)

      if module == "options" or module == "mappings" then
        require(module)
      end
    end,
  })
end
