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
    lib,
    pkgs,
    ...
  }: let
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
  in {
    imports = [inputs.rex.homeModules.default];

    programs.rex.enable = true;
    services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

    home.packages = lib.optional pkgs.stdenv.hostPlatform.isDarwin rexApp;

    targets.darwin.defaults = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      "com.superlogical.rex".SUEnableAutomaticChecks = false;
    };
  };
}
