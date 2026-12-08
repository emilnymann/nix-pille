{
  lib,
  appimageTools,
  src,
}:
appimageTools.wrapType2 (finalAttrs: {
  pname = "longshot-launcher";
  version = "latest";
  inherit src;

  extraPkgs = pkgs: [
    pkgs.gnugrep
    pkgs.systemd
    pkgs.util-linux
  ];

  extraBwrapArgs = [
    "--ro-bind-try"
    "/etc/longshot"
    "/etc/longshot"
  ];

  profile = ''
    export LONGSHOT_LAUNCHER_NO_SELF_UPDATE=1
    if [ -z "''${LONGSHOT_LAUNCHER_EXE:-}" ] && [ -x /run/current-system/sw/bin/longshot-launcher ]; then
      export LONGSHOT_LAUNCHER_EXE=/run/current-system/sw/bin/longshot-launcher
    fi
  '';

  extraInstallCommands = ''
    install -Dm444 ${finalAttrs.contents}/longshot-launcher.desktop \
      $out/share/applications/${finalAttrs.pname}.desktop
    substituteInPlace $out/share/applications/${finalAttrs.pname}.desktop \
      --replace-fail 'Exec=LongshotLauncher' 'Exec=${finalAttrs.pname}'
    install -Dm444 ${finalAttrs.contents}/longshot-launcher.png \
      $out/share/icons/hicolor/512x512/apps/longshot-launcher.png
  '';

  meta = {
    description = "Launcher and builder manager for Longshot";
    homepage = "https://longshot.magicbean.dev/";
    license = lib.licenses.gpl3Plus;
    mainProgram = "longshot-launcher";
    platforms = ["x86_64-linux"];
    sourceProvenance = [lib.sourceTypes.binaryNativeCode];
  };
})
