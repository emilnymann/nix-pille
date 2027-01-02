_: {
  flake.homeModules.audio-player = {
    config,
    lib,
    ...
  }: let
    mpvExe = lib.getExe config.programs.mpv.finalPackage;
  in {
    programs.mpv = {
      enable = true;
      config = {
        audio-display = "no";
      };
    };

    programs.yazi.settings = lib.mkIf config.programs.yazi.enable {
      opener.play-audio = [
        {
          run = ''${mpvExe} --no-video "$@"'';
          block = true;
          desc = "Play audio in terminal";
        }
      ];

      open.prepend_rules = [
        {
          mime = "audio/*";
          use = ["play-audio" "open" "reveal"];
        }
        {
          mime = "application/ogg";
          use = ["play-audio" "open" "reveal"];
        }
        {
          url = "*.{mp3,flac,wav,ogg,opus,m4a,aac,wma,aiff,alac}";
          use = ["play-audio" "open" "reveal"];
        }
      ];
    };
  };
}
