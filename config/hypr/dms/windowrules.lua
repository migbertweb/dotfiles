-- ============================================
-- Window Rules (migrated from windowrules.conf)
-- ============================================

-- GNOME apps: rounded corners
hl.window_rule({
    match    = { class = "^(org%.gnome%.)" },
    rounding = 20,
})

-- Terminals and dev tools: tiled
hl.window_rule({
    match = { class = "^(org%.wezfurlong%.wezterm|gnome-control-center|pavucontrol|nm-connection-editor)$" },
    tile  = true,
})

-- Utility apps: floating
hl.window_rule({
    match = { class = "^(gnome-calculator|galculator|blueman-manager|xdg-desktop-portal|zoom)$" },
    float = true,
})

-- Firefox Picture-in-Picture: floating
hl.window_rule({
    match = { class = "^(firefox)$", title = "^(Picture%-in%-Picture)$" },
    float = true,
})

-- Image viewer: floating with size
hl.window_rule({
    match  = { class = "^(viewnior)$" },
    float  = true,
    size   = { 800, 600 },
    center = true,
})

-- Flameshot: floating with size
hl.window_rule({
    match  = { class = "^(flameshot)$" },
    float  = true,
    size   = { 600, 400 },
    center = true,
})

-- Pavucontrol: floating with size
hl.window_rule({
    match  = { class = "^(pavucontrol)$" },
    float  = true,
    size   = { 600, 400 },
    center = true,
})

-- Blueman-manager: floating with size
hl.window_rule({
    match  = { class = "^(blueman-manager)$" },
    float  = true,
    size   = { 800, 600 },
    center = true,
})

-- Transmission: floating with size
hl.window_rule({
    match  = { class = "^(transmission-gtk|transmission-qt)$" },
    float  = true,
    size   = { 900, 600 },
    center = true,
})

-- Megasync: floating centered
hl.window_rule({
    match  = { class = "^(nz%.co%.mega%.megasync)$" },
    float  = true,
    center = true,
})

-- Kitty floating: floating with size
hl.window_rule({
    match  = { class = "^(kitty-floating)$" },
    float  = true,
    size   = { 1280, 770 },
    center = true,
})

-- BotFather mini app: floating
hl.window_rule({
    match = { title = "^(Miniapp: BotFather)$" },
    float = true,
})

-- scrcpy: floating
hl.window_rule({
    match = { class = "^(scrcpy)$" },
    float = true,
})

-- Waydroid: workspace 9, floating with size
hl.window_rule({
    match     = { class = "^(Waydroid)$" },
    workspace = 9,
    float     = true,
    size      = { 1300, 900 },
})

-- AgentPiro: floating, size, and position
hl.window_rule({
    match = { title = "^(AgentPiro - Asistente Personal)$" },
    float = true,
    size  = { 700, 950 },
    move  = "100%-w-20 100%-h-20",
})

-- Workspace assignments
hl.window_rule({
    match     = { class = "^(kitty|alacritty|gnome-terminal|terminator|xterm)$" },
    workspace = 1,
    float     = false,
})

hl.window_rule({
    match     = { class = "^(brave-browser|google-chrome|firefox|brave-origin-beta)$" },
    workspace = 2,
})

hl.window_rule({
    match     = { class = "^(thunar|nautilus|dolphin|pcmanfm|nemo|org%.gnome%.Nautilus)$" },
    workspace = 3,
})

hl.window_rule({
    match     = { class = "^(antigravity|Antigravity|Code|vscodium|codium|sublime_text|gedit|kate|geany|mousepad)$" },
    workspace = 4,
})

hl.window_rule({
    match     = { class = "^(discord|org%.telegram%.desktop|signal|whatsapp-for-linux|element|com%.rtosta%.zapzap)$" },
    workspace = 5,
})

hl.window_rule({
    match     = { class = "^(resolve|kdenlive|org%.kde%.kdenlive|pavucontrol|blueman-manager|gnome-control-center|systemsettings)$" },
    workspace = 6,
})

hl.window_rule({
    match      = { class = "^(VirtualBox)$" },
    workspace  = 7,
    float      = false,
    fullscreen = 1,
})

hl.window_rule({
    match     = { class = "^(VirtualBox|com%.github%.th_ch%.youtube_music|org%.inkscape%.Inkscape)$" },
    workspace = 7,
})

hl.window_rule({
    match     = { class = "^(gimp|inkscape|Audacity|obsidian)$" },
    workspace = 8,
})

hl.window_rule({
    match     = { class = "^(com%.obsproject%.Studio|steam)$" },
    workspace = 9,
})
