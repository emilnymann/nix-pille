_: {
  flake.homeModules.neovim-ide = _: {
    programs.nixvim = {
      plugins = {
        tuicr = {
          enable = true;
        };

        difftastic = {
          enable = true;
          settings = {
            snacks_picker.enabled = true;
          };
        };

        snacks = {
          enable = true;
          settings = {
            picker = {
              enabled = true;
            };
          };
        };

        jj = {
          enable = true;
          settings = {
            editor.window.type = "hsplit";
          };
        };

        gitsigns = {
          enable = true;
          settings = {
            attach_to_untracked = true;
            trouble = true;
            watch_gitdir = {
              follow_files = true;
            };
            signs = {
              add.text = "▎";
              change.text = "▎";
              delete.text = "";
              topdelete.text = "";
              changedelete.text = "▎";
              untracked.text = "┆";
            };
            signs_staged = {
              add.text = "▎";
              change.text = "▎";
              delete.text = "";
              topdelete.text = "";
              changedelete.text = "▎";
            };
          };
        };
      };

      plugins.which-key.settings.spec = [
        {
          __unkeyed-1 = "<leader>v";
          group = "Version Control";
          icon = {
            icon = "";
            color = "cyan";
          };
        }
        {
          __unkeyed-1 = "<leader>vf";
          __unkeyed-2.__raw = "function() Snacks.picker.git_log_file() end";
          silent = false;
          desc = "History (File)";
          icon = {
            icon = "󱋡";
            color = "purple";
          };
        }
        {
          __unkeyed-1 = "<leader>vR";
          __unkeyed-2 = "<cmd>Tuicr<cr>";
          silent = false;
          desc = "Review";
          icon = {
            icon = "";
            color = "green";
          };
        }
        {
          __unkeyed-1 = "<leader>vd";
          __unkeyed-2 = "<cmd>Difft<cr>";
          silent = false;
          desc = "Diff";
          icon = {
            icon = "";
            color = "yellow";
          };
        }
        {
          __unkeyed-1 = "<leader>vD";
          __unkeyed-2 = "<cmd>DifftPick<cr>";
          silent = false;
          desc = "Diff (Pick)";
          icon = {
            icon = "";
            color = "yellow";
          };
        }

        {
          __unkeyed-1 = "<leader>vj";
          group = "Jujutsu";
          icon = {
            icon = "";
            color = "cyan";
          };
        }
        {
          __unkeyed-1 = "<leader>vj?";
          __unkeyed-2 = "<cmd>J status<cr>";
          desc = "Status";
          icon = {
            icon = "󱖫";
            color = "green";
          };
        }
        {
          __unkeyed-1 = "<leader>vjl";
          __unkeyed-2 = "<cmd>J log<cr>";
          desc = "Log";
          icon = {
            icon = "";
            color = "green";
          };
        }
        {
          __unkeyed-1 = "<leader>vjd";
          __unkeyed-2 = "<cmd>J describe<cr>";
          desc = "Describe";
          icon = {
            icon = "";
            color = "green";
          };
        }
        {
          __unkeyed-1 = "<leader>vjn";
          __unkeyed-2 = "<cmd>J new<cr>";
          desc = "New";
          icon = {
            icon = "󰐚";
            color = "yellow";
          };
        }
        {
          __unkeyed-1 = "<leader>vjp";
          __unkeyed-2 = "<cmd>J push<cr>";
          desc = "Push";
          icon = {
            icon = "";
            color = "purple";
          };
        }
        {
          __unkeyed-1 = "<leader>vjf";
          __unkeyed-2 = "<cmd>J fetch<cr>";
          desc = "Fetch";
          icon = {
            icon = "";
            color = "purple";
          };
        }
        {
          __unkeyed-1 = "<leader>vjs";
          __unkeyed-2 = "<cmd>J split<cr>";
          desc = "Split";
          icon = {
            icon = "󰃻";
            color = "cyan";
          };
        }
        {
          __unkeyed-1 = "<leader>vjr";
          __unkeyed-2 = "<cmd>J rebase<cr>";
          desc = "Rebase";
          icon = {
            icon = "";
            color = "orange";
          };
        }
        {
          __unkeyed-1 = "<leader>vjR";
          __unkeyed-2 = "<cmd>J resolve<cr>";
          desc = "Resolve";
          icon = {
            icon = "󰁨";
            color = "purple";
          };
        }
        {
          __unkeyed-1 = "<leader>vjo";
          __unkeyed-2 = "<cmd>J open_pr<cr>";
          desc = "Open PR";
          icon = {
            icon = "";
            color = "green";
          };
        }
        {
          __unkeyed-1 = "<leader>vjD";
          __unkeyed-2 = "<cmd>J diff<cr>";
          desc = "Diff";
          icon = {
            icon = "";
            color = "yellow";
          };
        }

        {
          __unkeyed-1 = "<leader>vh";
          group = "Hunk";
          icon = {
            icon = "";
            color = "yellow";
          };
        }
        {
          __unkeyed-1 = "<leader>vhp";
          __unkeyed-2.__raw = ''function() require("gitsigns").preview_hunk_inline() end'';
          desc = "Preview Inline";
          icon = {
            icon = "󰈈";
            color = "blue";
          };
        }
        {
          __unkeyed-1 = "<leader>vhP";
          __unkeyed-2.__raw = ''function() require("gitsigns").preview_hunk() end'';
          desc = "Preview Float";
          icon = {
            icon = "󰈈";
            color = "cyan";
          };
        }
        {
          __unkeyed-1 = "<leader>vhr";
          __unkeyed-2.__raw = ''function() require("gitsigns").reset_hunk() end'';
          desc = "Reset Hunk";
          icon = {
            icon = "󰕌";
            color = "red";
          };
        }
        {
          __unkeyed-1 = "<leader>vhr";
          __unkeyed-2.__raw = ''function() require("gitsigns").reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end'';
          mode = ["v"];
          desc = "Reset Hunk";
          icon = {
            icon = "󰕌";
            color = "red";
          };
        }
        {
          __unkeyed-1 = "<leader>vhR";
          __unkeyed-2.__raw = ''function() require("gitsigns").reset_buffer() end'';
          desc = "Reset Buffer";
          icon = {
            icon = "󰕌";
            color = "red";
          };
        }
        {
          __unkeyed-1 = "<leader>vhb";
          __unkeyed-2.__raw = ''function() require("gitsigns").blame_line({ full = true }) end'';
          desc = "Blame Line";
          icon = {
            icon = "󰊢";
            color = "purple";
          };
        }
        {
          __unkeyed-1 = "<leader>vhB";
          __unkeyed-2.__raw = ''function() require("gitsigns").blame() end'';
          desc = "Blame Buffer";
          icon = {
            icon = "󰊢";
            color = "purple";
          };
        }
        {
          __unkeyed-1 = "<leader>vht";
          __unkeyed-2.__raw = ''function() require("gitsigns").toggle_current_line_blame() end'';
          desc = "Toggle Line Blame";
          icon = {
            icon = "󰔡";
            color = "cyan";
          };
        }
        {
          __unkeyed-1 = "]h";
          __unkeyed-2.__raw = ''
            function()
              if vim.wo.diff then
                vim.cmd.normal({ "]c", bang = true })
              else
                require("gitsigns").nav_hunk("next")
              end
            end
          '';
          desc = "Next Hunk";
        }
        {
          __unkeyed-1 = "[h";
          __unkeyed-2.__raw = ''
            function()
              if vim.wo.diff then
                vim.cmd.normal({ "[c", bang = true })
              else
                require("gitsigns").nav_hunk("prev")
              end
            end
          '';
          desc = "Prev Hunk";
        }
        {
          __unkeyed-1 = "]H";
          __unkeyed-2.__raw = ''function() require("gitsigns").nav_hunk("last") end'';
          desc = "Last Hunk";
        }
        {
          __unkeyed-1 = "[H";
          __unkeyed-2.__raw = ''function() require("gitsigns").nav_hunk("first") end'';
          desc = "First Hunk";
        }
        {
          __unkeyed-1 = "ih";
          __unkeyed-2 = ":<C-U>Gitsigns select_hunk<CR>";
          mode = ["o" "x"];
          desc = "Select Hunk";
        }
      ];
    };
  };
}
