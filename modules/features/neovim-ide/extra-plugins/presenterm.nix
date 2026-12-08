{
  inputs,
  self,
  ...
}: {
  flake-file.inputs.presenterm-nvim = {
    url = "github:Piotr1215/presenterm.nvim";
    flake = false;
  };

  perSystem = {pkgs, ...}: {
    packages.presenterm-nvim = pkgs.vimUtils.buildVimPlugin {
      pname = "presenterm.nvim";
      version = let
        d = inputs.presenterm-nvim.lastModifiedDate;
      in "0-unstable-${pkgs.lib.substring 0 4 d}-${pkgs.lib.substring 4 2 d}-${pkgs.lib.substring 6 2 d}";

      src = inputs.presenterm-nvim;
    };
  };

  flake.homeModules.neovim-ide = _: {
    programs.nixvim.imports = [
      ({
        lib,
        pkgs,
        ...
      }:
        inputs.nixvim.lib.nixvim.plugins.mkNeovimPlugin {
          name = "presenterm";
          moduleName = "presenterm";

          # presenterm.nvim is not in nixpkgs, so provide its package manually.
          package = lib.mkOption {
            type = lib.types.package;
            default = self.packages.${pkgs.stdenv.hostPlatform.system}.presenterm-nvim;
          };

          maintainers = [];

          settingsExample = {
            default_keybindings = false;
            picker.provider = "snacks";
            preview = {
              presentation_preview_sync = true;
            };
          };
        })
    ];
  };
}
