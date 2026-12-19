{ inputs, ... }: {
  flake.modules.nixos.default =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      inherit (config.userOptions) username;
      teamspeakOverlay = final: _prev: {
        teamspeak6-client =
          final.callPackage "${inputs.nixpkgs-teamspeak}/pkgs/by-name/te/teamspeak6-client/package.nix"
            { };
      };
    in
    {

      options.mods.apps.comms.enable = lib.mkEnableOption "Enables communication module";

      config = lib.mkIf config.mods.apps.comms.enable {
        nixpkgs.overlays = [ teamspeakOverlay ];

        hjem.users.${username} = {
          packages = with pkgs; [
            gajim
            profanity
            protonmail-desktop
            inputs.sable-next.packages.${pkgs.stdenv.hostPlatform.system}.sable-desktop
            signal-desktop
            simplex-chat-desktop
            teamspeak6-client
            tutanota-desktop
            zoom-us
          ];
        };
      };
    };
}
