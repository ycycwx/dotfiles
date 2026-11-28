-- Sessions
rex.bind("ctrl+b>s", "session.switch")
rex.bind("ctrl+b>j", "session.next")
rex.bind("ctrl+b>k", "session.previous")
rex.bind("ctrl+b>ctrl+b", "pane.send_key", { key = "ctrl+b" })
rex.bind("ctrl+b>shift+9", "session.previous") -- (
rex.bind("ctrl+b>shift+0", "session.next") -- )
rex.bind("ctrl+b>shift+4", "session.rename") -- $

-- Tabs (tmux windows)
rex.bind("ctrl+b>c", "client.tab.new")
rex.bind("ctrl+b>n", "client.tab.next")
rex.bind("ctrl+b>p", "client.tab.previous")
rex.bind("ctrl+b>,", "client.tab.rename")

-- tmux numbers windows from 0. Rex numbers tabs from 1.
for digit = 0, 9 do
  rex.bind("ctrl+b>" .. digit, "client.tab.goto", { index = digit + 1 })
end

-- Splits (% and " on a US keyboard)
rex.bind("ctrl+b>shift+5", "pane.split", { direction = "right" })
rex.bind("ctrl+b>shift+'", "pane.split", { direction = "down" })
rex.bind("ctrl+b>o", "pane.focus_next")
rex.bind("ctrl+b>z", "pane.zoom")
rex.bind("ctrl+b>x", "pane.close")
rex.bind("ctrl+b>shift+1", "pane.move_to_new_tab") -- !

for _, direction in ipairs({ "left", "right", "up", "down" }) do
  rex.bind("ctrl+b>" .. direction, "pane.focus", { direction = direction })
  rex.bind("ctrl+b>ctrl+" .. direction, "pane.resize", { direction = direction, amount = 1 })
  rex.bind("ctrl+b>alt+" .. direction, "pane.resize", { direction = direction, amount = 5 })
end

-- Scrollback and clipboard
rex.bind("ctrl+b>[", "pane.copy_mode.enter")
rex.bind("ctrl+b>]", "pane.paste")
