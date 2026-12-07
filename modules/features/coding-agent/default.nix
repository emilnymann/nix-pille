_: {
  flake.homeModules.coding-agent = {
    pkgs,
    config,
    lib,
    ...
  }: let
    jsonFormat = pkgs.formats.json {};
  in {
    options.features.coding-agent.mcpServers = lib.mkOption {
      type = lib.types.attrsOf jsonFormat.type;
      default = {};
      description = "MCP servers configured for Pi coding agent.";
    };

    config = {
      programs.pi-coding-agent = {
        enable = true;
        package = pkgs.symlinkJoin {
          inherit (pkgs.pi-coding-agent) meta pname version;
          name = "${pkgs.pi-coding-agent.pname}-${pkgs.pi-coding-agent.version}";
          paths = [pkgs.pi-coding-agent];
          preferLocalBuild = true;
          nativeBuildInputs = [pkgs.makeWrapper];
          postBuild = ''
            wrapProgram $out/bin/pi \
              --run '
                if [ -n "''${REX_BLOCK:-}" ] && [ -z "''${REX_SESSION:-}" ]; then
                  _rex_bin=""
                  if [ -n "''${REX_BIN_DIR:-}" ] && [ -x "''${REX_BIN_DIR}/rex" ]; then
                    _rex_bin="''${REX_BIN_DIR}/rex"
                  else
                    _rex_bin="$(command -v rex 2>/dev/null || true)"
                  fi
                  if [ -n "$_rex_bin" ]; then
                    _rex_sid="$("$_rex_bin" whoami --json 2>/dev/null | ${pkgs.jq}/bin/jq -r ".session_id // empty" 2>/dev/null || true)"
                    if [ -n "$_rex_sid" ]; then
                      export REX_SESSION="$_rex_sid"
                    fi
                  fi
                fi
                if [ -z "''${PI_SUBAGENT_PI_BINARY:-}" ]; then
                  case "$0" in
                    /*) export PI_SUBAGENT_PI_BINARY="$0" ;;
                    *)
                      _pi_bin="$(command -v pi 2>/dev/null || true)"
                      case "$_pi_bin" in
                        /*) export PI_SUBAGENT_PI_BINARY="$_pi_bin" ;;
                      esac
                      ;;
                  esac
                fi
              '
          '';
        };
        extraPackages = with pkgs; [
          nodejs
          ast-grep
          rtk
          ffmpeg
        ];
      };

      home.file.".pi/agent/mcp.json" = lib.mkIf (config.features.coding-agent.mcpServers != {}) {
        source = jsonFormat.generate "pi-mcp-config.json" {
          mcpServers = config.features.coding-agent.mcpServers;
        };
      };
    };
  };
}
