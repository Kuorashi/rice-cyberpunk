#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

# ── SDDM — installation ───────────────────────────────────────────────────────
step "2. SDDM"

# Pré-configure debconf : évite le dialog interactif qui apparaît PENDANT
# apt install quand gdm3/lightdm sont déjà présents (le dialog liste les DM
# installés à l'instant T, donc sddm n'y figure pas encore → il faut répondre avant)
echo "sddm shared/default-x-display-manager select sddm" \
    | sudo debconf-set-selections

sudo DEBIAN_FRONTEND=noninteractive apt install -y sddm \
    qml6-module-qtquick \
    qml6-module-qtquick-controls \
    qml6-module-qtquick-layouts \
    xserver-xorg-input-libinput \
    xserver-xorg-input-all

if ! command -v sddm &>/dev/null; then
    err "Échec installation SDDM"
    exit 1
fi

# Désactive les autres DM (conflit au démarrage si plusieurs sont actifs)
sudo systemctl disable gdm3 gdm lightdm 2>/dev/null || true
sudo systemctl enable sddm 2>/dev/null || true

echo "/usr/bin/sddm" | sudo tee /etc/X11/default-display-manager > /dev/null
sudo DEBIAN_FRONTEND=noninteractive dpkg-reconfigure sddm 2>/dev/null || true
ok "SDDM installé et configuré comme display manager"

# ── Xorg VMware ───────────────────────────────────────────────────────────────
step "2. Xorg VMware"
sudo mkdir -p /etc/X11/xorg.conf.d
cat <<'EOF' | sudo tee /etc/X11/xorg.conf.d/10-vmware.conf > /dev/null
Section "Device"
    Identifier "VMware SVGA"
    Driver "modesetting"
EndSection

Section "InputClass"
    Identifier "libinput keyboard"
    MatchIsKeyboard "on"
    Driver "libinput"
EndSection

Section "InputClass"
    Identifier "libinput pointer"
    MatchIsPointer "on"
    Driver "libinput"
EndSection
EOF
ok "xorg.conf VMware + input libinput écrit"

# ── Configuration SDDM ────────────────────────────────────────────────────────
step "2. SDDM — configuration"
sudo mkdir -p /etc/sddm.conf.d

# Supprime d'anciens fichiers qui pourraient rester d'itérations précédentes
sudo rm -f /etc/sddm.conf.d/zz-no-vkbd.conf
sudo rm -f /etc/systemd/system/sddm.service.d/no-vkbd.conf

backup_file /etc/sddm.conf.d/cyberpunk.conf
cat <<'EOF' | sudo tee /etc/sddm.conf.d/cyberpunk.conf > /dev/null
[Theme]
Current=cyberpunk

[General]
HaltCommand=/usr/bin/systemctl poweroff
RebootCommand=/usr/bin/systemctl reboot
# InputMethod= vide = désactive le clavier virtuel Qt sans casser l'input physique
InputMethod=

[Users]
DefaultPath=/usr/local/sbin:/usr/local/bin:/usr/bin:/sbin:/bin
EOF
ok "SDDM configuré (thème cyberpunk, clavier virtuel désactivé)"

sudo systemctl daemon-reload 2>/dev/null || true

# ── Déploiement du thème ──────────────────────────────────────────────────────
step "2. SDDM — thème cyberpunk"
THEME_DIR="/usr/share/sddm/themes/cyberpunk"
THEME_SRC="$RICE_DIR/sddm-theme"

if [[ ! -d "$THEME_SRC" ]]; then
    err "Dossier $THEME_SRC absent"
    exit 1
fi

sudo mkdir -p "$THEME_DIR"
sudo cp -r "$THEME_SRC/." "$THEME_DIR/"

# Vérifie que les fichiers critiques sont en place
for f in Main.qml metadata.desktop; do
    if [[ ! -f "$THEME_DIR/$f" ]]; then
        err "$THEME_DIR/$f manquant après déploiement"
        exit 1
    fi
done

ok "Thème cyberpunk déployé → $THEME_DIR"

# ── Session i3 ────────────────────────────────────────────────────────────────
if [[ -f /usr/share/xsessions/i3.desktop ]]; then
    ok "Session i3 disponible pour SDDM"
else
    warn "/usr/share/xsessions/i3.desktop absent — installe i3 (module wm) avant de redémarrer"
fi

echo ""
info "Logs SDDM en cas de problème : journalctl -u sddm -b"
