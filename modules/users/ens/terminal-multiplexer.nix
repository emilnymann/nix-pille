_: {
  flake.homeModules.ens = _: {
    programs.rex.config = ''
      -- Clipboard (Linux/muscle-memory parity with Ghostty; Cmd+C/V/W/Q remain active on macOS)
      rex.bind("ctrl+shift+c", "pane.copy")
      rex.bind("ctrl+shift+v", "pane.paste")

      -- Helper for interactive/copy-mode actions so exclusive vim mode does not intercept input
      local function exit_then(name, title, action)
        rex.action{
          name = name,
          title = title,
          run = function()
            rex.client.queue("client.mode.exit")
            rex.client.queue(action)
          end,
        }
        return name
      end

      -- Exclusive vim key mode (mirrors Ghostty's vim/ key table)
      rex.mode("vim", { exclusive = true })
      rex.bind("ctrl+g", "client.mode.enter", { name = "vim" })
      rex.bind("vim/ctrl+g", "client.mode.exit")

      -- Tabs
      rex.bind("vim/shift+h", "client.tab.previous")
      rex.bind("vim/shift+l", "client.tab.next")
      rex.bind("vim/t>n", "client.tab.new")
      rex.bind("vim/t>d", "client.tab.close")
      rex.bind("vim/t>r", exit_then("vim_tab_rename", "Rename Tab (Exit Vim Mode)", "client.tab.rename"))

      -- Panes / splits
      rex.bind("vim/ctrl+h", "pane.focus.left")
      rex.bind("vim/ctrl+j", "pane.focus.down")
      rex.bind("vim/ctrl+k", "pane.focus.up")
      rex.bind("vim/ctrl+l", "pane.focus.right")
      rex.bind("vim/w>s", "pane.split", { direction = "right" })
      rex.bind("vim/w>shift+s", "pane.split", { direction = "down" })
      rex.bind("vim/w>d", "pane.close")
      rex.bind("vim/w>z", "pane.zoom")

      -- Sessions
      rex.bind("vim/s>n", "session.new")
      rex.bind("vim/s>s", exit_then("vim_session_switch", "Change Session (Exit Vim Mode)", "session.switch"))
      rex.bind("vim/s>d", "session.close")
      rex.bind("vim/s>r", exit_then("vim_session_rename", "Rename Session (Exit Vim Mode)", "session.rename"))

      -- Copy mode (vim scrollback selection)
      rex.bind("vim/v", exit_then("vim_copy_mode", "Enter Copy Mode (Exit Vim Mode)", "pane.copy_mode.enter"))
    '';
  };
}
