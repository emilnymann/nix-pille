_: {
  flake.nixosModules.desktop = {pkgs, ...}: {
    environment.systemPackages = [pkgs.wl-clipboard];

    programs.hyprland = {
      enable = true;
    };

    services.upower.enable = true;

    services.displayManager = {
      enable = true;
      defaultSession = "hyprland";
      sddm = {
        enable = true;
        wayland.enable = true;
      };
    };
  };

  flake.homeModules.desktop = {
    osConfig ? {},
    pkgs,
    lib,
    ...
  }: let
    hyprlandEnabled = lib.attrByPath ["programs" "hyprland" "enable"] false osConfig;
    power-menu = pkgs.writeShellScriptBin "power-menu" ''
      choice=$(printf 'Shutdown\nReboot' | ${lib.getExe pkgs.vicinae} dmenu)

      case "$choice" in
        Shutdown) ${pkgs.systemd}/bin/systemctl poweroff ;;
        Reboot) ${pkgs.systemd}/bin/systemctl reboot ;;
      esac
    '';
  in
    lib.mkIf hyprlandEnabled {
      wayland.windowManager.hyprland = {
        enable = true;
        settings = {
          launcher._var = "${lib.getExe pkgs.vicinae} open";
          power_menu._var = "${lib.getExe power-menu}";
          cliphist._var = "${lib.getExe pkgs.vicinae} deeplink vicinae://launch/clipboard/history";
          which_key._var = "${lib.getExe pkgs.vicinae} deeplink vicinae://launch/@sovereign/hypr-keybinds/hyprland-keybinds";
        };
      };

      xdg.portal = {
        enable = true;
        xdgOpenUsePortal = true;
        config = {
          hyprland = {
            default = [
              "hyprland"
            ];
          };
        };
      };

      programs.vicinae = {
        enable = true;
        systemd.enable = true;
      };

      services.hyprpaper = {
        enable = true;
        settings = {
          splash = false;
        };
      };
    };

  flake.darwinModules.desktop = _: {
    services.aerospace.enable = false;
  };
}
