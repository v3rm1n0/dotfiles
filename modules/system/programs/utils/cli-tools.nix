_: {
  flake.modules.nixos.default =
    { pkgs, ... }:
    {
      environment.systemPackages = with pkgs; [
        acpi
        bat
        bat-extras.batman
        deadnix
        eza
        gh
        glow
        nixd
        nixfmt
        sops
        statix
        tirith
        unzip
        zathura
        zoxide
      ];
    };
}
