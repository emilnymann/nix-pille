_: {
  flake.homeModules.file-browser-tui = {
    pkgs,
    lib,
    config,
    ...
  }: let
    withHyprland = config.wayland.windowManager.hyprland.enable;
    term = {inherit (config.features.terminal-emulator) bin titleFlag execFlag;};
  in {
    programs = {
      yazi = {
        enable = true;
        package = pkgs.yazi.override {
          _7zz = pkgs._7zz-rar;
        };

        settings.open.prepend_rules = [
          {
            mime = "text/html";
            use = ["edit" "open" "reveal"];
          }
          {
            mime = "application/xhtml+xml";
            use = ["edit" "open" "reveal"];
          }
          {
            url = "*.{html,htm,xhtml}";
            use = ["edit" "open" "reveal"];
          }
        ];
      };
    };

    wayland.windowManager.hyprland.settings = lib.mkIf withHyprland {
      filemanager = {
        _var = "${term.bin} ${term.titleFlag}yazi ${term.execFlag} ${lib.getExe config.programs.yazi.finalPackage}";
      };
    };

    xdg = lib.mkIf withHyprland {
      portal = {
        extraPortals = [
          pkgs.xdg-desktop-portal-termfilechooser
        ];
        config.hyprland."org.freedesktop.impl.portal.FileChooser" = ["termfilechooser"];
      };

      configFile."xdg-desktop-portal-termfilechooser/config".text = lib.generators.toINI {} {
        filechooser = {
          cmd = "yazi-wrapper.sh";
          default_dir = "$HOME";
          env = "TERMCMD='${term.bin} ${term.execFlag}'";
          open_mode = "suggested";
          save_mode = "suggested";
        };
      };
    };
  };
}
