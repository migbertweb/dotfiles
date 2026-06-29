#!/bin/bash
#
# wallpaper-animado.sh - Fondos animados con mpvpaper (Hyprland/Wayland)
# Rotación secuencial estricta: videos 01.mp4 → 46.mp4, sin repetición.
# Al llegar al 46 reinicia desde el 01.

WALLPAPER_DIR="$HOME/Imágenes/wallpapers/videos/"
FRAME_PATH="/home/migbert/Imágenes/color-fondo-video/wallpaper_frame.png"
STATE_FILE="$HOME/.cache/wallpaper_animado_index"
TIME=120
TOTAL=46

sleep 5

while true; do
    # --- Leer/siguiente índice (1-based) ---
    if [[ -f "$STATE_FILE" ]]; then
        INDEX=$(<"$STATE_FILE")
    else
        INDEX=1
    fi

    # Validar rango
    if [[ $INDEX -lt 1 ]] || [[ $INDEX -gt $TOTAL ]]; then
        INDEX=1
    fi

    # Siguiente para el monitor secundario (INDEX+1, wrap)
    INDEX2=$(( INDEX % TOTAL + 1 ))

    # Formatear nombres
    PAD1=$(printf "%02d" "$INDEX")
    PAD2=$(printf "%02d" "$INDEX2")
    VIDEO1="$WALLPAPER_DIR/$PAD1.mp4"
    VIDEO2="$WALLPAPER_DIR/$PAD2.mp4"

    # Guardar el índice del secundario para la próxima ronda
    echo "$INDEX2" > "$STATE_FILE"

    # --- Validar que existe ---
    if [[ ! -f "$VIDEO1" ]]; then
        echo "Error: $VIDEO1 no encontrado. Se reintenta en 10s."
        sleep 10
        continue
    fi

    # --- Aplicar wallpapers ---
    pkill -x mpvpaper 2>/dev/null

    # Monitor principal
    mpvpaper eDP-1 -n "main" \
      -o "no-audio loop loop-playlist=inf hwdec=auto gpu-context=wayland profile=low-latency interpolation=no scale=bilinear dscale=bilinear cscale=bilinear no-config really-quiet" \
      "$VIDEO1" &

    # Extraer frame para sincronía de colores
    ffmpeg -i "$VIDEO1" -vframes 1 "$FRAME_PATH" -y 2>/dev/null
    dms ipc wallpaper setFor 'eDP-1' "$FRAME_PATH"

    # Monitor secundario (si está conectado)
    if hyprctl monitors | grep -q "HDMI-A-2"; then
        [[ ! -f "$VIDEO2" ]] && VIDEO2="$VIDEO1"
        mpvpaper HDMI-A-2 -n "secondary" \
          -o "no-audio loop loop-playlist=inf hwdec=auto gpu-context=wayland profile=low-latency" \
          "$VIDEO2" &
    fi

    sleep "$TIME"
done
