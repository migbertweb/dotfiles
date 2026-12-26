-- DMS Window Rules — managed by Dux Shell
-- Do not edit manually; changes may be overwritten

-- DMS-RULE: id=dms_rule_0, name=
hl.window_rule({ match = { class = "^(org\\.gnome\\.)" }, rounding = 20 })

-- DMS-RULE: id=dms_rule_1, name=
hl.window_rule({ match = { class = "^(org\\.wezfurlong\\.wezterm|gnome-control-center|pavucontrol|nm-connection-editor)$" }, tile = true })

-- DMS-RULE: id=dms_rule_2, name=
hl.window_rule({ match = { class = "^(gnome-calculator|galculator|blueman-manager|xdg-desktop-portal|zoom)$" }, float = true })

-- DMS-RULE: id=dms_rule_3, name=
hl.window_rule({ match = { class = "^(firefox)$", title = "^(Picture-in-Picture)$" }, float = true })

-- DMS-RULE: id=dms_rule_4, name=
hl.window_rule({ match = { class = "^(org\\.kde\\.kdeconnect\\.daemon)$" }, float = true })

-- DMS-RULE: id=dms_rule_5, name=
hl.window_rule({ match = { class = "^(viewnior)$" }, float = true, size = { 800, 600 } })

-- DMS-RULE: id=dms_rule_6, name=
hl.window_rule({ match = { class = "^(flameshot)$" }, float = true, size = { 600, 400 } })

-- DMS-RULE: id=dms_rule_7, name=
hl.window_rule({ match = { class = "^(pavucontrol)$" }, float = true, size = { 600, 400 } })

-- DMS-RULE: id=dms_rule_8, name=
hl.window_rule({ match = { class = "^(blueman-manager)$" }, float = true, size = { 800, 600 } })

-- DMS-RULE: id=dms_rule_9, name=
hl.window_rule({ match = { class = "^(transmission-gtk|transmission-qt)$" }, float = true, size = { 900, 600 } })

-- DMS-RULE: id=dms_rule_10, name=
hl.window_rule({ match = { class = "^(nz\\.co\\.mega\\.megasync)$" }, float = true })

-- DMS-RULE: id=dms_rule_11, name=
hl.window_rule({ match = { class = "^(kitty-floating)$" }, float = true, size = { 1280, 770 } })

-- DMS-RULE: id=dms_rule_12, name=
hl.window_rule({ match = { title = "^(Miniapp: BotFather)$" }, float = true })

-- DMS-RULE: id=dms_rule_13, name=
hl.window_rule({ match = { class = "^(scrcpy)$" }, float = true })

-- DMS-RULE: id=dms_rule_14, name=
hl.window_rule({ match = { class = "^(Waydroid)$" }, float = true, size = { 1300, 900 }, workspace = "9" })

-- DMS-RULE: id=dms_rule_15, name=
hl.window_rule({ match = { title = "^(Viernes Chat)$" }, float = true, pin = true, opacity = 0.9, size = { 700, 900 }, move = { 1210, 120 } })

-- DMS-RULE: id=dms_rule_16, name=
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" }, float = true, pin = true, opacity = 1 })

-- DMS-RULE: id=dms_rule_17, name=
hl.window_rule({ match = { class = "^(kitty|alacritty|gnome-terminal|terminator|xterm)$" }, workspace = "1" })

-- DMS-RULE: id=dms_rule_18, name=
hl.window_rule({ match = { class = "^(brave-browser|google-chrome|firefox|helium|helium-browser|brave-origin-beta|zen)$" }, workspace = "2" })

-- DMS-RULE: id=dms_rule_19, name=
hl.window_rule({ match = { class = "^(thunar|nautilus|dolphin|org.kde.dolphin|pcmanfm|nemo|org\\.gnome\\.Nautilus)$" }, opacity = 0.95, workspace = "3" })

-- DMS-RULE: id=dms_rule_20, name=
hl.window_rule({ match = { class = "^(antigravity|Antigravity|Code|vscodium|codium|sublime_text|gedit|kate|geany|mousepad)$" }, opacity = 0.95, workspace = "4" })

-- DMS-RULE: id=dms_rule_21, name=
hl.window_rule({ match = { class = "^(discord|org\\.telegram\\.desktop|org.cutwire.Drift|signal|whatsapp-for-linux|org.gnome.Papers|element|com\\.rtosta\\.zapzap|org\\.mozilla\\.Thunderbird)$" }, workspace = "5" })

-- DMS-RULE: id=dms_rule_22, name=
hl.window_rule({ match = { class = "^(resolve|kdenlive|org\\.kde\\.kdenlive|pavucontrol|blueman-manager|gnome-control-center|systemsettings|Hermes)$" }, workspace = "6" })

-- DMS-RULE: id=dms_rule_23, name=
hl.window_rule({ match = { class = "^(VirtualBox Machine)$" }, fullscreen = true, workspace = "9" })

-- DMS-RULE: id=dms_rule_24, name=
hl.window_rule({ match = { class = "^(VirtualBox|ai.storyteller.pdfcraft|ai.storyteller.photocraft|com\\.github\\.th_ch\\.youtube_music|org\\.inkscape\\.Inkscape)$" }, workspace = "7" })

-- DMS-RULE: id=dms_rule_25, name=
hl.window_rule({ match = { class = "^(gimp|inkscape|Audacity|obsidian|app.heronite.Heronite)$" }, workspace = "8" })

-- DMS-RULE: id=dms_rule_26, name=
hl.window_rule({ match = { class = "^(com\\.obsproject\\.Studio|steam|steam-rom-manager|com.nousresearch.hermes)$" }, workspace = "9" })

-- DMS-RULE: id=dms-window-opaque, name=DMS Window Opaque
hl.window_rule({ match = { class = "^(dev\\.duxlabs\\.shell|com\\.danklinux\\.dms)$" }, opaque = true })

-- Firefox siempre en el monitor externo (2º monitor, DP-2)
hl.window_rule({ match = { class = "^(firefox)$" }, monitor = "DP-2" })
