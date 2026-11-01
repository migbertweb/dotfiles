-- ============================================
-- CONFIGURACIÓN PRINCIPAL DE HYPRLAND (Lua)
-- Migrado desde: hyprland.conf
-- Ubicación:     ~/.config/hypr/lua/hyprland.lua
-- Para probar:   Hyprland --config ~/.config/hypr/lua/hyprland.lua
-- Wiki:          https://wiki.hypr.land/Configuring/Start/
-- ============================================

-- ==================
-- VARIABLES DE ENTORNO
-- ==================
-- Definen el entorno gráfico y las rutas del sistema
-- necesarias para que aplicaciones KDE/Qt funcionen correctamente

hl.env("XDG_SESSION_TYPE",     "wayland")
hl.env("XDG_CURRENT_DESKTOP",  "Hyprland")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")                 -- tema Qt
hl.env("XDG_SESSION_DESKTOP",  "KDE")                   -- compatibilidad KDE
hl.env("DESKTOP_SESSION",      "KDE")
hl.env("KDE_SESSION_VERSION",  "6")
hl.env("XDG_DATA_DIRS",        "/usr/share:/usr/local/share:/home/migbert/.local/share")
hl.env("XDG_CONFIG_DIRS",      "/etc/xdg:/home/migbert/.config")

-- ==================
-- TECLADO Y TOUCHPAD
-- ==================

hl.config({
    input = {
        kb_layout     = "br",         -- distribución brasileña ABNT2
        kb_variant    = "abnt2",
        kb_model      = "thinkpad",
        sensitivity   = 0.6,          -- sensibilidad del puntero (-1.0 a 1.0)
        scroll_method = "2fg",        -- scroll con dos dedos
        repeat_rate   = 35,           -- velocidad de repetición de teclas
        repeat_delay  = 200,          -- retraso antes de repetir (ms)
        touchpad = {
            natural_scroll       = false,   -- scroll natural (como macOS)
            clickfinger_behavior = true,    -- clic con dos dedos = botón derecho
        },
    },
})

-- ==================
-- ANIMACIONES
-- ==================

hl.config({
    animations = {
        enabled = true,    -- interruptor maestro de animaciones
    },
})

-- Curvas de aceleración (Bézier cúbicas)
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}        } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}     } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}      } })

-- Animaciones del árbol (speed en decisegundos: 10 = 1s)
hl.animation({ leaf = "global",         enabled = true, speed = 10,    bezier = "default" })
hl.animation({ leaf = "border",         enabled = true, speed = 5.39,  bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",        enabled = true, speed = 4.79,  bezier = "easeOutQuint" })
hl.animation({ leaf = "windowsIn",      enabled = true, speed = 4.1,   bezier = "easeOutQuint", style = "popin 87%" })
hl.animation({ leaf = "windowsOut",     enabled = true, speed = 1.49,  bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",         enabled = true, speed = 1.73,  bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",        enabled = true, speed = 1.46,  bezier = "almostLinear" })
hl.animation({ leaf = "fade",           enabled = true, speed = 3.03,  bezier = "quick" })
hl.animation({ leaf = "layers",         enabled = true, speed = 3.81,  bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",       enabled = true, speed = 4,     bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",      enabled = true, speed = 1.5,   bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",   enabled = true, speed = 1.79,  bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut",  enabled = true, speed = 1.39,  bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",     enabled = true, speed = 1.94,  bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",   enabled = true, speed = 1.21,  bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut",  enabled = true, speed = 1.94,  bezier = "almostLinear", style = "fade" })

-- ==================
-- MISCELÁNEA
-- ==================

hl.config({
    misc = {
        disable_hyprland_logo    = true,   -- ocultar logo amarillo al iniciar
        disable_splash_rendering = true,   -- ocultar pantalla de carga
        vrr                      = true,   -- Variable Refresh Rate (FreeSync/G-Sync)
    },
})

-- ==================
-- REGLAS DE CAPAS (Layer Rules)
-- ==================
-- Afectan barras, wallpapers, launchers (no ventanas)

hl.layer_rule({
    match   = { namespace = "^(quickshell)$" },
    no_anim = true,    -- sin animaciones para quickshell (evita glitches)
})

-- ==================
-- MÓDULOS — Archivos de configuración complementarios
-- ==================
-- require() reemplaza al antiguo source =
-- La ruta es relativa a este archivo (lua/)

require("colors")        -- esquema de colores
require("outputs")       -- configuración de monitores
require("layout")        -- gaps, bordes, redondeo
require("cursor")        -- tema y comportamiento del cursor
require("startup")       -- aplicaciones de inicio automático
require("binds")         -- atajos de teclado
require("windowrules")   -- reglas de ventanas y workspaces
