-- ============================================
-- Keybindings (migrated from binds.conf)
-- ============================================

-- Zapzap (whatsapp)
hl.bind("SUPER + W", hl.dsp.exec_cmd("zapzap"))
-- SUPER + 0: toggle recording via handy
hl.bind("SUPER + 0", hl.dsp.exec_cmd("pkill -USR2 -n handy"))
hl.bind("SUPER + 0", hl.dsp.exec_cmd("pkill -USR2 -n handy"), { release = true })
-- Agent Piro
hl.bind("SUPER + A", hl.dsp.exec_cmd("/home/migbert/.local/bin/openpiro"))

-- DMS IPC binds
hl.bind("CTRL + ALT + Delete", hl.dsp.exec_cmd("dms ipc call processlist focusOrToggle"))
hl.bind("CTRL + Print", hl.dsp.exec_cmd("dms screenshot full"))
hl.bind("Print", hl.dsp.exec_cmd("dms screenshot"))
hl.bind("SUPER + ALT + L", hl.dsp.exec_cmd("dms ipc call lock lock"))
hl.bind("SUPER + M", hl.dsp.exec_cmd("dms ipc call processlist focusOrToggle"))
hl.bind("SUPER + N", hl.dsp.exec_cmd("dms ipc call notifications toggle"))
hl.bind("SUPER + SHIFT + Slash", hl.dsp.exec_cmd("dms ipc call keybinds toggle hyprland"))
hl.bind("SUPER + TAB", hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"))
hl.bind("SUPER + V", hl.dsp.exec_cmd("dms ipc call clipboard toggle"))
hl.bind("SUPER + Y", hl.dsp.exec_cmd("dms ipc call dankdash wallpaper"))
hl.bind("SUPER + comma", hl.dsp.exec_cmd("dms ipc call settings focusOrToggle"))
hl.bind("SUPER + space", hl.dsp.exec_cmd("dms ipc call spotlight toggle"))
hl.bind("SUPER + ALT + P", hl.dsp.exec_cmd("dms ipc call powermenu toggle"))
hl.bind("SUPER + CTRL + N", hl.dsp.exec_cmd("dms ipc call notepad toggle"))
hl.bind("SUPER + CTRL + S", hl.dsp.exec_cmd("dms screenshot window"))

-- Media keys (locked + repeating)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("dms ipc call audio decrement 3"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute", hl.dsp.exec_cmd("dms ipc call audio micmute"), { locked = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("dms ipc call audio mute"), { locked = true })
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("dms ipc call mpris next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("dms ipc call mpris playPause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("dms ipc call mpris playPause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("dms ipc call mpris previous"), { locked = true })
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("dms ipc call audio increment 3"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("dms ipc call brightness decrement 5"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("dms ipc call brightness increment 5"), { locked = true, repeating = true })

-- Workspace switching: SUPER + [1-9]
for i = 1, 9 do
    hl.bind("SUPER + " .. i, hl.dsp.focus({ workspace = i }))
    hl.bind("SUPER + SHIFT + " .. i, hl.dsp.window.move({ workspace = i }))
end

-- Move to workspace: e-1 / e+1
hl.bind("SUPER + CTRL + I", hl.dsp.window.move({ workspace = "e-1" }))
hl.bind("SUPER + CTRL + U", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind("SUPER + CTRL + down", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind("SUPER + CTRL + mouse_down", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind("SUPER + CTRL + mouse_up", hl.dsp.window.move({ workspace = "e-1" }))

-- Workspace cycle
hl.bind("SUPER + I", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + Page_Down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + Page_Up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind("SUPER + U", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + SHIFT + Page_Down", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind("SUPER + SHIFT + Page_Up", hl.dsp.window.move({ workspace = "e-1" }))
hl.bind("SUPER + SHIFT + I", hl.dsp.window.move({ workspace = "e-1" }))
hl.bind("SUPER + SHIFT + U", hl.dsp.window.move({ workspace = "e+1" }))

-- Scroll through workspaces
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Resize active to exact 100%
hl.bind("SUPER + CTRL + F", hl.dsp.exec_cmd("hyprctl dispatch resizeactive exact 100%"))

-- Focus monitor
hl.bind("SUPER + CTRL + H", hl.dsp.exec_cmd("hyprctl dispatch focusmonitor l"))
hl.bind("SUPER + CTRL + J", hl.dsp.exec_cmd("hyprctl dispatch focusmonitor d"))
hl.bind("SUPER + CTRL + K", hl.dsp.exec_cmd("hyprctl dispatch focusmonitor u"))
hl.bind("SUPER + CTRL + L", hl.dsp.exec_cmd("hyprctl dispatch focusmonitor r"))
hl.bind("SUPER + CTRL + left", hl.dsp.exec_cmd("hyprctl dispatch focusmonitor l"))
hl.bind("SUPER + CTRL + right", hl.dsp.exec_cmd("hyprctl dispatch focusmonitor r"))

-- Focus window first/last
hl.bind("SUPER + End", hl.dsp.exec_cmd("hyprctl dispatch focuswindow last"))
hl.bind("SUPER + Home", hl.dsp.exec_cmd("hyprctl dispatch focuswindow first"))

-- Focus direction
hl.bind("SUPER + J", hl.dsp.focus({ direction = "d" }))
hl.bind("SUPER + K", hl.dsp.focus({ direction = "u" }))
hl.bind("SUPER + L", hl.dsp.focus({ direction = "r" }))
hl.bind("SUPER + left", hl.dsp.focus({ direction = "l" }))
hl.bind("SUPER + right", hl.dsp.focus({ direction = "r" }))
hl.bind("SUPER + down", hl.dsp.focus({ direction = "d" }))
hl.bind("SUPER + up", hl.dsp.focus({ direction = "u" }))

-- Move window to monitor
hl.bind("SUPER + SHIFT + CTRL + H", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:l"))
hl.bind("SUPER + SHIFT + CTRL + J", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:d"))
hl.bind("SUPER + SHIFT + CTRL + K", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:u"))
hl.bind("SUPER + SHIFT + CTRL + L", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:r"))
hl.bind("SUPER + SHIFT + CTRL + down", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:d"))
hl.bind("SUPER + SHIFT + CTRL + left", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:l"))
hl.bind("SUPER + SHIFT + CTRL + right", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:r"))
hl.bind("SUPER + SHIFT + CTRL + up", hl.dsp.exec_cmd("hyprctl dispatch movewindow mon:u"))

-- Move window direction
hl.bind("SUPER + SHIFT + J", hl.dsp.window.move({ direction = "d" }))
hl.bind("SUPER + SHIFT + K", hl.dsp.window.move({ direction = "u" }))
hl.bind("SUPER + SHIFT + L", hl.dsp.window.move({ direction = "r" }))
hl.bind("SUPER + SHIFT + H", hl.dsp.window.move({ direction = "l" }))
hl.bind("SUPER + SHIFT + down", hl.dsp.window.move({ direction = "d" }))
hl.bind("SUPER + SHIFT + left", hl.dsp.window.move({ direction = "l" }))
hl.bind("SUPER + SHIFT + right", hl.dsp.window.move({ direction = "r" }))
hl.bind("SUPER + SHIFT + up", hl.dsp.window.move({ direction = "u" }))

-- Resize active (repeating)
hl.bind("SUPER + SHIFT + equal", hl.dsp.exec_cmd("hyprctl dispatch resizeactive 0 10%"), { repeating = true })
hl.bind("SUPER + SHIFT + minus", hl.dsp.exec_cmd("hyprctl dispatch resizeactive 0 -10%"), { repeating = true })
hl.bind("SUPER + equal", hl.dsp.exec_cmd("hyprctl dispatch resizeactive 10% 0"), { repeating = true })
hl.bind("SUPER + minus", hl.dsp.exec_cmd("hyprctl dispatch resizeactive -10% 0"), { repeating = true })

-- Directional resize (bindd)
hl.bind("SUPER + code:20", hl.dsp.exec_cmd("hyprctl dispatch resizeactive -100 0"), { locked = true })
hl.bind("SUPER + code:21", hl.dsp.exec_cmd("hyprctl dispatch resizeactive 100 0"), { locked = true })

-- Mouse bindings
hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- App launchers
hl.bind("SUPER + B", hl.dsp.exec_cmd("brave-origin-beta"))
hl.bind("SUPER + F", hl.dsp.exec_cmd("nautilus"))
hl.bind("SUPER + Return", hl.dsp.exec_cmd("kitty"))

-- Special actions
hl.bind("SUPER + SHIFT + E", hl.dsp.exit())
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd("hyprctl dispatch dpms toggle"))
hl.bind("SUPER + R", hl.dsp.layout("togglesplit"))
hl.bind("SUPER + SHIFT + F", hl.dsp.exec_cmd("hyprctl dispatch fullscreen 0"))
hl.bind("SUPER + SHIFT + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + G", hl.dsp.group.toggle())
hl.bind("SUPER + bracketleft", hl.dsp.layout("preselect", "l"))
hl.bind("SUPER + bracketright", hl.dsp.layout("preselect", "r"))
hl.bind("SUPER + X", hl.dsp.window.close())
