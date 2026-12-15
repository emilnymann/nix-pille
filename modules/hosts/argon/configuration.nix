{
  self,
  inputs,
  ...
}: {
  flake = {
    nixosConfigurations.argon = inputs.nixpkgs.lib.nixosSystem {
      modules = [
        self.nixosModules.argon
        self.nixosModules.myHomeManager
        inputs.sops-nix.nixosModules.sops
      ];
    };

    nixosModules.argon = {pkgs, ...}: {
      imports = with self.nixosModules; [
        ./hardware-configuration.nix

        smart-shell
        bluetooth
        desktop
        trashcan
        gpg-ssh
        theming
        quadcast-rgb
        gaming
        longshot-launcher
        gamedev
      ];

      features.theming.colorscheme = "gruvbox-material-dark-medium";
      features.gaming.dlsslop-amd.enable = true;

      sops = {
        defaultSopsFile = ./secrets.yaml;
        age.keyFile = "/var/lib/sops-nix/argon.key";
        useSystemdActivation = true;
      };

      environment.systemPackages = with pkgs; [
        sops
        btop
        rocmPackages.clr
      ];

      environment.sessionVariables.DLSSLOP_HIP_LIBRARY = "${pkgs.rocmPackages.clr}/lib/libamdhip64.so";

      networking = {
        hostName = "argon";
        networkmanager = {
          enable = true;
          connectionConfig."connection.mdns" = 1;
        };
        firewall.allowedUDPPorts = [5353];
      };

      security = {
        sudo.enable = true;
        polkit.enable = true;
      };

      boot = {
        plymouth.enable = true;
        kernelParams = ["quiet"];
        loader = {
          systemd-boot.enable = true;
          efi.canTouchEfiVariables = true;
        };
      };

      time.timeZone = "Europe/Copenhagen";
      location.provider = "geoclue2";
      console.keyMap = "us";
      i18n = {
        defaultLocale = "en_DK.UTF-8";
        extraLocaleSettings = {
          LC_ADDRESS = "da_DK.UTF-8";
          LC_IDENTIFICATION = "da_DK.UTF-8";
          LC_MEASUREMENT = "da_DK.UTF-8";
          LC_MONETARY = "da_DK.UTF-8";
          LC_NAME = "da_DK.UTF-8";
          LC_NUMERIC = "da_DK.UTF-8";
          LC_PAPER = "da_DK.UTF-8";
          LC_TELEPHONE = "da_DK.UTF-8";
          LC_TIME = "da_DK.UTF-8";
        };
      };

      nix = {
        settings.experimental-features = [
          "nix-command"
          "flakes"
        ];
        optimise.automatic = true;
        gc = {
          automatic = true;
          randomizedDelaySec = "14m";
          options = "--delete-older-than 10d";
        };
      };

      nixpkgs.config.allowUnfree = true;

      system.stateVersion = "26.05";

      hardware.graphics.enable = true;
      hardware.enableRedistributableFirmware = true;

      security.sudo.wheelNeedsPassword = false;

      users = {
        users.ens = {
          isNormalUser = true;
          linger = true;
          extraGroups = [
            "wheel"
            "networkmanager"
            "audio"
            "video"
            "input"
          ];

          shell = pkgs.fish;
        };
      };

      home-manager.users.ens = {
        imports = [self.homeModules.ens];

        wayland.windowManager.hyprland.settings.monitor = {
          output = "DP-1";
          mode = "2560x1440@165";
          position = "auto";
          scale = 1;
          vrr = 1;
        };
      };

      services.displayManager.autoLogin.user = "ens";

      services.resolved = {
        enable = true;
        settings.Resolve.MulticastDNS = "resolve";
      };
    };
  };
}
