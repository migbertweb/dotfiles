-- ============================================
-- Window Rules (migrado desde dms/windowrules.conf)
-- ============================================

-- ========== REGLAS GLOBALES ==========

-- GNOME apps: esquinas redondeadas
hl.window_rule({
    match    = { class = "^(org\\.gnome\\.)" },
    rounding = 20,
})

-- Terminales y herramientas: en tile
hl.window_rule({
    match = { class = "^(org\\.wezfurlong\\.wezterm|gnome-control-center|pavucontrol|nm-connection-editor)$" },
    tile  = true,
})

-- ========== VENTANAS FLOTANTES SIMPLES ==========

hl.window_rule({
    match     = { class = "^(gnome-calculator|galculator|blueman-manager|xdg-desktop-portal|zoom)$" },
    float     = true,
    animation = "popin",
})

-- Firefox Picture-in-Picture
hl.window_rule({
    match = { class = "^(firefox)$", title = "^(Picture-in-Picture)$" },
    float = true,
})

-- KDE Connect daemon
hl.window_rule({
    match     = { class = "^(org\\.kde\\.kdeconnect\\.daemon)$" },
    float     = true,
    animation = "popin",
})

-- ========== VENTANAS FLOTANTES CON DIMENSIONES ==========

-- Viewnior
hl.window_rule({
    match     = { class = "^(viewnior)$" },
    float     = true,
    animation = "slide",
    size      = { 800, 600 },
    center    = true,
})

-- Flameshot
hl.window_rule({
    match     = { class = "^(flameshot)$" },
    float     = true,
    animation = "gnomed",
    size      = { 600, 400 },
    center    = true,
})

-- Pavucontrol
hl.window_rule({
    match     = { class = "^(pavucontrol)$" },
    float     = true,
    animation = "popin",
    size      = { 600, 400 },
    center    = true,
})

-- Blueman-manager
hl.window_rule({
    match     = { class = "^(blueman-manager)$" },
    float     = true,
    animation = "slide",
    size      = { 800, 600 },
    center    = true,
})

-- Transmission
hl.window_rule({
    match     = { class = "^(transmission-gtk|transmission-qt)$" },
    float     = true,
    animation = "gnomed",
    size      = { 900, 600 },
    center    = true,
})

-- Megasync
hl.window_rule({
    match     = { class = "^(nz\\.co\\.mega\\.megasync)$" },
    float     = true,
    animation = "popin",
    center    = true,
})

-- Kitty floating
hl.window_rule({
    match     = { class = "^(kitty-floating)$" },
    float     = true,
    animation = "slide",
    size      = { 1280, 770 },
    center    = true,
})

-- BotFather mini app
hl.window_rule({
    match     = { title = "^(Miniapp: BotFather)$" },
    float     = true,
    animation = "gnomed",
})

-- scrcpy
hl.window_rule({
    match     = { class = "^(scrcpy)$" },
    float     = true,
    animation = "popin",
})

-- Waydroid
hl.window_rule({
    match     = { class = "^(Waydroid)$" },
    workspace = 9,
    float     = true,
    animation = "slide",
    size      = { 1300, 900 },
})

-- Viernes Chat (Hermes floating window)
hl.window_rule({
    match     = { title = "^(Viernes Chat)$" },
    float     = true,
    center    = false,
    size      = { 700, 900 },
    move      = { 1210, 120 },
    pin       = true,
    animation = "slide",
    opacity   = "0.90",
})

-- Picture-in-Picture global
hl.window_rule({
    match     = { title = "^(Picture-in-Picture)$" },
    float     = true,
    center    = false,
    pin       = true,
    animation = "slide",
    opacity   = "1",
})

-- ========== ASIGNACIONES DE WORKSPACE ==========

-- Workspace 1: Terminales
hl.window_rule({
    match     = { class = "^(kitty|alacritty|gnome-terminal|terminator|xterm)$" },
    float     = false,
    workspace = 1,
    animation = "gnomed",
})

-- Workspace 2: Navegadores
hl.window_rule({
    match     = { class = "^(brave-browser|google-chrome|firefox|helium|helium-browser|brave-origin-beta|zen)$" },
    workspace = 2,
    animation = "popin",
})

-- Workspace 3: Gestores de archivos
hl.window_rule({
    match     = { class = "^(thunar|nautilus|dolphin|pcmanfm|nemo|org\\.gnome\\.Nautilus)$" },
    workspace = 3,
    opacity   = "0.95",
    animation = "slide",
})

-- Workspace 4: Editores / IDEs
hl.window_rule({
    match     = { class = "^(antigravity|Antigravity|Code|vscodium|codium|sublime_text|gedit|kate|geany|mousepad)$" },
    workspace = 4,
    opacity   = "0.95",
    animation = "gnomed",
})

-- Workspace 5: Mensajería
hl.window_rule({
    match     = { class = "^(discord|org\\.telegram\\.desktop|signal|whatsapp-for-linux|element|com\\.rtosta\\.zapzap|org\\.mozilla\\.Thunderbird)$" },
    workspace = 5,
    animation = "popin",
})

-- Workspace 6: Multimedia / herramientas
hl.window_rule({
    match     = { class = "^(resolve|kdenlive|org\\.kde\\.kdenlive|pavucontrol|blueman-manager|gnome-control-center|systemsettings|Hermes)$" },
    workspace = 6,
    animation = "slide",
})

-- Workspace 7: VirtualBox (fullscreen)
hl.window_rule({
    match      = { class = "^(VirtualBox)$" },
    workspace  = 7,
    float      = false,
    fullscreen = 1,
    animation  = "gnomed",
})

-- Workspace 7: YouTube Music / Inkscape
hl.window_rule({
    match     = { class = "^(VirtualBox|com\\.github\\.th_ch\\.youtube_music|org\\.inkscape\\.Inkscape)$" },
    workspace = 7,
    animation = "popin",
})

-- Workspace 8: Edición avanzada
hl.window_rule({
    match     = { class = "^(gimp|inkscape|Audacity|obsidian)$" },
    workspace = 8,
    animation = "slide",
})

-- Workspace 9: OBS Studio / Steam
hl.window_rule({
    match     = { class = "^(com\\.obsproject\\.Studio|steam)$" },
    workspace = 9,
    animation = "gnomed",
})
