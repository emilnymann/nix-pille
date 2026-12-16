_: {
  flake.homeModules.ens = _: {
    programs.rex.config = ''
      -- Clipboard (Linux/muscle-memory parity with Ghostty; Cmd+C/V/W/Q remain active on macOS)
      rex.bind("ctrl+shift+c", "pane.copy")
      rex.bind("ctrl+shift+v", "pane.paste")

      -- Helper for interactive/copy-mode actions so exclusive modes do not intercept input
      local function exit_then(name, title, action)
        rex.action{
          name = name,
          title = title,
          run = function()
            rex.client.queue("client.mode.exit_all")
            rex.client.queue(action)
          end,
        }
        return name
      end

      -- Exclusive vim key mode (mirrors Ghostty's vim/ key table)
      rex.mode("vim", { exclusive = true })
      rex.bind("ctrl+g", "client.mode.enter", { name = "vim" })
      rex.bind("vim/ctrl+g", "client.mode.exit")

      -- One-shot sub-modes so pressing t/w/s immediately expands the overlay
      rex.mode("tab", { exclusive = true })
      rex.bind("vim/t", "client.mode.enter", { name = "tab", once = true })
      rex.bind("tab/ctrl+g", "client.mode.exit_all")
      rex.bind("tab/n", "client.tab.new")
      rex.bind("tab/d", "client.tab.close")
      rex.bind("tab/r", exit_then("vim_tab_rename", "Rename Tab (Exit Vim Mode)", "client.tab.rename"))

      rex.mode("pane", { exclusive = true })
      rex.bind("vim/w", "client.mode.enter", { name = "pane", once = true })
      rex.bind("pane/ctrl+g", "client.mode.exit_all")
      rex.bind("pane/s", "pane.split", { direction = "right" })
      rex.bind("pane/shift+s", "pane.split", { direction = "down" })
      rex.bind("pane/d", "pane.close")
      rex.bind("pane/z", "pane.zoom")
      rex.bind("pane/c", "center_pane")
      rex.bind("pane/=", "pane.balance")
      rex.bind("pane/h", "pane.move.left")
      rex.bind("pane/j", "pane.move.down")
      rex.bind("pane/k", "pane.move.up")
      rex.bind("pane/l", "pane.move.right")
      rex.bind("pane/t", "pane.move_to_new_tab")
      rex.bind("pane/shift+t", exit_then("vim_pane_move_to_tab", "Move Pane to Tab (Exit Vim Mode)", "pane.move_to_tab"))

      rex.mode("session", { exclusive = true })
      rex.bind("vim/s", "client.mode.enter", { name = "session", once = true })
      rex.bind("session/ctrl+g", "client.mode.exit_all")
      rex.bind("session/n", "session.new")
      rex.bind("session/s", exit_then("vim_session_switch", "Change Session (Exit Vim Mode)", "session.switch"))
      rex.bind("session/d", "session.close")
      rex.bind("session/r", exit_then("vim_session_rename", "Rename Session (Exit Vim Mode)", "session.rename"))

      -- Resolve the focused terminal pane's current working directory
      local function current_block_cwd()
        local proc = rex.block.call("com.superlogical.terminal", "process", {})
        if proc ~= nil then
          if proc.foreground ~= nil and proc.foreground.cwd ~= nil and proc.foreground.cwd ~= "" then
            return proc.foreground.cwd
          end
          if proc.ancestors ~= nil then
            for _, ancestor in ipairs(proc.ancestors) do
              if ancestor.cwd ~= nil and ancestor.cwd ~= "" then
                return ancestor.cwd
              end
            end
          end
        end
        local pwd = rex.block.call("com.superlogical.terminal", "pwd", {})
        if pwd ~= nil and pwd.pwd ~= nil then
          local path = pwd.pwd:match("^file://[^/]*(/.*)$")
          if path ~= nil then
            return (path:gsub("%%(%x%x)", function(hex)
              return string.char(tonumber(hex, 16))
            end))
          end
        end
        return nil
      end

      rex.action{
        name = "center_pane",
        title = "Center Single Pane (Max Width)",
        args = { max_cols = "integer?" },
        run = function(ctx, args)
          local view, verr = rex.session.view{}
          if verr ~= nil then
            error(verr, 0)
          end

          local target_win, target_layer
          for _, win in ipairs(view.windows or {}) do
            for _, layer in ipairs(win.layers or {}) do
              for _, block in ipairs(layer.blocks or {}) do
                if block.block_id == ctx.block_id then
                  target_win = win
                  target_layer = layer
                  break
                end
              end
              if target_layer ~= nil then break end
            end
            if target_win ~= nil then break end
          end
          if target_win == nil or target_layer == nil then
            return
          end

          if target_layer.kind == "floating" then
            if ctx.client_id ~= nil then
              rex.client.queue("pane.float")
            end
            return
          end

          local total_blocks = 0
          for _, layer in ipairs(target_win.layers or {}) do
            total_blocks = total_blocks + #(layer.blocks or {})
          end
          if total_blocks ~= 1 then
            return
          end

          local max_cols = (args ~= nil and args.max_cols) or 140
          local sz = rex.block.call("com.superlogical.terminal", "size", {})
          if sz == nil or sz.columns == nil or sz.columns <= max_cols then
            return
          end

          local width = math.max(0.2, math.min(1.0, max_cols / sz.columns))
          local x = (1.0 - width) / 2.0
          local _, ferr = rex.session.float_block{
            block_id = ctx.block_id,
            bounds = { x, 0.0, width, 1.0 },
          }
          if ferr ~= nil then
            error(ferr, 0)
          end
        end,
      }

      rex.action{
        name = "open_jjui",
        title = "Open jjui in Split",
        run = function(ctx)
          local options = { command = { "jjui" } }
          local cwd = current_block_cwd()
          if cwd ~= nil then
            options.cwd = cwd
          end
          local _, err = rex.session.new_split{
            anchor_id = ctx.block_id,
            direction = "horizontal",
            side = "after",
            focus = true,
            layout = rex.layout.block{
              flavor = "com.superlogical.terminal.shell",
              label = "jjui",
              options = options,
            },
          }
          if err ~= nil then
            error(err, 0)
          end
          if ctx.client_id ~= nil then
            rex.client.queue("client.mode.exit_all")
          end
        end,
      }

      -- Direct navigation, tools & copy mode in vim mode
      rex.bind("vim/shift+h", "client.tab.previous")
      rex.bind("vim/shift+l", "client.tab.next")
      rex.bind("vim/ctrl+h", "pane.focus.left")
      rex.bind("vim/ctrl+j", "pane.focus.down")
      rex.bind("vim/ctrl+k", "pane.focus.up")
      rex.bind("vim/ctrl+l", "pane.focus.right")
      rex.bind("vim/ctrl+shift+h", "pane.move.left")
      rex.bind("vim/ctrl+shift+j", "pane.move.down")
      rex.bind("vim/ctrl+shift+k", "pane.move.up")
      rex.bind("vim/ctrl+shift+l", "pane.move.right")
      rex.bind("vim/v", exit_then("vim_copy_mode", "Enter Copy Mode (Exit Vim Mode)", "pane.copy_mode.enter"))
      rex.bind("vim/j", "open_jjui")
    '';
  };
}
