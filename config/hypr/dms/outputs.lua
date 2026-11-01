-- ============================================
-- MONITORES — Configuración de pantallas
-- Migrado desde: dms/outputs.conf
-- ============================================

-- Monitor externo HDMI (derecha del principal)
hl.monitor({
    output   = "HDMI-A-2",
    mode     = "1920x1080@60.000",
    position = "1920x0",         -- a la derecha del eDP-1
    scale    = 1,
    vrr      = 0,                -- VRR desactivado en este monitor
})

-- Pantalla principal del laptop (interna)
hl.monitor({
    output   = "eDP-1",
    mode     = "1920x1080@60.020",
    position = "0x0",            -- esquina superior izquierda
    scale    = 1,
    vrr      = 0,
    bitdepth = 10,               -- profundidad de color 10-bit
})

-- Monitor DisplayPort (misma posición que HDMI, alternativo)
hl.monitor({
    output   = "DP-1",
    mode     = "preferred",      -- resolución y refresco preferidos
    position = "1920x0",
    scale    = 1,
    vrr      = 0,
    bitdepth = 10,
})
