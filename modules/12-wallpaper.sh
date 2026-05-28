#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

step "12. Wallpaper"
WP_DIR="$HOME/Images"
WP_FILE="$WP_DIR/samurai-jacket-5120x2160-18587.jpg"
WP_URL="https://4kwallpapers.com/images/wallpapers/samurai-jacket-5120x2160-18587.jpg"

mkdir -p "$WP_DIR" "$WP_DIR/Screenshots"
if [[ ! -f "$WP_FILE" ]]; then
    info "Téléchargement du wallpaper..."
    curl -fsSL --user-agent "Mozilla/5.0" -o "$WP_FILE" "$WP_URL" \
        && ok "Wallpaper téléchargé → $WP_FILE" \
        || warn "Téléchargement échoué — récupère l'image manuellement : $WP_URL"
else
    ok "Wallpaper déjà présent"
fi
