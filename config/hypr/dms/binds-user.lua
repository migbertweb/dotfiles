-- DMS user keybind overrides (edit via Control Center or dms; do not remove this header)

hl.unbind("SUPER + 0")
hl.bind("SUPER + 0", hl.dsp.exec_cmd("dms ipc call whisperer toggle"), { description = "Whisperer" })
