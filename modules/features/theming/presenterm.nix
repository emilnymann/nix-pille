_: {
  flake.homeModules.theming = {
    config,
    pkgs,
    ...
  }: let
    c = config.lib.stylix.colors;
    h = config.lib.stylix.colors.withHashtag;
    yamlFormat = pkgs.formats.yaml {};
    jsonFormat = pkgs.formats.json {};

    mermaidConfig = jsonFormat.generate "presenterm-mermaid-config.json" {
      theme = "base";
      themeVariables = {
        darkMode = config.stylix.polarity == "dark";
        background = h.base00;
        primaryColor = h.base01;
        primaryTextColor = h.base05;
        primaryBorderColor = h.base0D;
        lineColor = h.base04;
        secondaryColor = h.base02;
        secondaryTextColor = h.base05;
        secondaryBorderColor = h.base0C;
        tertiaryColor = h.base01;
        tertiaryTextColor = h.base05;
        tertiaryBorderColor = h.base0E;
        noteBkgColor = h.base02;
        noteTextColor = h.base05;
        noteBorderColor = h.base0A;
        clusterBkg = h.base01;
        clusterBorder = h.base03;
        edgeLabelBackground = h.base00;
      };
    };

    presentermTheme = yamlFormat.generate "presenterm-stylix-theme.yaml" {
      default = {
        margin.percent = 8;
        colors = {
          foreground = c.base05;
          background = c.base00;
        };
      };

      slide_title = {
        alignment = "center";
        padding_bottom = 1;
        padding_top = 1;
        colors.foreground = c.base0A;
        bold = true;
        font_size = 2;
      };

      code = {
        alignment = "center";
        minimum_size = 50;
        minimum_margin.percent = 8;
        theme_name = "stylix";
        padding = {
          horizontal = 2;
          vertical = 1;
        };
      };

      execution_output = {
        colors = {
          foreground = c.base05;
          background = c.base01;
        };
        status = {
          running.foreground = c.base0D;
          success.foreground = c.base0B;
          failure.foreground = c.base08;
          not_started.foreground = c.base0A;
        };
        padding = {
          horizontal = 2;
          vertical = 1;
        };
      };

      pty_output = {
        colors = {
          foreground = c.base05;
          background = c.base01;
        };
        cursor.highlight_colors = {
          foreground = c.base01;
          background = c.base05;
        };
      };

      inline_code.colors.foreground = c.base0B;

      intro_slide = {
        title = {
          alignment = "center";
          colors.foreground = c.base0B;
          font_size = 2;
        };
        subtitle = {
          alignment = "center";
          colors.foreground = c.base0D;
        };
        event = {
          alignment = "center";
          colors.foreground = c.base0B;
        };
        location = {
          alignment = "center";
          colors.foreground = c.base0D;
        };
        date = {
          alignment = "center";
          colors.foreground = c.base0A;
        };
        author = {
          alignment = "center";
          colors.foreground = c.base04;
          positioning = "page_bottom";
        };
        footer = false;
      };

      headings = {
        h1 = {
          prefix = "██";
          colors.foreground = c.base0C;
        };
        h2 = {
          prefix = "▓▓▓";
          colors.foreground = c.base0E;
        };
        h3 = {
          prefix = "▒▒▒▒";
          colors.foreground = c.base0D;
        };
        h4 = {
          prefix = "░░░░░";
          colors.foreground = c.base08;
        };
        h5 = {
          prefix = "░░░░░░";
          colors.foreground = c.base0B;
        };
        h6 = {
          prefix = "░░░░░░░";
          colors.foreground = c.base09;
        };
      };

      block_quote = {
        prefix = "▍ ";
        colors = {
          foreground = c.base05;
          background = c.base01;
          prefix = c.base0A;
        };
      };

      alert = {
        prefix = "▍ ";
        base_colors = {
          foreground = c.base05;
          background = c.base01;
        };
        styles = {
          note.color = c.base0D;
          tip.color = c.base0B;
          important.color = c.base0E;
          warning.color = c.base09;
          caution.color = c.base08;
        };
      };

      typst.colors = {
        foreground = c.base05;
        background = c.base01;
      };

      footer = {
        style = "template";
        right = "{current_slide} / {total_slides}";
      };

      modals.selection_colors.foreground = c.base0D;

      mermaid = {
        background = "transparent";
        theme = "base";
      };

      layout_grid.color = c.base0D;
    };

    presentermConfig = yamlFormat.generate "presenterm-config.yaml" {
      defaults.theme = "stylix";
      mermaid.config_path = "${mermaidConfig}";
    };
  in {
    xdg.configFile = {
      "presenterm/config.yaml".source = presentermConfig;
      "presenterm/themes/stylix.yaml".source = presentermTheme;
      "presenterm/themes/highlighting/stylix.tmTheme".source = config.programs.bat.themes.base16-stylix.src;
    };
  };
}
