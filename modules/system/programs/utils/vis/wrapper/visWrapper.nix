{ inputs, ... }:
{
  perSystem =
    { pkgs, lib, ... }:
    let
      fetchPlugin =
        {
          url,
          rev,
          hash,
        }:
        pkgs.fetchgit { inherit url rev hash; };

      # require('plugins/<name>') is resolved through LUA_PATH
      pluginSources = {
        vis-lspc = fetchPlugin {
          url = "https://codeberg.org/muhq/vis-lspc";
          rev = "ef5b20ca0c9ca8af72f2236c70265bd50e75980e";
          hash = "sha256-bp/i0JSEgudp8HpkyJT4h3P4RKgI3UlBRGznpvCxyd4=";
        };
        vis-autoclose = fetchPlugin {
          url = "https://codeberg.org/luxanna/vis-autoclose";
          rev = "743d494b2835d0cdd5b9a13883e2ce90002505a5";
          hash = "sha256-BlKjsp2fIyGRlXM58QXQPIegllrY8heYogF+VMjTY8k=";
        };
        # the comment table is a local without a nix entry
        vis-commentary = pkgs.applyPatches {
          src = fetchPlugin {
            url = "https://github.com/lutobler/vis-commentary";
            rev = "0e06ed8212c12c6651cb078b822390094b396f08";
            hash = "sha256-ZsbCC4O/UOpfYm2mh4VqJXIUDGwfvFMJXl9sgENWNok=";
          };
          postPatch = "substituteInPlace init.lua --replace-fail \"nim='#',\" \"nim='#', nix='#',\"";
        };
        vis-editorconfig-options = fetchPlugin {
          url = "https://github.com/milhnl/vis-editorconfig-options";
          rev = "2f34c4501da79467f5b2af24708eae35e9918b45";
          hash = "sha256-1u13Vd447JCidXlplWf7v5PxfZS7P4jqxhReX92lV2k=";
        };
        vis-sneak = fetchPlugin {
          url = "https://github.com/erf/vis-sneak";
          rev = "7f7631bafde350b0fba62795fbd55a5c4bd33639";
          hash = "sha256-WmWBlUFNE/ymTaZjsIJrbUXOEZGZW6b4ctzc/q4gzeo=";
        };
        vis-yank-highlight = fetchPlugin {
          url = "https://codefloe.com/mcepl/vis-yank-highlight";
          rev = "ea2a073dddf6541f0d2ff20e7207cd337432d3dd";
          hash = "sha256-Ltd9d7+btr+8p3pXpODS/oMmUlPZfvEPPd1QnRKiUdk=";
        };
      };

      vis-todo = fetchPlugin {
        url = "https://github.com/seifferth/vis-todo";
        rev = "f9d4f8ec48949d810e16599bbfedafbfed45194a";
        hash = "sha256-DApnl/DsZUc7j4BgG66mXCa8tq6/+u2D83YSQ+kVlCo=";
      };

      plugins = pkgs.runCommand "vis-plugins" { } ''
        mkdir -p $out/plugins
        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (name: src: "ln -s ${src} $out/plugins/${name}") pluginSources
        )}
        # vis-todo ships a bare todo.lua instead of a plugin directory
        ln -s ${vis-todo}/todo.lua $out/plugins/vis-todo.lua
      '';

      # nixpkgs wraps vis with VIS_PATH="$HOME/.config:..." but vis reads VIS_PATH as a
      # single directory, so that value would corrupt ours
      visPatched = pkgs.vis.overrideAttrs (old: {
        postInstall =
          let
            patched =
              lib.replaceStrings [ ''--prefix VIS_PATH : "\$HOME/.config:$out/share/vis"'' ] [ "" ]
                old.postInstall;
          in
          assert patched != old.postInstall;
          patched;
      });

      mkVis =
        configDir:
        inputs.wrappers.lib.wrapPackage {
          inherit pkgs;
          package = visPatched;
          runtimeInputs = [
            pkgs.fd
            pkgs.fzf
            pkgs.ripgrep
            pkgs.wl-clipboard
            pkgs.zk
            pkgs.lua-language-server
            pkgs.nixd
            pkgs.nixfmt
            pkgs.stylua
          ];
          preHook = ''
            export VIS_PATH="${configDir}"
            export LUA_PATH="${plugins}/?.lua;${plugins}/?/init.lua''${LUA_PATH:+;$LUA_PATH}"
          '';
        };
    in
    {
      packages = {
        vis = mkVis "${./config}";
        # reads the config straight from the checkout for fast edits
        visDynamic = mkVis "$HOME/dotfiles/modules/system/programs/utils/vis/wrapper/config";
      };
    };
}
