-- ============================================
-- CURSOR — Tema, tamaño y comportamiento
-- Migrado desde: dms/cursor.conf
-- ============================================

-- Tema de cursor (íconos del puntero)
hl.env("HYPRCURSOR_THEME", "Qogirr-Dark")
hl.env("XCURSOR_THEME",    "Qogirr-Dark")

-- Tamaño del cursor (px)
hl.env("HYPRCURSOR_SIZE",  "24")
hl.env("XCURSOR_SIZE",     "24")

hl.config({
    cursor = {
        hide_on_key_press = true,   -- ocultar cursor al escribir
        hide_on_touch     = true,   -- ocultar cursor al usar touch
        inactive_timeout  = 2,      -- segundos para ocultar cursor inactivo
    },
})
