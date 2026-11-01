# Dotfiles — CachyOS / Hyprland / DMS

Configuración personal para ThinkPad T480 en **CachyOS** con **Hyprland** + **DankMaterialShell (DMS)**.

---

## Estructura

```
dotfiles/
├── config/              # ~/.config (stow → ~/.config)
│   ├── bat/             # cat mejorado
│   ├── conky/           # monitor de sistema
│   ├── environment.d/   # variables de entorno systemd
│   ├── greenclip.toml   # clipboard manager (rofi)
│   ├── gtk-3.0/         # tema GTK3 (TokyoNight-zk + Qogir-Dark)
│   ├── hypr/            # Hyprland + DMS (canónico)
│   │   ├── dms/         # módulos fuente (binds, colors, cursor, input, layout, outputs, startup, windowrules, hyprland)
│   │   ├── *.lua        # symlinks → dms/ (compatibilidad require)
│   │   ├── hyprland.lua # entry point (require "dms.xxx")
│   │   └── scripts/     # restart-portals.sh, wallpaper-animado.sh
│   ├── kitty/           # terminal (tema DMS)
│   ├── nvim/            # Neovim (LazyVim + dms colors)
│   ├── paru/            # helper AUR
│   ├── ranger/          # file manager TUI
│   └── tmux/            # multiplexor
├── home/                # ~ (stow → ~)
│   ├── .gitconfig
│   ├── .gtkrc-2.0
│   ├── .p10k.zsh
│   ├── .xinitrc         # exec Hyprland
│   ├── .Xmodmap
│   ├── .xprofile        # QT_QPA_PLATFORMTHEME=qt5ct
│   ├── .Xresources      # Xft.dpi=102, cursor Qogir-Dark
│   └── .zshrc           # Powerlevel10k, guards interactivos
├── otros/
│   └── linux-suspend-debugging/  # skill de debugging suspend (T480)
├── migbertinstall       # instalador automatizado (pacman + AUR + stow + servicios)
└── README.md
```

---

## Instalación

```bash
cd ~
git clone https://github.com/migbertweb/dotfiles.git
cd dotfiles
./migbertinstall
```

> **Nota:** El script instala dependencias (pacman/AUR), clona el repo si no existe, respalda configs previas, aplica stow y habilita servicios (docker, syncthing, bluetooth, tlp, zram). Revisa `migbertinstall` antes de ejecutar.

---

## Gestión con Stow

```bash
cd ~/dotfiles
stow --target="$HOME/.config" config   # ~/.config/*
stow --target="$HOME" home             # ~/*
```

Los symlinks en `config/hypr/` (`colors.lua → dms/colors.lua`, etc.) son **compatibilidad**: `hyprland.lua` hace `require("dms.colors")`, etc.

---

## Migración Hyprland → DMS (Lua)

- Fuente canónica: `config/hypr/dms/*.lua`
- `hyprland.lua` carga todo vía `require("dms.xxx")`
- `scripts/` referenciado desde `startup.lua` como `~/.config/hypr/scripts/`
- Archivos eliminados: `noctalia.lua`, `binds-noctalia.lua`, `.conf` legacy, backups, `.vscode/`, `.dms-backups/`

---

## Qué NO está en este repo (intencionalmente)

- `bspwm/`, `openbox/`, `qtile/` — entornos previos eliminados
- `mpd/`, `ncmpcpp/`, `alacritty/`, `xfce4/`, `plank/` — no usados
- Binarios pesados: `oh-my-posh`, `hyprlock.png`, wallpapers
- Estado runtime: `mpd.db`, `mpdstate`, `nvim/lazy-lock.json`
- Fuentes masivas y `fastfetch/` (paquetes del sistema)

---

## Respaldos de limpieza (2026-11-01)

```
~/Backups/dotfiles-home-2026-11-01/       # home/ original
~/Backups/dotfiles-eliminados-2026-11-01/ # bspwm, Otros, face, nvim/backup, dms-viejo, oh-my-posh
```

---

## Sistema objetivo

- **OS:** CachyOS (Arch-based, kernel cachyos, BTRFS)
- **Compositor:** Hyprland (Wayland)
- **Shell/Bar:** DankMaterialShell (DMS) + QuickShell
- **Terminal:** Kitty
- **Editor:** Neovim (LazyVim)
- **Gestor de ventanas previo:** bspwm (eliminado)