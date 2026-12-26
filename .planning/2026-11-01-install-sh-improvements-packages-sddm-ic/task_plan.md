# Task Plan: install.sh improvements — packages, sddm, icons, flags

## Goal
Refactor install.sh to: externalize package lists (.txt files), add SDDM astronaut theme installer, fix icon theme installation (Tela-circle + Qogir, correct ~/.local/share/icons path), add CLI flags (--dry-run, --minimal, --skip, --help, --full), clean up backup_existing_config list.

## Next Step
Git commit and final user review.

## Current Phase
Phase 6: Testing & verification

## Phases

### Phase 1: External package lists
- [x] Create `packages-standard.txt` with categorized packages (core, desktop, dev, optional)
- [x] Create `packages-aur.txt` with AUR packages
- [x] Refactor `install_dependencies()` to read from `packages-standard.txt`
- [x] Refactor `install_aur_packages()` to read from `packages-aur.txt`
- [x] Test package list parsing
- **Status:** complete

### Phase 2: SDDM astronaut theme
- [x] Add `install_sddm_astronaut()` function using `bash -c "$(curl -fsSL https://raw.githubusercontent.com/keyitdev/sddm-astronaut-theme/master/setup.sh)"`
- [x] Add confirmation prompt before execution
- [x] Add to main() with summary
- [x] Test SDDM installation (syntax check)
- **Status:** complete

### Phase 3: Icon themes (Tela-circle + Qogir)
- [x] Fix `install_icon_theme()` to use `$HOME/.local/share/icons/` (not hardcoded `/home/migbert/`)
- [x] Add Qogir-icon-theme installation from https://github.com/vinceliuice/Qogir-icon-theme
- [x] Make theme selection configurable (both install by default)
- [x] Update `install_icon_theme()` to handle both themes (renamed to `install_icon_themes()`)
- [x] Test both icon theme installations (syntax check)
- **Status:** complete

### Phase 4: CLI flags
- [x] Add argument parsing at top of main(): `--dry-run`, `--minimal`, `--skip <section>`, `--help`, `--full`
- [x] Implement `--dry-run`: print actions without executing
- [x] Implement `--minimal`: only core packages + stow
- [x] Implement `--skip <section>`: skip specific functions (comma-separated)
- [x] Implement `--full`: install optional packages too
- [x] Implement `--help`: show usage
- [x] Test all flags (`--help`, `--dry-run`, `--minimal`, `--skip`)
- **Status:** complete

### Phase 5: Cleanup backup_existing_config
- [x] Remove `alacritty`, `mpd`, `ncmpcpp`, `plank`, `Thunar`, `xfce4` from `config_folders`
- [x] Remove `.icons` from `single_files` (already done, verify)
- [x] Update `stow_dotfiles()` to not copy `misc/` (already done, verify)
- **Status:** complete

### Phase 6: Testing & verification
- [x] Run `bash -n install.sh` syntax check
- [x] Run with `--help` flag
- [x] Run with `--dry-run --minimal`
- [x] Verify package lists load correctly
- [x] Commit changes
- **Status:** complete

## Decisions Made
| Decision | Rationale |
|----------|-----------|
| External .txt files for packages | Maintainability, separation of concerns, easier updates |
| Two package files (standard + AUR) | Clear separation of repo sources |
| Flags: --dry-run, --minimal, --skip, --help, --full | User control over installation scope |
| SDDM astronaut theme | Modern, maintained theme; replaces custom sddm-personal |
| Tela-circle + Qogir icon themes | Both from vinceliuice, popular, maintained |
| Icon path: $HOME/.local/share/icons/ | XDG standard, not hardcoded |

## Errors Encountered
| Error | Resolution |
|-------|------------|
| None | All checks passing |