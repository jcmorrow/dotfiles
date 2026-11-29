-- Rex configuration, mirroring the Ghostty keybindings in config/ghostty/config.
-- Apply changes with: rex config reload

-- Cmd + Enter to open a new split (best fit), mimics Kitty / Ghostty's new_split:auto
rex.bind("cmd+enter", "pane.split", { direction = "auto" })

-- Cmd + arrow keys to move around splits
-- (replaces Rex's default of sending Home/End to the terminal)
rex.bind("cmd+left", "pane.focus", { direction = "left" })
rex.bind("cmd+right", "pane.focus", { direction = "right" })
rex.bind("cmd+up", "pane.focus", { direction = "up" })
rex.bind("cmd+down", "pane.focus", { direction = "down" })

-- Cmd + hjkl to move around splits (vim-style)
rex.bind("cmd+h", "pane.focus", { direction = "left" })
rex.bind("cmd+j", "pane.focus", { direction = "down" })
rex.bind("cmd+k", "pane.focus", { direction = "up" })
rex.bind("cmd+l", "pane.focus", { direction = "right" })
