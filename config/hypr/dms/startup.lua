-- ============================================
-- AUTOSTART — Aplicaciones al iniciar sesión
-- Migrado desde: dms/startup.conf
-- ============================================
-- En Lua, exec-once → hl.on("hyprland.start", ...)
-- hl.exec_cmd() lanza procesos asíncronos (no necesita & al final)

hl.on("hyprland.start", function()
    -- Restablecer portales XDG (screenshare, file picker)
    hl.exec_cmd("~/.config/hypr/scripts/restart-portals.sh")

    -- Sincronizar variables de entorno con systemd
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")

    -- Iniciar servicios de sesión systemd (barra, wallpaper, etc.)
    hl.exec_cmd("systemctl --user start hyprland-session.target")

    -- Agente de autenticación polkit (contraseñas en GUI)
    hl.exec_cmd("/usr/lib/polkit-gnome/polkit-gnome-authentication-agent-1")

    -- Nextcloud en segundo plano (sincronización de archivos)
    hl.exec_cmd("/usr/bin/nextcloud --background")
    
    -- KDE Connect (integración con el teléfono)
    hl.exec_cmd("kdeconnect-indicator")

    -- KDE Connect (integración con el teléfono)
    hl.exec_cmd("dcal run -d --hidden")

    hl.exec_cmd("sleep 8 && hermes desktop")
end)
