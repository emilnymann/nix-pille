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

      -- Direct navigation & copy mode in vim mode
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
    '';
  };
}
