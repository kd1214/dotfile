-- Rex keybinds. Unified tmux-style prefix: cmd+a (thumb cmd is easy on the
-- hand; bare ctrl only exists at the keyboard's bottom-left corner).
-- Rex does not watch this file. Apply with `rex config reload` (or prefix then shift+r).
-- cmd keys never reach the terminal, so readline keeps its own ctrl+a untouched.
-- cmd+a now starts a sequence, so Rex's Select All moves to cmd+shift+a.
-- super+i (Ghostty's inspector) has no Rex counterpart.
-- Appearance is not set here: it lives in the Rex app's Settings.

local prefix = "cmd+a>"

-- Select All used to live on cmd+a; keep it one key away.
rex.bind("cmd+shift+a", "pane.select_all")

-- tmux's ?: show what can come next. The automatic which-key pill waits for a
-- short pause, so at reflex speed it never appears; this pops it on demand.
rex.bind(prefix .. "shift+/", "client.key_hints.show")

-- Quick terminal. The shortcut that works from other apps is recorded in
-- Settings > Interface > Quick Terminal.
rex.bind("cmd+s", "client.quick_terminal.toggle")
rex.bind(prefix .. ",", "client.quick_terminal.toggle")

-- Config: r mirrors aerospace's alt-shift-r (resize mode), shift+r reloads.
rex.bind(prefix .. "shift+r", "client.config.reload")

-- Tabs, windows, sessions. Numbers match aerospace's alt-1..9 workspaces.
rex.bind(prefix .. "c", "client.tab.new")
rex.bind(prefix .. "n", "client.tab.next")
rex.bind(prefix .. "p", "client.tab.previous")
rex.bind(prefix .. "w", "client.window.new")
rex.bind(prefix .. "s", "session.switch")
rex.bind(prefix .. "x", "client.close") -- focused pane, else tab, else window
for i = 1, 9 do
  rex.bind(prefix .. i, "client.tab.goto", { index = i })
end

-- Splitting. \ and - carry over from the Ghostty keys; z is tmux's zoom,
-- b is aerospace's balance key from its resize mode.
rex.bind(prefix .. "\\", "pane.split.right")
rex.bind(prefix .. "-", "pane.split.down")
rex.bind(prefix .. "z", "pane.zoom")
rex.bind(prefix .. "b", "pane.balance")

-- Split nav: hjkl like aerospace's alt-hjkl; shift+hjkl moves the pane,
-- like aerospace's alt-shift-hjkl.
rex.bind(prefix .. "h", "pane.focus.left")
rex.bind(prefix .. "j", "pane.focus.down")
rex.bind(prefix .. "k", "pane.focus.up")
rex.bind(prefix .. "l", "pane.focus.right")
rex.bind(prefix .. "shift+h", "pane.move.left")
rex.bind(prefix .. "shift+j", "pane.move.down")
rex.bind(prefix .. "shift+k", "pane.move.up")
rex.bind(prefix .. "shift+l", "pane.move.right")

-- Copy, paste, scroll: tmux's [ and ], vim's ctrl+u / ctrl+d for pages.
rex.bind(prefix .. "[", "pane.copy_mode.enter")
rex.bind(prefix .. "]", "pane.paste")
rex.bind(prefix .. "ctrl+u", "client.scroll.page_up")
rex.bind(prefix .. "ctrl+d", "client.scroll.page_down")

-- Resize mode, mirroring aerospace's alt-shift-r mode: hjkl resize, shift for
-- bigger steps, b balances, esc/enter leave. Exclusive so stray keys don't
-- type into the terminal while resizing.
rex.bind(prefix .. "r", "client.mode.enter", { name = "resize" })
rex.mode("resize", { exclusive = true })
rex.bind("resize/h", "pane.resize", { direction = "left" })
rex.bind("resize/j", "pane.resize", { direction = "down" })
rex.bind("resize/k", "pane.resize", { direction = "up" })
rex.bind("resize/l", "pane.resize", { direction = "right" })
rex.bind("resize/shift+h", "pane.resize", { direction = "left", amount = 15 })
rex.bind("resize/shift+j", "pane.resize", { direction = "down", amount = 15 })
rex.bind("resize/shift+k", "pane.resize", { direction = "up", amount = 15 })
rex.bind("resize/shift+l", "pane.resize", { direction = "right", amount = 15 })
rex.bind("resize/b", "pane.balance")
rex.bind("resize/enter", "client.mode.exit")
