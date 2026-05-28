#!/usr/bin/env bash
# ── Guard contre le double-sourcing ──────────────────────────────────────────
[[ -n "${_RICE_COMMON_LOADED:-}" ]] && return 0
_RICE_COMMON_LOADED=1

# ── Couleurs ──────────────────────────────────────────────────────────────────
GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; RED='\033[0;31m'; NC='\033[0m'

# ── Logging ───────────────────────────────────────────────────────────────────
LOG_FILE="${LOG_FILE:-$HOME/.local/share/rice-install.log}"
mkdir -p "$(dirname "$LOG_FILE")"

_log() { echo "[$(date '+%Y-%m-%d %H:%M:%S')] $*" >> "$LOG_FILE"; }

ok()   { echo -e "${GREEN}[✓]${NC} $*"; _log "[OK]   $*"; }
info() { echo -e "${CYAN}[·]${NC} $*";  _log "[INFO] $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; _log "[WARN] $*"; }
err()  { echo -e "${RED}[✗]${NC} $*";   _log "[ERR]  $*"; }
step() { echo -e "\n${CYAN}━━━ $* ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"; _log "--- $* ---"; }

# ── Backup ────────────────────────────────────────────────────────────────────
# Fixé une seule fois par session via l'export depuis setup.sh (ou lazy ici)
export BACKUP_DIR="${BACKUP_DIR:-$HOME/.rice-backup/$(date '+%Y%m%d-%H%M%S')}"
_BACKUP_ANNOUNCED=0

backup_file() {
    local src="$1"
    [[ ! -e "$src" ]] && return 0
    if [[ "$_BACKUP_ANNOUNCED" -eq 0 ]]; then
        mkdir -p "$BACKUP_DIR"
        _BACKUP_ANNOUNCED=1
        info "Backups → $BACKUP_DIR"
    fi
    local rel="${src/#$HOME\//}"
    local dest="$BACKUP_DIR/$rel"
    mkdir -p "$(dirname "$dest")"
    cp -a "$src" "$dest" 2>/dev/null
    _log "[BACKUP] $src → $dest"
}

# ── Helpers de vérification ───────────────────────────────────────────────────
_CHK_ERRORS=0
_CHK_WARNS=0

pkg_ok()  { dpkg -l "$1" 2>/dev/null | grep -q "^ii"; }
bin_ok()  { command -v "$1" &>/dev/null; }
file_ok() { [[ -f "$1" ]]; }
dir_ok()  { [[ -d "$1" ]]; }
exec_ok() { [[ -x "$1" ]]; }

chk() {
    local label="$1" rc="$2" detail="${3:-}"
    if [[ "${rc}" -eq 0 ]]; then
        ok "$label"
    else
        err "$label${detail:+  → $detail}"
        (( _CHK_ERRORS += 1 )) || true
    fi
}

chkw() {
    local label="$1" rc="$2" detail="${3:-}"
    if [[ "${rc}" -eq 0 ]]; then
        ok "$label"
    else
        warn "$label${detail:+  → $detail}"
        (( _CHK_WARNS += 1 )) || true
    fi
}

# ── Interface réseau (partagée par polybar + checks) ─────────────────────────
NET_IF=$(ip route show default 2>/dev/null | awk '/default/{print $5; exit}')
NET_IF=${NET_IF:-eth0}
