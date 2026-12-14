{ inputs, ... }:
{
  flake.modules.nixos.default =
    { config, lib, ... }:
    let
      cfg = config.mods.security.sops;
    in
    {
      imports = [ inputs.sops-nix.nixosModules.sops ];

      options.mods.security.sops = {
        enable = lib.mkEnableOption "sops-nix secret management";
      };

      config = lib.mkIf cfg.enable {
        sops.age.sshKeyPaths = [ "/etc/ssh/ssh_host_ed25519_key" ];
      };
    };
}
