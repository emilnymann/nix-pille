{inputs, ...}: {
  flake-file.inputs.janestreet-agent-skills = {
    url = "github:janestreet/agent_skills";
    flake = false;
  };

  flake.homeModules.ens = {pkgs, ...}: {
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
          modelScope = {
            enforce = true;
            strict = true;
            allow = ["scoped"];
          };
          agentOverrides = {
            oracle.model = "inherit";
            scout.output = false;
            researcher.output = false;
            claude-code.disabled = true;
            claude-code-writer.disabled = true;
            codex-exec.disabled = true;
            codex-exec-writer.disabled = true;
            cursor-agent.disabled = true;
            cursor-agent-writer.disabled = true;
            delegate.disabled = true;
            evidence-auditor.disabled = true;
          };
        };

        packages = [
          "npm:pi-rtk-optimizer"
          "npm:pi-subagents"
          "npm:pi-web-access"
          "npm:pi-background-tasks"
          "npm:pi-powerline-footer"
          "npm:pi-blackhole"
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

    programs.entty.settings = {
      default_model = "gemini-helium";
      default_mode = "direct";
      default_orchestrator_preset = "gemini";
      orchestrator_vcs = "auto";
      nerd_font = true;
      difftastic = true;
      diff_layout = "side-by-side";
      overview_auto_summarize = false;
      turn_metrics = false;

      compaction = {
        auto = true;
        keep_recent_tokens = 20000;
        llm_summary = true;
        threshold_percent = 80;
      };

      permissions = {
        default = "allow";
        rules = [];
        tools = {};
      };
    };

    features.coding-agent.mcpServers = {
      context7 = {
        url = "https://mcp.context7.com/mcp/oauth";
      };
    };

    home.file = let
      jsonFormat = pkgs.formats.json {};
    in {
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
      ".pi/agent/extensions/subagent/config.json".source = jsonFormat.generate "pi-subagents-config.json" {
        disabledFeatures = [
          "session-sharing"
          "lane-management"
        ];
        missions.enabled = false;
        scheduledRuns.enabled = false;
        sessionSwitch = {
          promptTimeoutMs = 30000;
          timeoutAnswer = "take";
        };
      };
      ".pi/agent/AGENTS.md".source = ./agent-instructions.md;
      ".pi/agent/agents/worker.md".source = ./agents/worker.md;
      ".pi/agent/agents/reviewer.md".source = ./agents/reviewer.md;
      ".pi/agent/skills/code-presentation/SKILL.md".source = ./skills/code-presentation/SKILL.md;
      ".pi/agent/skills/code-teacher/SKILL.md".source = ./skills/code-teacher/SKILL.md;
      ".pi/agent/skills/orchestrator/SKILL.md".source = ./skills/orchestrator/SKILL.md;
      ".pi/agent/skills/pr-overview/SKILL.md".source = ./skills/pr-overview/SKILL.md;
      ".pi/agent/skills/socratic-tutor/SKILL.md".source = "${inputs.janestreet-agent-skills}/socratic-tutor/SKILL.md";
    };
  };
}
