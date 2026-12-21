{ inputs, ... }:
{
  flake.modules.nixos.default =
    { config, lib, pkgs, ... }:
    let
      inherit (config.userOptions) username;
    in
    {
      imports = [ inputs.nixcord.nixosModules.nixcord ];

      config = lib.mkIf config.mods.apps.comms.enable {
        programs.nixcord = {
          enable = true;
          user = username;
          homeDirectory = "/home/${username}";
          discord = {
            phoenix = {
              enable = true;
              clientMod = "equicord";
              package = inputs.nixcord.packages.${pkgs.stdenv.hostPlatform.system}.discord-phoenix-stable;
            };
          };
          equibop.enable = lib.mkDefault false;
          config = {
            plugins.equicordPhoenix = {
              betterFolders = {
                enable = true;
                closeOthers = true;
                sidebar = false;
              };
              betterSessions.enable = true;
              callTimer = {
                enable = true;
                allCallTimers = true;
              };
              declutter.enable = true;
              fakeNitro.enable = true;
              gameActivityToggle.enable = true;
              gitHubRepos.enable = true;
              messageLatency.enable = true;
              moreUserTags.enable = true;
              musicControls.enable = true;
              permissionsViewer.enable = true;
              platformIndicators.enable = true;
              quoter.enable = true;
              roleColorEverywhere.enable = true;
              sendTimestamps.enable = true;
              showHiddenChannels.enable = true;
              showHiddenThings.enable = true;
              showMeYourName.enable = true;
            };
            enabledThemeLinks = [
              "https://raw.githubusercontent.com/shvedes/discord-gruvbox/refs/heads/main/gruvbox-dark.theme.css"
            ];
          };
        };
      };
    };
}
