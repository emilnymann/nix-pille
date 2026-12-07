{inputs, ...}: {
  flake-file.inputs = {
    rex = {
      url = "https://pkgs.superlogical.com/rex/nix/stable.tar.gz";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rex-app = {
      url = "file+https://blob.superlogical.com/download/rex-app/stable/latest.dmg";
      flake = false;
    };
  };

  flake.homeModules.terminal-multiplexer = {
    config,
    lib,
    pkgs,
    ...
  }: let
    isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
    stylixEnabled = lib.attrByPath ["stylix" "enable"] false config;

    rexApp = pkgs.stdenvNoCC.mkDerivation {
      pname = "rex-app";
      version = "latest";

      src = inputs.rex-app;

      nativeBuildInputs = [pkgs._7zz];
      dontFixup = true;

      unpackPhase = ''
        runHook preUnpack
        7zz x "$src"
        runHook postUnpack
      '';

      installPhase = ''
        runHook preInstall
        mkdir -p "$out/Applications"
        cp -R Rex/Rex.app "$out/Applications/"
        runHook postInstall
      '';

      meta = {
        description = "Rex native macOS app";
        homepage = "https://www.superlogical.com/rex";
        license = lib.licenses.unfree;
        mainDarwinApp = "Rex.app";
        platforms = lib.platforms.darwin;
        sourceProvenance = [lib.sourceTypes.binaryNativeCode];
      };
    };

    stylixRexTheme = let
      c = config.lib.stylix.colors;
      toColor = base: {
        red = (lib.toInt c."${base}-rgb-r") / 255.0;
        green = (lib.toInt c."${base}-rgb-g") / 255.0;
        blue = (lib.toInt c."${base}-rgb-b") / 255.0;
        alpha = 1.0;
        colorSpace = "srgb";
      };
    in
      pkgs.writeText "rex-stylix-theme.json" (builtins.toJSON {
        id = "custom-stylix";
        name = "Stylix";
        appearance = config.stylix.polarity;
        palette = {
          background = toColor "base00";
          foreground = toColor "base05";
          cursor = toColor "base05";
          cursorText = toColor "base00";
          selectionBackground = toColor "base02";
          selectionForeground = toColor "base05";
          ansi = map toColor [
            "base00"
            "base08"
            "base0B"
            "base0A"
            "base0D"
            "base0E"
            "base0C"
            "base05"
            "base03"
            "base08"
            "base0B"
            "base0A"
            "base0D"
            "base0E"
            "base0C"
            "base07"
          ];
          paletteGenerate = false;
          paletteHarmonious = false;
          paletteBase = {};
          paletteOverrides = {};
        };
        source = {
          manual = {};
        };
        createdAt = 0;
      });

    mergeRexThemes = pkgs.writeText "merge-rex-themes.py" ''
      import json
      import plistlib
      import subprocess
      import sys

      with open(sys.argv[1], "r", encoding="utf-8") as f:
          stylix_theme = json.load(f)

      themes = []
      proc = subprocess.run(
          ["/usr/bin/defaults", "export", "com.superlogical.rex", "-"],
          capture_output=True,
      )
      if proc.returncode == 0 and proc.stdout:
          try:
              prefs = plistlib.loads(proc.stdout)
              raw = prefs.get("Workspace.customThemes")
              if isinstance(raw, (bytes, bytearray)):
                  loaded = json.loads(raw.decode("utf-8"))
                  if isinstance(loaded, list):
                      themes = [
                          t
                          for t in loaded
                          if not (isinstance(t, dict) and t.get("id") in ("stylix", "custom-stylix"))
                      ]
          except Exception:
              pass

      themes.append(stylix_theme)
      sys.stdout.write(json.dumps(themes, separators=(",", ":")).encode("utf-8").hex())
    '';

    # Match Stylix's Ghostty scaling on macOS (96/72 DPI factor)
    rexFontPointSize =
      if stylixEnabled
      then config.stylix.fonts.sizes.terminal * 4.0 / 3.0
      else null;

    rexThemeKey =
      if stylixEnabled && config.stylix.polarity == "light"
      then "Workspace.lightThemeID"
      else "Workspace.darkThemeID";
  in {
    imports = [inputs.rex.homeModules.default];

    programs.rex.enable = true;
    services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

    home.packages = lib.optional isDarwin rexApp;

    home.activation.configureRexApp = lib.mkIf isDarwin (lib.hm.dag.entryAfter ["writeBoundary"] ''
      run /usr/bin/defaults write com.superlogical.rex SUEnableAutomaticChecks -bool false
      run /usr/bin/defaults write com.superlogical.rex SUAutomaticallyUpdate -bool false
      run /usr/bin/defaults write com.superlogical.rex Workspace.showsKeySequenceHints -bool true
      ${lib.optionalString stylixEnabled ''
        run /usr/bin/defaults write com.superlogical.rex Workspace.terminalFontName -string ${lib.escapeShellArg config.stylix.fonts.monospace.name}
        run /usr/bin/defaults write com.superlogical.rex Workspace.terminalFontPointSize -float ${toString rexFontPointSize}
        run /usr/bin/defaults write com.superlogical.rex Workspace.terminalFallbackFontNames -array ${lib.escapeShellArg config.stylix.fonts.emoji.name}
        run /usr/bin/defaults write com.superlogical.rex Workspace.appearance -string ${lib.escapeShellArg config.stylix.polarity}
        run /usr/bin/defaults write com.superlogical.rex ${rexThemeKey} -string custom-stylix
        rex_themes_hex=$(${lib.getExe pkgs.python3} ${mergeRexThemes} ${stylixRexTheme})
        run /usr/bin/defaults write com.superlogical.rex Workspace.customThemes -data "$rex_themes_hex"
      ''}
    '');
  };
}
