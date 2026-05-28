#!/usr/bin/env bash
# ══════════════════════════════════════════════
#  setup.sh  v3 — rice i3 cyberpunk
#
#  Usage:
#    ./setup.sh                          Installation complète
#    ./setup.sh --check                  Vérification sans modification
#    ./setup.sh --only packages,wm       Modules sélectifs
#    ./setup.sh --skip wallpaper,theming Exclure des modules
#    ./setup.sh --list                   Lister les modules disponibles
#    ./setup.sh --help
# ══════════════════════════════════════════════
set -euo pipefail

RICE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export RICE_DIR

# Fixe le timestamp de backup UNE SEULE FOIS pour toute la session
export BACKUP_DIR="$HOME/.rice-backup/$(date '+%Y%m%d-%H%M%S')"
export LOG_FILE="$HOME/.local/share/rice-install.log"
mkdir -p "$(dirname "$LOG_FILE")"

source "$RICE_DIR/lib/common.sh"

# ── Parsing des arguments ─────────────────────────────────────────────────────
ONLY_MODULES=()
SKIP_MODULES=()
ACTION="install"

while [[ $# -gt 0 ]]; do
    case "$1" in
        --check)
            ACTION="check"
            shift ;;
        --only)
            IFS=',' read -ra ONLY_MODULES <<< "${2:?'--only requiert une liste de modules'}"
            shift 2 ;;
        --skip)
            IFS=',' read -ra SKIP_MODULES <<< "${2:?'--skip requiert une liste de modules'}"
            shift 2 ;;
        --list)
            echo "Modules disponibles :"
            for f in "$RICE_DIR"/modules/[0-9][0-9]-*.sh; do
                name="${f##*/}"; name="${name#[0-9][0-9]-}"; name="${name%.sh}"
                echo "  $name"
            done
            exit 0 ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "  (sans option)          Installation complète"
            echo "  --check                Vérifie l'état sans rien modifier"
            echo "  --only m1,m2,...       Lance seulement ces modules"
            echo "  --skip m1,m2,...       Exclut ces modules"
            echo "  --list                 Liste les modules disponibles"
            echo ""
            echo "  Modules: packages display fonts wm polybar rofi"
            echo "           theming shell terminal tools apps wallpaper"
            exit 0 ;;
        *)
            err "Option inconnue: $1  (--help pour l'aide)"
            exit 1 ;;
    esac
done

# ── Mode --check ──────────────────────────────────────────────────────────────
if [[ "$ACTION" == "check" ]]; then
    source "$RICE_DIR/checks/check.sh"
    run_checks
    exit $?
fi

# ── Filtre de modules ─────────────────────────────────────────────────────────
should_run() {
    local mod="$1"
    if [[ "${#ONLY_MODULES[@]}" -gt 0 ]]; then
        for m in "${ONLY_MODULES[@]}"; do [[ "$m" == "$mod" ]] && return 0; done
        return 1
    fi
    for m in "${SKIP_MODULES[@]}"; do [[ "$m" == "$mod" ]] && return 1; done
    return 0
}

# ── En-tête de session dans le log ───────────────────────────────────────────
_log "========== Rice install $(date) =========="
_log "only=[${ONLY_MODULES[*]:-}]  skip=[${SKIP_MODULES[*]:-}]"
_log "backup_dir=$BACKUP_DIR"

echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
echo -e "${CYAN}║   Rice i3 cyberpunk — setup v3                      ║${NC}"
echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"
echo -e "  Log     : ${CYAN}${LOG_FILE}${NC}"
echo -e "  Backups : ${CYAN}${BACKUP_DIR}${NC}"
echo ""

# ── Lancement des modules ─────────────────────────────────────────────────────
for mod_file in "$RICE_DIR"/modules/[0-9][0-9]-*.sh; do
    mod_name="${mod_file##*/}"
    mod_name="${mod_name#[0-9][0-9]-}"
    mod_name="${mod_name%.sh}"

    if should_run "$mod_name"; then
        _log ">>> module: $mod_name"
        # shellcheck source=/dev/null
        source "$mod_file"
    else
        info "Module ignoré : $mod_name"
        _log "--- skipped: $mod_name"
    fi
done

# ── Résumé final ──────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Setup cyberpunk v3 terminé.${NC}"
echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  Log complet : ${CYAN}${LOG_FILE}${NC}"
[[ -d "$BACKUP_DIR" ]] && echo -e "  Backups     : ${CYAN}${BACKUP_DIR}${NC}"
echo ""
echo -e "  Interface réseau détectée (Polybar) : ${CYAN}${NET_IF}${NC}"
echo ""
warn "Étapes manuelles :"
echo "  1.  Édite ~/.config/redshift.conf  →  ajuste lat/lon"
echo "  2.  sudo reboot"
echo "  3.  SDDM → sélectionne la session 'i3' (auto-détecté si unique)"
echo "  Test greeter sans reboot : sddm-greeter --test-mode --theme /usr/share/sddm/themes/cyberpunk"
echo ""
echo "  Raccourcis :"
echo "    Mod+²          → radial menu (RiceMenu)"
echo "    Mod+d          → rofi launcher"
echo "    Mod+c          → presse-papiers greenclip"
echo "    Mod+Shift+e    → power menu"
echo "    Mod+Shift+f    → Thunar fichiers"
echo "    Mod+Shift+q/a  → fermer fenêtre"
echo "    Mod+?          → panneau raccourcis (conky)"
echo "    Mod+F12        → scratchpad kitty toggle"
echo "    Mod+F11        → cava visualiseur audio"
echo "    Print          → flameshot (annotations)"
echo "    Mod+Print      → screenshot plein écran"
echo "    XF86AudioPlay/Next/Prev → playerctl media keys"
echo ""
echo "  Neovim : premier lancement installe les plugins automatiquement"
echo "    <Space>ff → telescope find files"
echo "    <Space>fg → live grep"
echo "    <Space>e  → file tree"
echo ""
echo "  Si la mauvaise interface réseau s'affiche dans Polybar :"
echo "    ip route show default   # → note l'interface"
echo "    édite ~/.config/polybar/config.ini  [module/network] interface="
echo ""
echo "  Vérification : ${CYAN}./setup.sh --check${NC}"
