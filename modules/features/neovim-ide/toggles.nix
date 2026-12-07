_: {
  flake.homeModules.neovim-ide = _: {
    programs.nixvim = {
      plugins = {
        snacks = {
          enable = true;
          settings = {
            toggle = {
              enabled = true;
            };
          };
        };

        which-key = {
          enable = true;
          settings.spec = [
            {
              __unkeyed-1 = "<leader>u";
              group = "Toggle";
              icon = {
                icon = "󰔡";
                color = "cyan";
              };
            }
          ];
        };
      };

      extraConfigLua = ''
        Snacks.toggle.option("wrap", { name = "Wrap" }):map("<leader>uw")
      '';
    };
  };
}
