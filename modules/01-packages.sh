#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

step "1. Paquets"
sudo apt update -qq
sudo DEBIAN_FRONTEND=noninteractive apt install -y \
    i3-wm polybar picom kitty rofi \
    fonts-font-awesome fonts-noto-core feh \
    thunar gvfs-backends gvfs-fuse \
    udiskie \
    arandr \
    lxappearance qt5ct \
    papirus-icon-theme \
    pavucontrol blueman \
    dunst libnotify-bin \
    fonts-liberation \
    scrot imagemagick \
    zsh zsh-autosuggestions zsh-syntax-highlighting \
    fzf tmux btop bat zoxide \
    xclip xdotool git curl wget unzip \
    dex xss-lock network-manager \
    neovim mpv \
    zathura zathura-pdf-poppler \
    flameshot xarchiver thunar-archive-plugin \
    playerctl xautolock redshift-gtk \
    xdg-user-dirs ripgrep tealdeer \
    qt5-style-kvantum cava sassc \
    starship \
    fastfetch \
    pamixer \
    python3-pyqt6

# volumeicon — tray audio avec slider au clic (équivalent GNOME)
sudo apt install -y volumeicon-alsa 2>/dev/null \
    || sudo apt install -y volumeicon 2>/dev/null \
    || warn "volumeicon non trouvé — pasystray utilisé en fallback: apt install pasystray"

# eza peut s'appeler exa selon la version d'Ubuntu
apt install -y eza 2>/dev/null || apt install -y exa 2>/dev/null || true

# Sur Ubuntu/Debian, bat s'appelle batcat — on crée un lien symbolique
if command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(which batcat)" "$HOME/.local/bin/bat"
    ok "bat → lien vers batcat créé"
fi

ok "Paquets installés"

# ── Retirer le plugin VKB Qt6 ─────────────────────────────────────────────────
# Tiré en dépendance par qml6-module-qtquick-controls, ce plugin s'injecte dans
# SDDM et rend InputMethod= inefficace sur les thèmes non-breeze (Debian bug #1095604).
# Le mainteneur SDDM l'a lui-même retiré des Recommends dans 0.21.0+git20250502.
sudo DEBIAN_FRONTEND=noninteractive apt remove --autoremove -y \
    libqt6virtualkeyboard6 \
    qml6-module-qtquick-virtualkeyboard \
    qt6-virtualkeyboard-plugin 2>/dev/null || true
ok "Plugin VKB Qt6 retiré (Debian bug #1095604)"

# ── Désactiver Wayland dans GDM (si GDM3 présent) ────────────────────────────
if [[ -f /etc/gdm3/custom.conf ]]; then
    sudo sed -i 's/^#WaylandEnable=false/WaylandEnable=false/' /etc/gdm3/custom.conf
    if ! grep -q "WaylandEnable=false" /etc/gdm3/custom.conf; then
        sudo sed -i '/\[daemon\]/a WaylandEnable=false' /etc/gdm3/custom.conf
    fi
    ok "Wayland désactivé dans GDM3"
fi
