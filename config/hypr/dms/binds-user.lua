-- Your keybinds. dms setup never overwrites this file.
-- Loaded after binds.lua: binding a stock key here replaces it, hl.unbind("SUPER + X") frees it.
-- Saving in the DMS keybind editor rewrites this file and keeps only hl.bind/hl.unbind lines.

hl.unbind("SUPER + 0")
hl.bind("SUPER + 0", hl.dsp.exec_cmd("dms ipc call whisperer toggle"), { description = "Whisperer" })
hl.unbind("SUPER + space")
hl.bind("SUPER + space", hl.dsp.exec_cmd("sh -c \"dms ipc call spotlight toggle\""), { description = "spotligth" })
-- Capturas: omasnap (reemplaza al capturador de DMS)
hl.unbind("Print")
hl.bind("Print", hl.dsp.exec_cmd("omasnap"), { description = "Screenshot" })
hl.unbind("ALT + CTRL + Print")
hl.bind("ALT + CTRL + Print", hl.dsp.exec_cmd("omasnap"), { description = "Screenshot" })
hl.unbind("CTRL + Print")
hl.bind("CTRL + Print", hl.dsp.exec_cmd("omasnap --capture-fullscreen"), { description = "Screenshot fullscreen" })
hl.unbind("SUPER + CTRL + S")
hl.bind("SUPER + CTRL + S", hl.dsp.exec_cmd("omasnap --capture-window"), { description = "Screenshot window" })
hl.unbind("SUPER + Print")
hl.bind("SUPER + Print", hl.dsp.exec_cmd("omasnap --scroll"), { description = "Screenshot scroll" })
hl.unbind("SUPER + SHIFT + Print")
hl.bind("SUPER + SHIFT + Print", hl.dsp.exec_cmd("omasnap --capture-fullscreen"), { description = "Screenshot fullscreen" })
hl.unbind("SUPER + Semicolon")
hl.unbind("CTRL + SHIFT + space")
hl.bind("CTRL + SHIFT + space", hl.dsp.global("com.nousresearch.hermes:23CDD4BE29B01D46103C031C93C1CF6E-Ctrl+Shift+Space"), { description = "Hermes shortcut: Ctrl+Shift+Space" })
