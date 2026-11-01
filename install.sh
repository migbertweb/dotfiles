#!/bin/sh

# ╔════════════════════════════════════╗
# ║     Instalador de Dotfiles con     ║
# ║         Stow - por migbert         ║
# ╚════════════════════════════════════╝

# ───── 🎨 Colores ─────
CRE=$(tput setaf 1)   # Rojo
CYE=$(tput setaf 3)   # Amarillo
CGR=$(tput setaf 2)   # Verde
CBL=$(tput setaf 4)   # Azul
BLD=$(tput bold)      # Negrita
CNC=$(tput sgr0)      # Reset

# ───── 📁 Variables ─────
DOTFILES_DIR="$HOME/dotfiles"
ERROR_LOG="$HOME/dotfiles_install_error.log"

# ───── 📄 Inicializar logging global ─────
LOGFILE="$HOME/installer_log_$(date +%Y%m%d-%H%M%S).log"

# Borrar log de errores previo si existe
rm -f "$ERROR_LOG"

# Redirigir toda la salida (stdout y stderr) al log y a la pantalla al mismo tiempo
exec > >(tee -a "$LOGFILE") 2>&1

ok() {
    printf "\e[32m[✔] %s\e[0m\n" "$*"
}

skip() {
    printf "\e[33m[⏭] %s\e[0m\n" "$*"
}

fail() {
    printf "\e[31m[✖] %s\e[0m\n" "$*"
}
# ───── 🖼 Logo ─────
logo() {

  local text="${1:?}"
  echo -en "


███╗   ███╗██╗ ██████╗ ██████╗ ███████╗██████╗ ████████╗
████╗ ████║██║██╔════╝ ██╔══██╗██╔════╝██╔══██╗╚══██╔══╝
██╔████╔██║██║██║  ███╗██████╔╝█████╗  ██████╔╝   ██║   
██║╚██╔╝██║██║██║   ██║██╔══██╗██╔══╝  ██╔══██╗   ██║   
██║ ╚═╝ ██║██║╚██████╔╝██████╔╝███████╗██║  ██║   ██║   
╚═╝     ╚═╝╚═╝ ╚═════╝ ╚═════╝ ╚══════╝╚═╝  ╚═╝   ╚═╝   
                                                        
    Mis Dotfiles\n\n"
  printf   "${BLD}${CRE}[ ${CYE}${text} ${CRE}]${CNC}\n\n"
}

# ───── ⚠️ Registrar errores ─────
log_error() {
    msg=$1
    ts=$(date +"%F %T")
    echo "[${ts}] ERROR: $msg" >> "$ERROR_LOG"
    echo "${CRE}${BLD}ERROR:${CNC} $msg" >&2
}

# ───── 🧾 Resultados por sección ─────
SUMMARY=""
add_summary() {
    local status="$1"  # ✔, ❌, ⚠
    local label="$2"   # Descripción
    SUMMARY="${SUMMARY}${status} ${label}\n"
}

# ───── ✅ Verificaciones iniciales ─────
initial_checks() {
    if [ "$(id -u)" = 0 ]; then
        log_error "No ejecutes este script como root."
        exit 1
    fi
    if [ ! -d "$DOTFILES_DIR" ]; then
        log_error "No se encontró el directorio '$DOTFILES_DIR'."
        exit 1
    fi
        # Verificar directorio HOME
    if [ "$PWD" != "$HOME" ]; then
        log_error "El script debe ejecutarse desde el directorio HOME."
        exit 1
    fi
    # Verificar conexión a internet
    if ! ping -q -c 1 -W 1 8.8.8.8 >/dev/null 2>&1; then
        log_error "No se detectó conexión a internet."
        exit 1
    fi
}

# ───── 🔍 Verifica si un paquete está instalado ─────
is_installed() {
    pacman -Q "$1" >/dev/null 2>&1
}

# ───── 📦 Instalar dependencias con validación ─────
install_dependencies() {
    clear
    logo "Instalando paquetes necesarios desde los repositorios oficiales..."
    sleep 1

    # Actualizar mirrors si reflector está instalado
    if is_installed reflector; then
        printf "%b\n" "${BLD}${CGR}Actualizando lista de mirrors con reflector...${CNC}"
        sudo reflector --verbose --age 12 --fastest 10 --score 10 --protocol https \
                       --latest 5 --sort rate --save /etc/pacman.d/mirrorlist
        sudo pacman -Syy
    else
        printf "%b\n" "${BLD}${CYE}Reflector no está instalado. Saltando actualización de mirrors...${CNC}"
    fi

    # Lista de paquetes necesarios
    dependencies="btop bitwarden viewnior conky google-chrome gimp inkscape thunderbird qt5ct qt6ct qt6-virtualkeyboard qt5-virtualkeyboard tlp tlp-rdw tlpui ethtool kdegraphics-thumbnailers acpi acpid xprintidle docker docker-compose php php-sqlite php-pgsql os-prober nextcloud-client vlc vlc-plugins-all syncthing obs-studio telegram-desktop kdenlive stow ripgrep fastfetch udiskie ffmpegthumbnailer unrar p7zip zip unzip lrzip sed curl lazygit dex eza bluez bluez-utils polkit-gnome gnome-keyring seahorse ranger tldr zoxide fd xclip lxappearance jq xdg-desktop-portal ffmpeg xdg-desktop-portal-gtk xorg-xwininfo bat brightnessctl zram-generator file-roller gparted rsync less filelight kdeconnect plymouth snapper snap-pac transmission-gtk virtualbox virtualbox-guest-iso btrfs-assistant nautilus zen-browser-bin sddm kitty firefox"

    printf "\n%b\n\n" "${BLD}${CBL}Verificando paquetes requeridos...${CNC}"
    sleep 1

    # Buscar paquetes faltantes
    missing_pkgs=""
    for pkg in $dependencies; do
        if ! is_installed "$pkg"; then
            missing_pkgs="$missing_pkgs $pkg"
            printf "  %b %b\n" "${BLD}${CYE}✘ $pkg${CNC}" "${CRE}(no instalado)${CNC}"
        else
            printf "  %b %b\n" "${BLD}${CGR}✔ $pkg${CNC}" "${CBL}(ya instalado)${CNC}"
        fi
    done

    # Instalar si hay paquetes faltantes
    if [ -n "$missing_pkgs" ]; then
        total=$(echo "$missing_pkgs" | wc -w)
        printf "\n%b %s\n\n" "${BLD}${CYE}Instalando $total paquetes faltantes...${CNC}" "$missing_pkgs"

        if sudo pacman -S --noconfirm $missing_pkgs 2>&1 | tee -a "$ERROR_LOG" >/dev/null; then
            failed=""
            for pkg in $missing_pkgs; do
                is_installed "$pkg" || failed="$failed $pkg"
            done

            if [ -z "$failed" ]; then
                printf "%b\n\n" "${BLD}${CGR}✅ ¡Todos los paquetes fueron instalados correctamente!${CNC}"
            else
                fail_count=$(echo "$failed" | wc -w)
                printf "%b\n" "${BLD}${CRE}❌ Fallaron $fail_count paquetes:${CNC}"
                printf "  %s\n" "$failed"
            fi
        else
            log_error "Error crítico al instalar: $missing_pkgs"
            printf "%b\n" "${BLD}${CRE}⚠️ Falló la instalación. Revisa el archivo de log.${CNC}"
            return 1
        fi
    else
        printf "\n%b\n" "${BLD}${CGR}✅ Todos los paquetes ya están instalados.${CNC}"
    fi

    sleep 2
}

# ───── 🛡️ Instalar dependencias desde AUR ─────
install_aur_packages() {
    logo "Instalando dependencias AUR"

    local aur_dependencias=("python-validity" "youtube-music-bin" "redhat-fonts")  # <- Agrega aquí los paquetes que quieras

    for pkg in "${aur_dependencias[@]}"; do
        if is_installed "$pkg"; then
            echo "${CGR}✔ $pkg ya está instalado.${CNC}"
            add_summary "✔" "$pkg ya presente, omitiendo instalación"
        else
            echo "${CBL}🔍 Instalando paquete '$pkg' desde AUR...${CNC}"
            if paru -S --noconfirm --skipreview "$pkg" >>"$ERROR_LOG" 2>&1; then
                echo "${CGR}✔ $pkg instalado correctamente.${CNC}"
                add_summary "✔" "$pkg instalado desde AUR"
            else
                log_error "❌ Error al instalar $pkg con paru"
                add_summary "❌" "Fallo al instalar $pkg desde AUR"
            fi
        fi
    done
}


# ───── 📥 Clonar dotfiles desde un repositorio ─────
clone_dotfiles() {
    clear
    logo "Descargando Dotfiles..."

    # Cambia esta URL por la de tu repositorio personal
    repo_url="https://github.com/migbertweb/dotfiles"
    repo_dir="$HOME/dotfiles"
    timestamp=$(date +"%Y%m%d-%H%M%S")
    sleep 1

    # Si ya existe el directorio, hacer backup
    if [ -d "$repo_dir" ]; then
        backup_dir="${repo_dir}_respaldo_$timestamp"
        printf "%b\n" "${BLD}${CYE}Directorio existente encontrado.${CNC}"
        printf "%b\n" "${BLD}${CYE}Moviendo '$repo_dir' a '${CBL}${backup_dir}${CNC}'"
        mv -v "$repo_dir" "$backup_dir"
    fi

    # Clonar desde el repositorio
    printf "%b\n" "${BLD}${CBL}Clonando desde: ${repo_url}${CNC}"
    if git clone --depth=1 "$repo_url" "$repo_dir" >> "$ERROR_LOG" 2>&1; then
        printf "%b\n\n" "${BLD}${CGR}✅ Dotfiles clonados correctamente en '$repo_dir'${CNC}"
    else
        log_error "Fallo al clonar el repositorio: $repo_url"
        printf "%b\n" "${BLD}${CRE}❌ Error al clonar. Revisa el log: ${CYE}$ERROR_LOG${CNC}"
        return 1
    fi

    sleep 2
}

# ───── 🗃️ Respaldar configuraciones existentes ─────
backup_existing_config() {
    clear
    logo "Respaldando configuraciones existentes..."

    fecha=$(date +%Y%m%d-%H%M%S)
    backup_folder="$HOME/.dotfiles_backup_$fecha"
    mkdir -p "$backup_folder" 2>> "$ERROR_LOG"

    printf "%b\n\n" "${BLD}${CYE}Directorio de respaldo: ${CBL}$backup_folder${CNC}"
    sleep 1

    # ── Función interna para mover ──
    backup_item() {
        tipo=$1
        ruta=$2
        nombre=$3

        existe=0
        [ "$tipo" = "d" ] && [ -d "$ruta" ] && existe=1
        [ "$tipo" = "f" ] && [ -f "$ruta" ] && existe=1

        if [ "$existe" -eq 1 ]; then
            if mv "$ruta" "$backup_folder/${nombre}_${fecha}" 2>> "$ERROR_LOG"; then
                printf " %b%s %s✔ Copia realizada%s\n" "$BLD" "$nombre" "$CGR" "$CNC"
            else
                log_error "Error al respaldar: $nombre"
                printf " %b%s %s✘ Fallo al copiar%s\n" "$BLD$CRE" "$nombre" "$CYE" "$CNC"
            fi
        else
            printf " %b%s %s(no encontrado)%s\n" "$BLD$CYE" "$nombre" "$CBL" "$CNC"
        fi
        sleep 0.3
    }

    # ── Carpetas de configuración principales ──
    config_folders="alacritty bat conky environment.d gtk-3.0 kitty mpd ncmpcpp nvim paru ranger tmux plank Thunar xfce4"

    for folder in $config_folders; do
        backup_item d "$HOME/.config/$folder" "$folder"
    done

    # ── Archivos sueltos ──
    single_files="
        $HOME/.zshrc
        $HOME/.gtkrc-2.0
        $HOME/.icons
    "

    for item in $single_files; do
        base=$(basename "$item")
        [ "$base" = ".icons" ] && backup_item d "$item" "$base" || backup_item f "$item" "$base"
    done

    printf "\n%b\n\n" "${BLD}${CGR}✅ Respaldo completo.${CNC}"
    sleep 2
}


# ───── 🧩 Enlazar dotfiles con Stow ─────
stow_dotfiles() {
    clear
    logo "🧩 Aplicando enlaces simbólicos con Stow..."

    cd "$DOTFILES_DIR" || {
        log_error "No se pudo acceder al directorio \$DOTFILES_DIR: $DOTFILES_DIR"
        return 1
    }

    # Enlazar config/ a ~/.config
    if [ -d config ]; then
        echo "→ Enlazando 'config' a ~/.config"
        if stow --target="$HOME/.config" config; then
            echo "${CGR}✔ Enlace de 'config' completado.${CNC}"
        else
            log_error "❌ Error al enlazar 'config' a ~/.config"
        fi
    else
        echo "${CYE}⚠️  Carpeta 'config' no encontrada. Omitiendo...${CNC}"
    fi

    # Enlazar home/ a ~
    if [ -d home ]; then
        echo "→ Enlazando 'home' a ~"
        if stow --target="$HOME" home; then
            echo "${CGR}✔ Enlace de 'home' completado.${CNC}"
        else
            log_error "❌ Error al enlazar 'home' a ~"
        fi
    else
        echo "${CYE}⚠️  Carpeta 'home' no encontrada. Omitiendo...${CNC}"
    fi

    # Copiar misc/ a ~/.local/
    if [ -d misc ]; then
        echo "→ Copiando contenido de 'misc' a ~/.local/ con rsync"
        mkdir -p "$HOME/.local"
        if rsync -a misc/ "$HOME/.local/"; then
            echo "${CGR}✔ Copia de 'misc' completada.${CNC}"
        else
            log_error "❌ Error al copiar contenido de 'misc' a ~/.local/"
        fi
    else
        echo "${CYE}⚠️  Carpeta 'misc' no encontrada. Omitiendo...${CNC}"
    fi

    cd - >/dev/null || true
}
# ───── 📂 Copiar dotfiles/bspwm → ~/.config/bspwm (sin borrar nada) ─────
merge_bspwm_config() {
    SRC="$DOTFILES_DIR/bspwm"
    DEST="$HOME/.config/bspwm"

    logo "Actualizando configuración de BSPWM (sin borrar contenido)..."

    if [ ! -d "$SRC" ]; then
        log_error "No se encontró la carpeta '$SRC'."
        add_summary "⚠" "No se encontró 'bspwm' en dotfiles"
        return 1
    fi

    mkdir -p "$DEST"

    echo "${CBL}📁 Copiando archivos desde '${SRC}' a '${DEST}'...${CNC}"
    if rsync -a "$SRC/" "$DEST/" 2>> "$ERROR_LOG"; then
        echo "${CGR}✔ Configuración de BSPWM actualizada (sin borrar archivos existentes).${CNC}"
        add_summary "✔" "bspwm actualizado sin borrar"
    else
        log_error "Error al copiar archivos a ~/.config/bspwm"
        add_summary "❌" "Error al actualizar bspwm"
        return 1
    fi
}

# ───── 🐳 Configuración de Docker ─────
configure_docker() {
    clear
    logo "Configurando Docker..."
    sleep 1

    echo "${BLD}${CBL}🔧 Verificando estado del servicio Docker...${CNC}"
    if systemctl is-enabled --quiet docker.service && systemctl is-active --quiet docker.service; then
        echo "${CGR}✔ Docker ya está habilitado y en ejecución.${CNC}"
    else
        echo "${CBL}🔧 Habilitando e iniciando Docker...${CNC}"
        if sudo systemctl enable --now docker.service; then
            echo "${CGR}✔ Docker habilitado y en ejecución.${CNC}"
        else
            log_error "No se pudo habilitar o iniciar el servicio docker.service"
            return 1
        fi
    fi

    sleep 2

    echo "${CBL}👤 Verificando si el usuario '$USER' ya pertenece al grupo 'docker'...${CNC}"
    if groups "$USER" | grep -qw docker; then
        echo "${CGR}✔ Usuario ya está en el grupo docker.${CNC}"
    else
        echo "${CBL}➕ Añadiendo usuario al grupo docker...${CNC}"
        if sudo usermod -aG docker "$USER"; then
            echo "${CGR}✔ Usuario añadido al grupo docker.${CNC}"
            echo "${CYE}⚠️  Ejecuta 'newgrp docker' o cierra sesión para aplicar los cambios.${CNC}"
        else
            log_error "No se pudo añadir el usuario '$USER' al grupo docker"
            return 1
        fi
    fi

    sleep 2
}

# ───── 🔄 Habilitar Syncthing como servicio de usuario ─────
configure_syncthing() {
    clear
    logo "Habilitando el servicio de SYNCTHING"

    printf "\n%s%s🔧 Verificando estado de Syncthing (usuario)...%s\n" "${BLD}" "${CYE}" "${CNC}"

    if systemctl --user is-enabled --quiet syncthing.service && systemctl --user is-active --quiet syncthing.service; then
        printf "%s%s✔ Syncthing ya está habilitado y en ejecución.%s\n\n" "${BLD}" "${CGR}" "${CNC}"
    else
        printf "%s%s➕ Habilitando e iniciando syncthing.service...%s\n" "${BLD}" "${CBL}" "${CNC}"
        if systemctl --user enable --now syncthing.service; then
            printf "%s%s✅ ¡Syncthing habilitado correctamente!%s\n\n" "${BLD}" "${CGR}" "${CNC}"
        else
            log_error "No se pudo habilitar el servicio syncthing.service (usuario)"
            return 1
        fi
    fi

    sleep 2
}
# ───── 📶 Habilitar el servicio Bluetooth ─────
configure_bluetooth() {
    clear
    logo "Habilitando el servicio de Bluetooth"

    printf "\n%s%s🔧 Verificando estado del servicio bluetooth...%s\n" "${BLD}" "${CYE}" "${CNC}"

    if systemctl is-enabled --quiet bluetooth.service && systemctl is-active --quiet bluetooth.service; then
        printf "%s%s✔ Bluetooth ya está habilitado y en ejecución.%s\n\n" "${BLD}" "${CGR}" "${CNC}"
    else
        printf "%s%s➕ Habilitando e iniciando bluetooth.service...%s\n" "${BLD}" "${CBL}" "${CNC}"
        if sudo systemctl enable --now bluetooth.service; then
            printf "%s%s✅ ¡Bluetooth habilitado correctamente!%s\n\n" "${BLD}" "${CGR}" "${CNC}"
        else
            log_error "No se pudo habilitar el servicio bluetooth.service"
            return 1
        fi
    fi

    sleep 2
}

# ───── ⚡ Habilitar  TLP ─────
configure_power_services() {
    clear
    logo "Habilitando servicios de optimización de energía"

    echo "${CBL}⚙️  Verificando estado de TLP...${CNC}"
    if systemctl is-enabled --quiet tlp.service && systemctl is-active --quiet tlp.service; then
        echo "${CGR}✔ TLP ya está activo.${CNC}"
    else
        echo "${CBL}➕ Habilitando TLP...${CNC}"
        if sudo systemctl enable --now tlp.service; then
            echo "${CGR}✔ TLP habilitado.${CNC}"
        else
            log_error "No se pudo habilitar tlp.service"
        fi
    fi

    sleep 2
}

# ───── 🧠 Habilitar ZRAM con systemd zram-generator ─────
configure_zram() {
    clear
    logo "Habilitando ZRAM"

    CONFIG_FILE="/etc/systemd/zram-generator.conf"
    SERVICE_NAME="systemd-zram-setup@zram0"

    # Solicitar privilegios si no se tiene
    if [ "$(id -u)" -ne 0 ]; then
        echo "${CYE}🔐 Se requieren privilegios de superusuario. Solicitando...${CNC}"
        if ! sudo -v; then
            echo "${CRE}${BLD}No se pudo obtener acceso root. Abortando.${CNC}"
            return 1
        fi
    fi

    # Verificar si el archivo ya existe
    if [ -f "$CONFIG_FILE" ]; then
        echo "${CYE}⚠️  La configuración de ZRAM ya existe en:${CNC} $CONFIG_FILE"
    else
        echo "${CBL}📄 Creando configuración ZRAM en:${CNC} $CONFIG_FILE"
        sudo tee "$CONFIG_FILE" > /dev/null <<EOF
[zram0]
zram-size = ram * 0.25
compression-algorithm = zstd
swap-priority = 100
EOF
    fi

    # Verificar si el servicio ya está habilitado y activo
    echo "${CBL}🔄 Verificando estado de ${SERVICE_NAME}...${CNC}"
    if systemctl is-enabled --quiet "$SERVICE_NAME" && systemctl is-active --quiet "$SERVICE_NAME"; then
        echo "${CGR}✔ ZRAM ya está habilitado y activo.${CNC}"
    else
        echo "${CBL}➕ Activando ZRAM...${CNC}"
        sudo systemctl daemon-reload
        sudo systemctl start "$SERVICE_NAME"
    fi
    echo ""
    echo "${CBL}📈 Resumen actual de ZRAM:${CNC}"
    zramctl

    sleep 2
    clear
}
# ───── 🎨 Instalar tema de íconos Tela-circle ─────
install_icon_theme() {
    logo "Instalando tema de íconos Tela-circle"

    THEME_REPO="https://github.com/vinceliuice/Tela-circle-icon-theme.git"
    THEME_DIR="$HOME/.themes-src/Tela-circle-icon-theme"
    INSTALL_SCRIPT="install.sh"
    ICON_DIR="/home/migbert/.local/share/icons/Tela-circle-dark"

    mkdir -p "$HOME/.themes-src"

    # Verificar si ya está instalado el tema
    if [ -d "$ICON_DIR" ]; then
        echo "${CGR}✔ Tema de íconos 'Tela-circle' ya está instalado en el sistema.${CNC}"
        add_summary "✔" "Tema de íconos ya presente, omitiendo instalación"
        return 0
    fi

    # Clonar si no existe en caché local
    if [ -d "$THEME_DIR" ]; then
        echo "${CYE}⚠️  El tema ya está clonado en: $THEME_DIR${CNC}"
    else
        echo "${CBL}🔄 Clonando el repositorio desde: ${THEME_REPO}${CNC}"
        if git clone --depth=1 "$THEME_REPO" "$THEME_DIR" >>"$ERROR_LOG" 2>&1; then
            echo "${CGR}✔ Tema clonado correctamente.${CNC}"
        else
            log_error "Error al clonar tema de íconos desde $THEME_REPO"
            add_summary "❌" "Fallo al clonar tema de íconos"
            return 1
        fi
    fi

    # Ejecutar el instalador
    echo "${CBL}🎨 Ejecutando el instalador del tema de íconos...${CNC}"
    if [ -x "$THEME_DIR/$INSTALL_SCRIPT" ]; then
        if "$THEME_DIR/$INSTALL_SCRIPT" -a >>"$ERROR_LOG" 2>&1; then
            echo "${CGR}✔ Tema de íconos instalado correctamente.${CNC}"
            add_summary "✔" "Tema de íconos Tela instalado"
        else
            log_error "Fallo al ejecutar '$INSTALL_SCRIPT -a'"
            add_summary "❌" "Error al instalar tema de íconos"
            return 1
        fi
    else
        log_error "Script de instalación no encontrado o no ejecutable en $THEME_DIR"
        add_summary "❌" "Script de instalación no encontrado"
        return 1
    fi
}

# ───── 💻 Instalar tema personalizado de SDDM ─────
install_sddm_theme() {
    logo "Instalando tema SDDM personalizado"

    THEME_REPO="https://github.com/migbertweb/sddm-personal.git"
    TEMP_DIR="/tmp/sddm-theme-install"
    SOURCE_SUBDIR="sddm-canaima"
    TARGET_DIR="/usr/share/sddm/themes/mysddm"
    CONF_FILE="/etc/sddm.conf.d/sddm.conf"

    # Verificar si ya está configurado
    if [ -f "$CONF_FILE" ] && grep -q "Current=mysddm" "$CONF_FILE" && [ -d "$TARGET_DIR" ]; then
        echo "${CGR}✔ El tema SDDM 'mysddm' ya está instalado y configurado.${CNC}"
        add_summary "✔" "Tema SDDM ya presente, omitiendo instalación"
        return 0
    fi

    # Requiere root
    if [ "$(id -u)" -ne 0 ]; then
        echo "${CYE}🔐 Se requieren privilegios de superusuario. Solicitando...${CNC}"
        if ! sudo -v; then
            echo "${CRE}${BLD}No se pudo obtener acceso root. Abortando.${CNC}"
            add_summary "❌" "No se pudo instalar tema SDDM (sin permisos)"
            return 1
        fi
    fi

    # Clonar el repositorio
    echo "${CBL}🔄 Clonando el repositorio del tema...${CNC}"
    rm -rf "$TEMP_DIR"
    if git clone --depth=1 "$THEME_REPO" "$TEMP_DIR" >> "$ERROR_LOG" 2>&1; then
        echo "${CGR}✔ Tema clonado correctamente.${CNC}"
    else
        log_error "Fallo al clonar $THEME_REPO"
        add_summary "❌" "Error al clonar tema SDDM"
        return 1
    fi

    # Verificar subdirectorio esperado
    if [ ! -d "$TEMP_DIR/$SOURCE_SUBDIR" ]; then
        log_error "Subcarpeta '$SOURCE_SUBDIR' no encontrada en el repositorio"
        add_summary "❌" "No se encontró la carpeta '$SOURCE_SUBDIR'"
        return 1
    fi

    echo "${CBL}📁 Preparando tema en ${TARGET_DIR}${CNC}"
    if [ -d "$TARGET_DIR" ]; then
        echo "${CYE}⚠️  Tema 'mysddm' ya existe. Reemplazando...${CNC}"
        if ! sudo rm -rf "$TARGET_DIR"; then
            log_error "No se pudo eliminar tema existente en $TARGET_DIR"
            add_summary "❌" "Error al reemplazar tema SDDM existente"
            return 1
        fi
    fi

    if sudo cp -r "$TEMP_DIR/$SOURCE_SUBDIR" "$TARGET_DIR"; then
        echo "${CGR}✔ Tema copiado correctamente a $TARGET_DIR${CNC}"
    else
        log_error "Fallo al copiar el tema SDDM"
        add_summary "❌" "Error al copiar el tema SDDM"
        return 1
    fi

    echo "${CBL}🛠 Configurando SDDM para usar el tema 'mysddm'...${CNC}"
    sudo mkdir -p "$(dirname "$CONF_FILE")"
    if echo -e "[Theme]\nCurrent=mysddm" | sudo tee "$CONF_FILE" >/dev/null; then
        echo "${CGR}✔ Archivo de configuración creado en ${CONF_FILE}${CNC}"
        add_summary "✔" "Tema SDDM instalado como 'mysddm'"
    else
        log_error "Fallo al escribir $CONF_FILE"
        add_summary "❌" "No se pudo configurar SDDM"
        return 1
    fi

    rm -rf "$TEMP_DIR"
}

# Función específica para teclado
setup_keyboard() {
    echo "Configurando teclado ABNT2 brasileño para ThinkPad..."
    sudo localectl set-keymap br-abnt2
    sudo localectl set-x11-keymap br thinkpad
    echo "Teclado configurado con éxito!"
}

# ───── ▶️ Ejecución ─────
main() {
    logo "🛠 Instalador de Dotfiles"
    initial_checks

    install_dependencies && add_summary "✔" "Dependencias verificadas e instaladas" || add_summary "❌" "Falló la instalación de dependencias"

    install_aur_packages && add_summary "✔" "Dependencias AUR instaladas" || add_summary "❌" "Fallo al instalar dependencias AUR"

    clone_dotfiles && add_summary "✔" "Dotfiles clonados" || add_summary "❌" "Fallo al clonar los dotfiles"

    backup_existing_config && add_summary "✔" "Configuraciones respaldadas" || add_summary "❌" "Error al respaldar configuraciones"

    stow_dotfiles && add_summary "✔" "Dotfiles enlazados con Stow" || add_summary "❌" "Error al aplicar Stow"
    
    merge_bspwm_config && add_summary "✔" "Configuración de BSPWM actualizada" || add_summary "❌" "Error al actualizar BSPWM"

    configure_docker && add_summary "✔" "Docker configurado" || add_summary "❌" "Fallo en configuración de Docker"

    configure_syncthing && add_summary "✔" "Syncthing habilitado" || add_summary "❌" "Fallo al habilitar Syncthing"

    configure_bluetooth && add_summary "✔" "Bluetooth habilitado" || add_summary "❌" "Fallo al habilitar Bluetooth"

    configure_power_services && add_summary "✔" "Servicios de energía habilitados" || add_summary "❌" "Fallo al habilitar servicios de energía"

    configure_zram && add_summary "✔" "ZRAM habilitado" || add_summary "❌" "Fallo en configuración de ZRAM"

    install_icon_theme && add_summary "✔" "Tema de íconos Tela-circle instalado" || add_summary "❌" "Fallo al instalar tema de íconos"

    install_sddm_theme && add_summary "✔" "Tema SDDM instalado" || add_summary "❌" "Fallo al instalar tema SDDM"

    setup_keyboard

    echo ""
    echo "${BLD}${CBL}📋 Resumen de la instalación:${CNC}"
    echo -e "${SUMMARY}"
    echo ""
    echo "${BLD}${CBL}📝 Log completo guardado en:${CNC} $LOGFILE"
    if [ -s "$ERROR_LOG" ]; then
    echo "${BLD}${CRE}⚠️ Se registraron errores. Revisá:${CNC} $ERROR_LOG"
    else
    echo "${BLD}${CGR}✔ Sin errores detectados.${CNC}"
    fi
    echo "${BLD}${CGR}✅ Todo configurado. Reinicia tu sesión para aplicar los cambios.${CNC}"
}


main
