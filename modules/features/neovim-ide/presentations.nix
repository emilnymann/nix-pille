_: {
  flake.homeModules.neovim-ide = {pkgs, ...}: {
    programs.nixvim = {
      extraPackages = with pkgs; [
        presenterm
        mermaid-cli
      ];

      plugins = {
        snacks = {
          enable = true;
          settings = {
            picker = {
              enabled = true;
            };
          };
        };

        presenterm = {
          enable = true;
          settings = {
            default_keybindings = false;
            picker.provider = "snacks";
            preview = {
              presentation_preview_sync = true;
            };
            on_attach.__raw = ''
              function(bufnr)
                local presenterm = require("presenterm")
                require("which-key").add({
                  buffer = bufnr,
                  mode = "n",
                  silent = true,
                  { "]s", presenterm.next_slide, desc = "Next Slide" },
                  { "[s", presenterm.previous_slide, desc = "Previous Slide" },
                  { "<localleader>", group = "Presenterm" },
                  { "<localleader>n", presenterm.new_slide, desc = "New Slide" },
                  { "<localleader>s", presenterm.split_slide, desc = "Split Slide" },
                  { "<localleader>d", presenterm.delete_slide, desc = "Delete Slide" },
                  { "<localleader>y", presenterm.yank_slide, desc = "Yank Slide" },
                  { "<localleader>v", presenterm.select_slide, desc = "Select Slide" },
                  { "<localleader>h", presenterm.toggle_hide_slide, desc = "Hide/Show Slide" },
                  { "<localleader>k", presenterm.move_slide_up, desc = "Move Slide Up" },
                  { "<localleader>j", presenterm.move_slide_down, desc = "Move Slide Down" },
                  { "<localleader>R", presenterm.interactive_reorder, desc = "Reorder Slides" },
                  {
                    "<localleader>l",
                    function()
                      require("presenterm.pickers").slide_picker()
                    end,
                    desc = "List Slides",
                  },
                  {
                    "<localleader>L",
                    function()
                      require("presenterm.layout").layout_picker()
                    end,
                    desc = "Select Layout",
                  },
                  {
                    "<localleader>p",
                    function()
                      require("presenterm.pickers").partial_picker()
                    end,
                    desc = "Include Partial",
                  },
                  {
                    "<localleader>e",
                    function()
                      require("presenterm.pickers").partial_picker({ edit_mode = true })
                    end,
                    desc = "Edit Partial",
                  },
                  { "<localleader>x", presenterm.toggle_exec, desc = "Toggle +exec" },
                  { "<localleader>r", presenterm.run_code_block, desc = "Run Code Block" },
                  { "<localleader>P", presenterm.preview, desc = "Preview Presentation" },
                  {
                    "<localleader>S",
                    function()
                      require("presenterm.preview").toggle_sync()
                    end,
                    desc = "Toggle Preview Sync",
                  },
                  { "<localleader>c", presenterm.presentation_stats, desc = "Presentation Stats" },
                })
              end
            '';
          };
        };

        lualine.settings.sections.lualine_x = [
          {
            __unkeyed-1.__raw = ''function() return require("presenterm").slide_status() end'';
            cond.__raw = ''function() return vim.b.presenterm_active == true end'';
          }
        ];
      };
    };
  };
}
