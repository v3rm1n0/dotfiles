require("vis")
require("plugins/filetype")

local lspc = require("plugins/vis-lspc")
lspc.menu_cmd = "fzf"
lspc.ls_map.nix = {
  name = "nixd",
  cmd = "nixd",
  roots = { "flake.nix", ".git" },
  settings = {
    nixd = {
      nixpkgs = { expr = "import <nixpkgs> { }" },
      formatting = { command = { "nixfmt" } },
      options = {
        nixos = {
          expr = '(builtins.getFlake "/home/v3rm1n/.dotfiles").nixosConfigurations',
        },
        home_manager = {
          expr = '(builtins.getFlake "/etc/dotfiles").nixosConfigurations.Desktop.options.home-manager.users.type.getSubOptions []',
        },
      },
    },
  },
}

require("user/keymaps")
require("user/pickers")
require("user/format")

vis.events.subscribe(vis.events.INIT, function()
  vis:command("set theme gruvbox")
end)

vis.events.subscribe(vis.events.WIN_OPEN, function()
  vis:command("set numbers")
  vis:command("set relativenumbers")
  vis:command("set cursorline")
  vis:command("set autoindent")
  vis:command("set expandtab")
  vis:command("set tabwidth 2")
end)

-- after the defaults above so .editorconfig can override tabwidth and expandtab
require("plugins/vis-editorconfig-options")
require("plugins/vis-commentary")
require("plugins/vis-autoclose")
require("plugins/vis-sneak")
require("plugins/vis-todo")
require("plugins/vis-yank-highlight")
