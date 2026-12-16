{inputs, ...}: {
  flake-file.inputs.janestreet-agent-skills = {
    url = "github:janestreet/agent_skills";
    flake = false;
  };

  flake.homeModules.ens = {pkgs, ...}: let
    jsonFormat = pkgs.formats.json {};
  in {
    programs.pi-coding-agent = {
      settings = {
        quietStartup = true;
        tuiMode = "fullscreen";
        openaiVerbosity = "low";

        defaultProvider = "github-copilot";
        defaultModel = "gemini-4-neon";
        defaultThinkingLevel = "high";
        modelThinkingLevels = {
          "github-copilot/gemini-4-neon" = "high";
        };
        enabledModels = [
          "gemini-4-neon"
          "gemini-4-hydrogen"
        ];

        subagents = {
          defaultProvider = "github-copilot";
          defaultModel = "gemini-4-hydrogen";
          agentOverrides = {
            oracle = {
              model = "github-copilot/gemini-4-neon";
              skills = ["ponytail" "ponytail-review"];
            };
            worker = {
              skills = ["ponytail"];
            };
            reviewer = {
              skills = ["ponytail-review"];
            };
          };
        };

        packages = [
          "npm:pi-rtk-optimizer"
          "npm:pi-subagents"
          "npm:pi-web-access"
          "npm:pi-background-tasks"
          "npm:pi-powerline-footer"
          "npm:pi-blackhole"
          {
            source = "npm:@dietrichgebert/ponytail";
            skills = ["-skills/ponytail/SKILL.md"];
          }
          "npm:@juicesharp/rpiv-ask-user-question"
          "npm:@juicesharp/rpiv-todo"
        ];

        powerline = {
          welcome = true;
          placement = "below";
          preset = "nerd";
          separator = "dot";
          model.showThinkingLevel = true;
          cost = {
            subscriptionDisplay = "reported-cost";
            currency = "USD";
          };
          layout = {
            left = ["session" "model" "cost"];
            right = ["token_in" "token_out" "cache_read" "context_pct" "time_spent" "subagents"];
            secondary = ["extension_statuses"];
          };
        };
      };
    };

    features.coding-agent.mcpServers = {
      context7 = {
        url = "https://mcp.context7.com/mcp/oauth";
      };
    };

    xdg.configFile."ponytail/config.json".source = jsonFormat.generate "ponytail-config.json" {
      defaultMode = "off";
      quietStartup = true;
    };

    home.file = {
      ".pi/agent/extensions/powerline-footer/theme.json".source = jsonFormat.generate "pi-powerline-footer-theme.json" {
        colors = {
          model = "muted";
          shellMode = "borderMuted";
          path = "muted";
          gitDirty = "warning";
          gitClean = "dim";
          thinking = "dim";
          thinkingMinimal = "dim";
          thinkingLow = "muted";
          thinkingMedium = "muted";
          context = "dim";
          contextWarn = "warning";
          contextError = "error";
          cost = "text";
          tokens = "dim";
          queue = "muted";
          separator = "borderMuted";
          border = "borderMuted";
        };
        icons.warning = "";
      };
      ".pi/agent/AGENTS.md".source = ./agent-instructions.md;
      ".pi/agent/skills/code-presentation/SKILL.md".source = ./skills/code-presentation/SKILL.md;
      ".pi/agent/skills/code-teacher/SKILL.md".source = ./skills/code-teacher/SKILL.md;
      ".pi/agent/skills/orchestrator/SKILL.md".source = ./skills/orchestrator/SKILL.md;
      ".pi/agent/skills/pr-overview/SKILL.md".source = ./skills/pr-overview/SKILL.md;
      ".pi/agent/skills/socratic-tutor/SKILL.md".source = "${inputs.janestreet-agent-skills}/socratic-tutor/SKILL.md";
    };
  };
}
