_: {
  flake.homeModules.ens = _: {
    programs.nixvim = {
      opts = {
        exrc = true;
        autoread = true;
        undolevels = 10000;

        wrap = false;
        virtualedit = "block";

        number = true;
        relativenumber = true;
        jumpoptions = "view";

        expandtab = true;
        tabstop = 2;
        shiftround = true;
        shiftwidth = 2;

        termguicolors = true;
        cursorline = true;
        smoothscroll = true;

        ignorecase = true;
        smartcase = true;
        smartindent = true;

        conceallevel = 2;
      };

      clipboard.register = "unnamedplus";
      globals = {
        mapleader = " ";
        maplocalleader = ",";
      };

      lsp.servers.copilot.enable = true;

      extraFiles."lua/rex_pi.lua".source = ./rex_pi.lua;

      autoCmd = [
        {
          event = ["FocusGained" "BufEnter" "TermClose" "TermLeave"];
          callback.__raw = ''
            function()
              if vim.fn.mode() ~= "c" then
                vim.cmd("checktime")
              end
            end
          '';
        }
      ];

      plugins.which-key.settings.spec = [
        {
          __unkeyed-1 = "<C-s>";
          __unkeyed-2 = "<cmd>w<cr><esc>";
          mode = ["i" "x" "n" "s"];
          desc = "Save file";
          silent = false;
        }
        {
          __unkeyed-1 = "<esc>";
          __unkeyed-2 = "<cmd>noh<cr><esc>";
          mode = ["i" "n" "s"];
          desc = "Escape and clear search highlight";
          silent = false;
        }
        {
          __unkeyed-1 = "<C-.>";
          __unkeyed-2.__raw = ''function() require("rex_pi").focus_or_open() end'';
          mode = ["n" "i" "x"];
          desc = "Focus Pi (Rex)";
          icon = {
            icon = "";
            color = "blue";
          };
        }
        {
          __unkeyed-1 = "<leader>a";
          group = "AI";
          icon = {
            icon = "";
            color = "purple";
          };
        }
        {
          __unkeyed-1 = "<leader>aa";
          __unkeyed-2.__raw = ''function() require("rex_pi").focus_or_open() end'';
          desc = "Focus / Open Pi";
          icon = {
            icon = "";
            color = "green";
          };
        }
        {
          __unkeyed-1 = "<leader>as";
          __unkeyed-2.__raw = ''function() require("rex_pi").select_target() end'';
          desc = "Select Pi Pane";
          icon = {
            icon = "󰍉";
            color = "blue";
          };
        }
        {
          __unkeyed-1 = "<leader>af";
          __unkeyed-2.__raw = ''function() require("rex_pi").send_file() end'';
          mode = ["n" "x"];
          desc = "Send File / Location";
          icon = {
            icon = "";
            color = "yellow";
          };
        }
        {
          __unkeyed-1 = "<leader>al";
          __unkeyed-2.__raw = ''function() require("rex_pi").send_line() end'';
          desc = "Send Line";
          icon = {
            icon = "󰉸";
            color = "orange";
          };
        }
        {
          __unkeyed-1 = "<leader>av";
          __unkeyed-2.__raw = ''function() require("rex_pi").send_selection() end'';
          mode = ["x"];
          desc = "Send Selection";
          icon = {
            icon = "󰒅";
            color = "cyan";
          };
        }
      ];
    };
  };
}
