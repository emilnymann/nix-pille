_: {
  flake.nixosModules.file-browser-gui = _: {
    services.gvfs.enable = true;
  };

  flake.homeModules.file-browser-gui = {
    pkgs,
    lib,
    config,
    ...
  }: let
    withHyprland = config.wayland.windowManager.hyprland.enable;
  in
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      home.packages = [
        pkgs.nautilus
      ];

      wayland.windowManager.hyprland.settings = lib.mkIf withHyprland {
        filemanager = {
          _var = lib.getExe pkgs.nautilus;
        };
      };

      xdg = {
        mimeApps = lib.mkIf config.xdg.enable {
          enable = true;
          defaultApplications = {
            "inode/directory" = ["org.gnome.Nautilus.desktop"];
          };
        };

        portal = lib.mkIf withHyprland {
          extraPortals = [
            pkgs.xdg-desktop-portal-gtk
          ];
          config.hyprland."org.freedesktop.impl.portal.FileChooser" = ["gtk"];
        };
      };
    };
}
