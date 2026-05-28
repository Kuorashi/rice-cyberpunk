#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

# ── Greenclip (presse-papiers) ────────────────────────────────────────────────
step "10. Greenclip"
if ! command -v greenclip &>/dev/null; then
    info "Téléchargement greenclip..."
    if curl -fsSL -o /tmp/greenclip \
        "https://github.com/erebe/greenclip/releases/download/v4.3/greenclip"; then
        chmod +x /tmp/greenclip
        sudo install -m 755 /tmp/greenclip /usr/local/bin/greenclip
        rm /tmp/greenclip
        ok "Greenclip installé"
    else
        warn "Échec téléchargement greenclip"
    fi
else
    ok "Greenclip déjà installé"
fi

mkdir -p "$HOME/.config/greenclip"
backup_file "$HOME/.config/greenclip/greenclip.toml"
cat <<EOF > "$HOME/.config/greenclip/greenclip.toml"
[greenclip]
  history_file = "${HOME}/.local/share/greenclip.history"
  max_history_length = 50
  max_selection_size_bytes = 0
  trim_space_from_selection = true
  prevent_duplicate_on_top = true
  static_history = []
EOF
ok "greenclip.toml écrit"

# ── Lockscreen (blurlock) ─────────────────────────────────────────────────────
step "10. Lockscreen (blurlock)"
mkdir -p "$HOME/.local/bin"
backup_file "$HOME/.local/bin/blurlock"
cat <<'EOF' > "$HOME/.local/bin/blurlock"
#!/usr/bin/env bash
TMPBG=$(mktemp /tmp/lock.XXXXXX.png)
scrot "$TMPBG"

W=$(identify -format "%w" "$TMPBG" 2>/dev/null || echo 1920)
H=$(identify -format "%h" "$TMPBG" 2>/dev/null || echo 1080)

CX=$((W/2)); CY=$((H/2))
R=72   # demi-taille du cadre (autour du cercle i3lock centré)
ARM=20 # longueur des bras L
TH=2   # épaisseur trait

L=$((CX-R)); T=$((CY-R)); RR=$((CX+R)); B=$((CY+R))

# Blur fort + teinture sombre + angles L rouges (identiques au cadre de l'horloge SDDM)
convert "$TMPBG" \
    -filter Gaussian -blur 0x14 \
    -fill "rgba(8,8,8,0.55)" \
    -draw "rectangle 0,0,${W},${H}" \
    -fill "#FF003C" \
    -draw "rectangle ${L},${T} $((L+ARM)),$((T+TH))" \
    -draw "rectangle ${L},${T} $((L+TH)),$((T+ARM))" \
    -draw "rectangle $((RR-ARM)),${T} ${RR},$((T+TH))" \
    -draw "rectangle $((RR-TH)),${T} ${RR},$((T+ARM))" \
    -draw "rectangle ${L},$((B-TH)) $((L+ARM)),${B}" \
    -draw "rectangle ${L},$((B-ARM)) $((L+TH)),${B}" \
    -draw "rectangle $((RR-ARM)),$((B-TH)) ${RR},${B}" \
    -draw "rectangle $((RR-TH)),$((B-ARM)) ${RR},${B}" \
    "$TMPBG"

i3lock -i "$TMPBG" --nofork
rm -f "$TMPBG"
EOF
chmod +x "$HOME/.local/bin/blurlock"

grep -q 'HOME/.local/bin' "$HOME/.profile" 2>/dev/null \
    || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.profile"
ok "blurlock écrit"

# ── Script volume — pamixer + OSD dunst intégré ───────────────────────────────
# pamixer --get-volume retourne un entier direct (pas de regex)
# dunstify avec x-dunst-stack-tag remplace la notif précédente (pas d'empilement)
step "10. Script volume"
backup_file "$HOME/.local/bin/volume"
cat <<'EOF' > "$HOME/.local/bin/volume"
#!/usr/bin/env bash
case "${1:-}" in
    up)   pamixer --increase 5 ;;
    down) pamixer --decrease 5 ;;
    mute) pamixer --toggle-mute ;;
esac

if pamixer --get-mute 2>/dev/null | grep -q "true"; then
    dunstify -a "volume" -u low -t 1500 \
        -h string:x-dunst-stack-tag:volume \
        -h int:value:0 \
        "󰖁 Volume" "Muet"
else
    VOL=$(pamixer --get-volume 2>/dev/null || echo 0)
    dunstify -a "volume" -u low -t 1500 \
        -h string:x-dunst-stack-tag:volume \
        -h int:value:"$VOL" \
        "󰕾 Volume" "${VOL}%"
fi
EOF
chmod +x "$HOME/.local/bin/volume"
ok "~/.local/bin/volume écrit (pamixer + dunst OSD)"
