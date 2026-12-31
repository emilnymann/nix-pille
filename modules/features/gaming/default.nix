{
  self,
  ...
}: {
  perSystem = {pkgs, ...}: {
    packages = pkgs.lib.optionalAttrs (pkgs.stdenv.hostPlatform.system == "x86_64-linux") {
      wiiudownloader = pkgs.callPackage ../../../pkgs/wiiudownloader.nix {};
    };
  };

  flake.nixosModules.gaming = {
    pkgs,
    lib,
    ...
  }: {
    programs = {
      steam = {
        enable = true;
        extraCompatPackages = with pkgs; [
          proton-ge-bin
        ];
      };

      gamemode.enable = true;
    };

    hardware.xone.enable = true;

    hardware.xpadneo = {
      enable = true;
      settings = {
        disable_deadzones = 1;
        disable_shift_mode = 1;
      };
    };

    environment.systemPackages =
      [
        pkgs.bottles
        pkgs.cemu
      ]
      ++ lib.optionals (pkgs.stdenv.hostPlatform.system == "x86_64-linux") [
        self.packages.${pkgs.stdenv.hostPlatform.system}.wiiudownloader
      ];
  };
}
