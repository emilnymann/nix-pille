_: {
  flake.darwinModules."macos-base" = {pkgs, ...}: {
    nix = {
      settings.experimental-features = [
        "nix-command"
        "flakes"
      ];
      optimise.automatic = true;
    };

    nixpkgs = {
      hostPlatform = "aarch64-darwin";
      config.allowUnfree = true;
      overlays = [
        (final: prev: let
          browsers = final.playwright-driver.browsers;
          chromeHeadlessShell = final.writeShellScriptBin "mermaid-chrome-headless-shell" ''
            browser="$(${final.findutils}/bin/find -L ${browsers} \
              -type f -name chrome-headless-shell -perm -111 -print -quit)"

            if [ -z "$browser" ]; then
              echo "chrome-headless-shell not found" >&2
              exit 1
            fi

            exec "$browser" "$@"
          '';
        in {
          # nixpkgs only wraps mermaid-cli with chromium on Linux.
          mermaid-cli = final.symlinkJoin {
            name = "${prev.mermaid-cli.name}-wrapped";
            paths = [prev.mermaid-cli];
            nativeBuildInputs = [final.makeWrapper];
            postBuild = ''
              wrapProgram $out/bin/mmdc \
                --set-default PUPPETEER_EXECUTABLE_PATH "${chromeHeadlessShell}/bin/mermaid-chrome-headless-shell"
            '';
            meta = prev.mermaid-cli.meta;
          };
        })
      ];
    };

    system.defaults = {
      NSGlobalDomain = {
        ApplePressAndHoldEnabled = false;
        InitialKeyRepeat = 30;
        KeyRepeat = 1;
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;
      };

      dock = {
        autohide = true;
        mru-spaces = false;
        showhidden = true;
      };

      finder = {
        AppleShowAllExtensions = true;
        FXEnableExtensionChangeWarning = false;
      };
    };

    environment.shells = [pkgs.fish];

    environment.systemPackages = with pkgs; [
      git
      curl
      jq
      sops
      posting
    ];

    programs.fish.enable = true;

    documentation.doc.enable = false;
    system.tools.darwin-uninstaller.enable = false;

    security.pam.services.sudo_local.touchIdAuth = true;
  };
}
