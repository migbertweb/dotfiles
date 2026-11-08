#!/bin/bash
set -euo pipefail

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
# Usamos un archivo temporal para evitar que el proceso asíncrono de tee pierda datos al finalizar.
exec > >(tee -a "$LOGFILE" 2>/dev/null) 2>&1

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

    # Instalar repositorio Chaotic AUR
    if ! grep -q '^\[chaotic-aur\]' /etc/pacman.conf 2>/dev/null; then
        printf "%b\n" "${BLD}${CGR}Instalando repositorio Chaotic AUR...${CNC}"
        sudo pacman-key --recv-key 3056513887B78AEB --keyserver keyserver.ubuntu.com
        sudo pacman-key --lsign-key 3056513887B78AEB
        sudo pacman -U --noconfirm 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-keyring.pkg.tar.zst' 'https://cdn-mirror.chaotic.cx/chaotic-aur/chaotic-mirrorlist.pkg.tar.zst'
        printf '\n[chaotic-aur]\nInclude = /etc/pacman.d/chaotic-mirrorlist\n' | sudo tee -a /etc/pacman.conf
        sudo pacman -Syu --noconfirm
        printf "%b\n" "${BLD}${CGR}Repositorio Chaotic AUR instalado.\n${CNC}"
    fi

    local pkg_file="$DOTFILES_DIR/packages-standard.txt"
    if [ ! -f "$pkg_file" ]; then
        log_error "No se encontró $pkg_file"
        return 1
    fi

    # Leer paquetes desde archivo (ignora líneas que empiezan con # y líneas vacías)
    local core="" desktop="" dev="" optional=""
    while IFS=: read -r category packages; do
        case "$category" in
            core) core="$packages" ;;
            desktop) desktop="$packages" ;;
            dev) dev="$packages" ;;
            optional) optional="$packages" ;;
        esac
    done < <(grep -v '^#' "$pkg_file" | grep -v '^$')

    printf "\n%b\n\n" "${BLD}${CBL}Verificando paquetes requeridos...${CNC}"
    sleep 1

    # Seleccionar paquetes según flags
    local missing_pkgs=""
    local packages_to_check=""

    if [ "${MINIMAL:-false}" = "true" ]; then
        packages_to_check="$core"
    else
        packages_to_check="$core $desktop $dev"
    fi

    for pkg in $packages_to_check; do
        if ! is_installed "$pkg"; then
            missing_pkgs="$missing_pkgs $pkg"
            printf "  %b %b\n" "${BLD}${CYE}✘ $pkg${CNC}" "${CRE}(no instalado)${CNC}"
        else
            printf "  %b %b\n" "${BLD}${CGR}✔ $pkg${CNC}" "${CBL}(ya instalado)${CNC}"
        fi
    done

    # Paquetes optionales: instalar si --full
    if [ "${FULL:-false}" = "true" ]; then
        for pkg in $optional; do
            if ! is_installed "$pkg"; then
                missing_pkgs="$missing_pkgs $pkg"
                printf "  %b %b\n" "${BLD}${CYE}✘ $pkg${CNC}" "${CRE}(opcional - no instalado, instalando)${CNC}"
            else
                printf "  %b %b\n" "${BLD}${CGR}✔ $pkg${CNC}" "${CBL}(opcional - ya instalado)${CNC}"
            fi
        done
    else
        for pkg in $optional; do
            if ! is_installed "$pkg"; then
                printf "  %b %b\n" "${BLD}${CYE}⊘ $pkg${CNC}" "${CYE}(opcional - no instalado)${CNC}"
            else
                printf "  %b %b\n" "${BLD}${CGR}✔ $pkg${CNC}" "${CBL}(opcional - ya instalado)${CNC}"
            fi
        done
    fi

    # Instalar si hay paquetes faltantes
    if [ -n "$missing_pkgs" ]; then
        total=$(echo "$missing_pkgs" | wc -w)
        printf "\n%b %s\n\n" "${BLD}${CYE}Instalando $total paquetes faltantes...${CNC}" "$missing_pkgs"

        if sudo pacman -S --noconfirm --needed $missing_pkgs; then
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
        printf "\n%b\n" "${BLD}${CGR}✅ Todos los paquetes core ya están instalados.${CNC}"
    fi

    sleep 2
}

install_aur_packages() {
    logo "Instalando dependencias AUR"

    # Detectar helper AUR disponible
    local aur_helper=""
    for helper in paru yay trizen pikaur; do
        if command -v "$helper" >/dev/null 2>&1; then
            aur_helper="$helper"
            break
        fi
    done

    if [ -z "$aur_helper" ]; then
        log_error "No se encontró helper AUR (paru, yay, trizen, pikaur). Instala uno primero."
        add_summary "❌" "Sin helper AUR"
        return 1
    fi

    echo "${CBL}🔧 Helper AUR detectado: $aur_helper${CNC}"

    local aur_file="$DOTFILES_DIR/packages-aur.txt"
    if [ ! -f "$aur_file" ]; then
        log_error "No se encontró $aur_file"
        return 1
    fi

    # Leer paquetes AUR (una línea por paquete, ignora # y líneas vacías)
    local aur_packages=()
    while IFS= read -r line; do
        [[ "$line" =~ ^#.*$ ]] && continue
        [[ -z "$line" ]] && continue
        # Tomar solo la primera palabra (nombre del paquete)
        local pkg=$(echo "$line" | awk '{print $1}')
        aur_packages+=("$pkg")
    done < "$aur_file"

    for pkg in "${aur_packages[@]}"; do
        if is_installed "$pkg"; then
            echo "${CGR}✔ $pkg ya está instalado.${CNC}"
            add_summary "✔" "$pkg ya presente, omitiendo instalación"
        else
            echo "${CBL}🔍 Instalando paquete '$pkg' desde AUR con $aur_helper...${CNC}"
            local aur_flags=(-S --noconfirm)
            [ "$aur_helper" = "paru" ] && aur_flags+=(--skipreview)
            if "$aur_helper" "${aur_flags[@]}" "$pkg"; then
                echo "${CGR}✔ $pkg instalado correctamente.${CNC}"
                add_summary "✔" "$pkg instalado desde AUR"
            else
                log_error "❌ Error al instalar $pkg con $aur_helper"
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

    # Si ya existe el directorio, pedir confirmación antes de mover
    if [ -d "$repo_dir" ]; then
        backup_dir="${repo_dir}_respaldo_$timestamp"
        printf "%b\n" "${BLD}${CYE}Directorio existente encontrado: $repo_dir${CNC}"
        printf "%b" "${BLD}${CYE}¿Mover a backup '$backup_dir' y clonar? [s/N]: ${CNC}"
        read -r confirm
        case "$confirm" in
            [sS]|[sS][iI])
                printf "%b\n" "${BLD}${CYE}Moviendo '$repo_dir' a '${CBL}${backup_dir}${CNC}'"
                mv -v "$repo_dir" "$backup_dir"
                ;;
            *)
                log_error "Usuario canceló la clonación. Directorio existente conservado."
                printf "%b\n" "${BLD}${CRE}Operación cancelada.${CNC}"
                return 1
                ;;
        esac
    fi

    # Clonar desde el repositorio
    printf "%b\n" "${BLD}${CBL}Clonando desde: ${repo_url}${CNC}"
    if git clone --depth=1 "$repo_url" "$repo_dir"; then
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
    config_folders="bat conky environment.d gtk-3.0 hypr kitty nvim paru ranger tmux"

    for folder in $config_folders; do
        backup_item d "$HOME/.config/$folder" "$folder"
    done

    # ── Archivos sueltos ──
    single_files="
        $HOME/.zshrc
        $HOME/.gtkrc-2.0
        $HOME/.gitconfig
        $HOME/.p10k.zsh
        $HOME/.xinitrc
        $HOME/.Xmodmap
        $HOME/.xprofile
        $HOME/.Xresources
        $HOME/.config/greenclip.toml
    "

    for item in $single_files; do
        backup_item f "$item" "$(basename "$item")"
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
        if stow --ignore='systemd' --target="$HOME/.config" config; then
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

# ───── 🌡️ Configuración térmica ThinkPad (throttled + thinkfan) ─────
# Escribe un archivo en /etc de forma idempotente; contenido por stdin.
write_etc_file() {
    local dest="$1" tmp
    tmp=$(mktemp)
    cat > "$tmp"
    if [ -f "$dest" ] && sudo cmp -s "$tmp" "$dest"; then
        echo "${CGR}✔ $dest ya está actualizado.${CNC}"
    else
        if [ -f "$dest" ]; then
            sudo cp -a "$dest" "$dest.bak.$(date +%Y%m%d-%H%M%S)"
        fi
        sudo install -m 644 "$tmp" "$dest"
        echo "${CGR}✔ $dest escrito.${CNC}"
    fi
    rm -f "$tmp"
}

configure_thermal() {
    clear
    logo "Configurando gestión térmica (throttled + thinkfan)"

    # Límites de energía + undervolt (T480 / i7-8650U)
    write_etc_file /etc/throttled.conf <<'EOF'
[GENERAL]
Enabled: True
Sysfs_Power_Path: /sys/class/power_supply/AC*/online
Autoreload: True

[BATTERY]
Update_Rate_s: 30
PL1_Tdp_W: 15
PL1_Duration_s: 28
PL2_Tdp_W: 25
PL2_Duration_S: 2.44
Trip_Temp_C: 85
cTDP: 0
Disable_BDPROCHOT: False

[AC]
Update_Rate_s: 5
PL1_Tdp_W: 30
PL1_Duration_s: 28
PL2_Tdp_W: 44
PL2_Duration_S: 2.44
Trip_Temp_C: 90
cTDP: 0
Disable_BDPROCHOT: False

[UNDERVOLT.BATTERY]
CORE: -70
GPU: -50
CACHE: -70
UNCORE: -50
ANALOGIO: 0

[UNDERVOLT.AC]
CORE: -70
GPU: -50
CACHE: -70
UNCORE: -50
ANALOGIO: 0
EOF

    # Curva de ventilador con histéresis
    write_etc_file /etc/thinkfan.yaml <<'EOF'
sensors:
   - hwmon: /sys/class/hwmon
     name: coretemp
     indices: [1]
fans:
   - tpacpi: /proc/acpi/ibm/fan
levels:
   - [0, 0, 52]
   - [1, 48, 60]
   - [2, 56, 68]
   - [3, 64, 76]
   - [7, 72, 85]
   - ["level auto", 80, 255]
EOF

    # TLP: EPP agresivo en AC (respuesta), conservador en batería
    write_etc_file /etc/tlp.d/50-thinkpad.conf <<'EOF'
CPU_ENERGY_PERF_POLICY_ON_AC=balance_performance
CPU_ENERGY_PERF_POLICY_ON_BAT=balance_power
EOF

    # Aplicar configs recién escritas
    sudo systemctl restart throttled.service 2>/dev/null || true
    sudo systemctl restart thinkfan.service 2>/dev/null || true
    if systemctl is-enabled --quiet tlp.service; then
        sudo tlp start >/dev/null 2>&1 || true
    fi

    echo "${CBL}⚙️  Verificando estado de throttled...${CNC}"
    if systemctl is-enabled --quiet throttled.service && systemctl is-active --quiet throttled.service; then
        echo "${CGR}✔ throttled ya está activo.${CNC}"
    else
        echo "${CBL}➕ Habilitando throttled...${CNC}"
        sudo systemctl enable --now throttled.service
    fi

    echo "${CBL}⚙️  Verificando estado de thinkfan...${CNC}"
    if systemctl is-enabled --quiet thinkfan.service && systemctl is-active --quiet thinkfan.service; then
        echo "${CGR}✔ thinkfan ya está activo.${CNC}"
    else
        echo "${CBL}➕ Habilitando thinkfan...${CNC}"
        sudo systemctl enable --now thinkfan.service
    fi

    # thinkpad_acpi con fan_control=1 en initramfs
    local MODPROBE_FILE="/etc/modprobe.d/thinkpad_acpi.conf"
    if [ ! -f "$MODPROBE_FILE" ] || ! grep -q "fan_control=1" "$MODPROBE_FILE"; then
        echo "${CBL}📄 Configurando thinkpad_acpi (fan_control=1)...${CNC}"
        echo "options thinkpad_acpi fan_control=1" | sudo tee "$MODPROBE_FILE" >/dev/null
        if command -v mkinitcpio >/dev/null 2>&1; then
            echo "${CBL}🔄 Reconstruyendo initramfs (mkinitcpio -P)...${CNC}"
            sudo mkinitcpio -P || log_error "mkinitcpio -P falló; fan_control no persistirá tras reinicio"
        else
            echo "${CYE}⚠️  mkinitcpio no encontrado. Reconstruye el initramfs manualmente (dracut -f).${CNC}"
        fi
    else
        echo "${CGR}✔ thinkpad_acpi ya tiene fan_control=1.${CNC}"
    fi

    sleep 2
}

# ───── 🔐 Configurar sudoers (pwfeedback) ─────
configure_sudoers() {
    clear
    logo "Configurando sudoers (pwfeedback)"

    local SUDOERS="/etc/sudoers"
    if sudo grep -qE '^Defaults[[:space:]].*pwfeedback' "$SUDOERS" 2>/dev/null; then
        echo "${CGR}✔ pwfeedback ya está configurado en sudoers.${CNC}"
        sleep 2
        return 0
    fi

    local backup="/etc/sudoers.bak.$(date +%Y%m%d-%H%M%S)"
    sudo cp -a "$SUDOERS" "$backup"
    printf '\n# pwfeedback (install.sh)\nDefaults env_reset,pwfeedback\n' | sudo tee -a "$SUDOERS" >/dev/null

    if sudo visudo -c >/dev/null 2>&1; then
        echo "${CGR}✔ 'Defaults env_reset,pwfeedback' añadido a sudoers.${CNC}"
        sudo rm -f "$backup"
    else
        sudo cp -a "$backup" "$SUDOERS"
        log_error "visudo rechazó el cambio; sudoers restaurado desde $backup"
        return 1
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
zram-size = "ram * 0.25"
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
        sudo systemctl enable --now "$SERVICE_NAME"
    fi
    echo ""
    echo "${CBL}📈 Resumen actual de ZRAM:${CNC}"
    zramctl

    sleep 2
    clear
}
# ───── 🚀 Instalar tema SDDM Astronaut ─────
install_sddm_astronaut() {
    logo "Instalando tema SDDM Astronaut"

    # Verificar si ya está configurado
    if [ -f "/etc/sddm.conf.d/sddm.conf" ] && grep -q "Current=sddm-astronaut-theme" "/etc/sddm.conf.d/sddm.conf" && [ -d "/usr/share/sddm/themes/sddm-astronaut-theme" ]; then
        echo "${CGR}✔ Tema SDDM 'sddm-astronaut-theme' ya está instalado y configurado.${CNC}"
        add_summary "✔" "Tema SDDM Astronaut ya presente, omitiendo instalación"
        return 0
    fi

    echo "${CYE}⚠️  Se requiere acceso root para instalar el tema SDDM.${CNC}"
    if [ "$(id -u)" -ne 0 ]; then
        echo "${CYE}🔐 Solicitando privilegios de superusuario...${CNC}"
        if ! sudo -v; then
            echo "${CRE}${BLD}No se pudo obtener acceso root. Abortando.${CNC}"
            add_summary "❌" "No se pudo instalar tema SDDM (sin permisos)"
            return 1
        fi
    fi

    # Confirmar antes de ejecutar
    printf "%b" "${BLD}${CYE}¿Instalar tema SDDM Astronaut desde keyitdev/sddm-astronaut-theme? [s/N]: ${CNC}"
    read -r confirm
    case "$confirm" in
        [sS]|[sS][iI])
            echo "${CBL}🚀 Descargando e instalando tema SDDM Astronaut...${CNC}"
            ;;
        *)
            log_error "Usuario canceló la instalación del tema SDDM Astronaut."
            printf "%b\n" "${BLD}${CRE}Operación cancelada.${CNC}"
            return 1
            ;;
    esac

    # Ejecutar instalador oficial
    if bash -c "$(curl -fsSL https://raw.githubusercontent.com/keyitdev/sddm-astronaut-theme/master/setup.sh)"; then
        echo "${CGR}✔ Tema SDDM Astronaut instalado correctamente.${CNC}"
        add_summary "✔" "Tema SDDM Astronaut instalado"
    else
        log_error "Fallo al instalar tema SDDM Astronaut"
        add_summary "❌" "Error al instalar tema SDDM Astronaut"
        return 1
    fi
}
# ───── 🎨 Instalar temas de íconos (Tela-circle + Qogir) ─────
install_icon_themes() {
    logo "Instalando temas de íconos (Tela-circle + Qogir)"

    # Lista de temas a instalar: repo|dir|script|icon_dir|nombre
    local themes=(
        "https://github.com/vinceliuice/Tela-circle-icon-theme.git|$HOME/.themes-src/Tela-circle-icon-theme|install.sh|$HOME/.local/share/icons/Tela-circle-dark|Tela-circle"
        "https://github.com/vinceliuice/Qogir-icon-theme.git|$HOME/.themes-src/Qogir-icon-theme|install.sh|$HOME/.local/share/icons/Qogir-dark|Qogir"
    )

    mkdir -p "$HOME/.themes-src"

    for theme_info in "${themes[@]}"; do
        IFS='|' read -r repo theme_dir script icon_dir name <<< "$theme_info"

        # Verificar si ya está instalado
        if [ -d "$icon_dir" ]; then
            echo "${CGR}✔ Tema de íconos '$name' ya está instalado en el sistema.${CNC}"
            add_summary "✔" "Tema de íconos $name ya presente, omitiendo instalación"
            continue
        fi

        # Clonar si no existe en caché local
        if [ -d "$theme_dir" ]; then
            echo "${CYE}⚠️  El tema '$name' ya está clonado en: $theme_dir${CNC}"
        else
            echo "${CBL}🔄 Clonando el repositorio '$name' desde: ${repo}${CNC}"
            if git clone --depth=1 "$repo" "$theme_dir"; then
                echo "${CGR}✔ Tema '$name' clonado correctamente.${CNC}"
            else
                log_error "Error al clonar tema de íconos '$name' desde $repo"
                add_summary "❌" "Fallo al clonar tema de íconos $name"
                return 1
            fi
        fi

        # Ejecutar el instalador
        echo "${CBL}🎨 Ejecutando el instalador del tema de íconos '$name'...${CNC}"
        if [ -x "$theme_dir/install.sh" ]; then
            if "$theme_dir/install.sh" -a; then
                echo "${CGR}✔ Tema de íconos '$name' instalado correctamente.${CNC}"
                add_summary "✔" "Tema de íconos $name instalado"
            else
                log_error "Fallo al ejecutar instalador de '$name'"
                add_summary "❌" "Error al instalar tema de íconos $name"
                return 1
            fi
        else
            log_error "Script de instalación no encontrado o no ejecutable en $theme_dir"
            add_summary "❌" "Script de instalación no encontrado para $name"
            return 1
        fi
    done
}

# Función específica para teclado
setup_keyboard() {
    echo "Configurando teclado ABNT2 brasileño para ThinkPad..."
    if sudo localectl set-keymap br-abnt2 && sudo localectl set-x11-keymap br thinkpad; then
        echo "Teclado configurado con éxito!"
        add_summary "✔" "Teclado ABNT2 configurado"
    else
        log_error "Error al configurar teclado"
        add_summary "❌" "Error al configurar teclado"
        return 1
    fi
}

# ───── 🔧 Copiar servicios systemd a .config/systemd/user ─────
copy_systemd_services() {
    logo "Copiando servicios systemd a .config/systemd/user"
    
    local src_dir="$DOTFILES_DIR/config/systemd"
    local dest_dir="$HOME/.config/systemd/user"
    
    if [ ! -d "$src_dir" ]; then
        log_error "Directorio systemd no encontrado en dotfiles: $src_dir"
        add_summary "⚠" "No hay servicios systemd para copiar"
        return 0
    fi
    
    mkdir -p "$dest_dir"
    
    # Copiar todos los archivos y directorios (no enlazar)
    if cp -r "$src_dir"/* "$dest_dir"/ 2>>"$ERROR_LOG"; then
        echo "${CGR}✔ Servicios systemd copiados a $dest_dir${CNC}"
        add_summary "✔" "Servicios systemd copiados"
        
        # Recargar daemon y habilitar servicios si es necesario
        systemctl --user daemon-reload 2>>"$ERROR_LOG" || true
    else
        log_error "Error al copiar servicios systemd"
        add_summary "❌" "Error al copiar servicios systemd"
        return 1
    fi
}

# ───── ▶️ Ejecución ─────
main() {
    # ─── Parse CLI arguments ───
    local DRY_RUN=false
    local MINIMAL=false
    local FULL=false
    local SKIP_SECTIONS=""

    while [[ $# -gt 0 ]]; do
        case "$1" in
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --minimal)
                MINIMAL=true
                shift
                ;;
            --full)
                FULL=true
                shift
                ;;
            --skip)
                if [[ -n "$2" && ! "$2" =~ ^-- ]]; then
                    SKIP_SECTIONS="$2"
                    shift 2
                else
                    echo "${CRE}❌ Error: --skip requiere una lista de secciones separadas por comas${CNC}"
                    exit 1
                fi
                ;;
            --help)
                echo "Uso: $0 [opciones]"
                echo ""
                echo "Opciones:"
                echo "  --dry-run          Simular instalación sin ejecutar comandos"
                echo "  --minimal          Instalar solo paquetes core + stow (sin opcionales)"
                echo "  --full             Instalar también paquetes opcionales"
                echo "  --skip <secciones> Saltar secciones (ej: --skip docker,syncthing,zram)"
                echo "  --help             Mostrar esta ayuda"
                echo ""
                echo "Secciones disponibles para --skip:"
                echo "  dependencies, aur, clone, backup, stow, docker, syncthing,"
                echo "  bluetooth, power, thermal, sudoers, zram, sddm, icons, keyboard"
                exit 0
                ;;
            *)
                echo "${CRE}❌ Opción desconocida: $1${CNC}"
                echo "Usa --help para ver las opciones disponibles"
                exit 1
                ;;
        esac
    done

    # Exportar variables para que las funciones las vean
    export DRY_RUN MINIMAL FULL SKIP_SECTIONS

    # Helper: comprobar si una sección debe saltarse
    should_skip() {
        local section="$1"
        [[ -n "$SKIP_SECTIONS" ]] && [[ ",$SKIP_SECTIONS," == *",$section,"* ]]
    }

    # Helper: ejecutar una sección con soporte para dry-run y skip
    run_section() {
        local section="$1"
        local func="$2"
        local desc="$3"

        if should_skip "$section"; then
            echo "${CYE}⏭ Saltando sección: $section${CNC}"
            add_summary "⏭" "$desc (saltado)"
            return 0
        fi

        if [[ "$DRY_RUN" == true ]]; then
            echo "${CBL}🔍 [DRY-RUN] Ejecutaría: $section ($func)${CNC}"
            add_summary "🔍" "$desc (dry-run)"
            return 0
        fi

        if "$func"; then
            add_summary "✔" "$desc"
            return 0
        else
            add_summary "❌" "$desc"
            return 1
        fi
    }

    logo "🛠 Instalador de Dotfiles"
    initial_checks

    run_section "dependencies" "install_dependencies" "Dependencias verificadas e instaladas"
    run_section "aur" "install_aur_packages" "Dependencias AUR instaladas"
    run_section "clone" "clone_dotfiles" "Dotfiles clonados"
    run_section "backup" "backup_existing_config" "Configuraciones respaldadas"
    run_section "stow" "stow_dotfiles" "Dotfiles enlazados con Stow"
    run_section "systemd" "copy_systemd_services" "Servicios systemd copiados"

    run_section "docker" "configure_docker" "Docker configurado"
    run_section "syncthing" "configure_syncthing" "Syncthing habilitado"
    run_section "bluetooth" "configure_bluetooth" "Bluetooth habilitado"
    run_section "power" "configure_power_services" "Servicios de energía habilitados"
    run_section "thermal" "configure_thermal" "Gestión térmica configurada"
    run_section "sudoers" "configure_sudoers" "Sudoers configurado (pwfeedback)"
    run_section "zram" "configure_zram" "ZRAM habilitado"
    run_section "sddm" "install_sddm_astronaut" "Tema SDDM Astronaut instalado"
    run_section "icons" "install_icon_themes" "Temas de íconos (Tela-circle + Qogir) instalados"

    run_section "keyboard" "setup_keyboard" "Teclado ABNT2 configurado"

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


main "$@"
