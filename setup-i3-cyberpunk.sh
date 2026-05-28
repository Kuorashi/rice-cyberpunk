#!/usr/bin/env bash
# ══════════════════════════════════════════════
#  setup-i3-cyberpunk.sh  v2
#  Full cyberpunk rice — Ubuntu 26.04 / VMware
#
#  Usage:
#    ./setup-i3-cyberpunk.sh           → installation complète
#    ./setup-i3-cyberpunk.sh --check   → vérification sans rien modifier
# ══════════════════════════════════════════════

set -e

GREEN='\033[0;32m'; YELLOW='\033[1;33m'; CYAN='\033[0;36m'; RED='\033[0;31m'; NC='\033[0m'
ok()   { echo -e "${GREEN}[✓]${NC} $*"; }
info() { echo -e "${CYAN}[·]${NC} $*"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; }
err()  { echo -e "${RED}[✗]${NC} $*"; }
step() { echo -e "\n${CYAN}━━━ $* ━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"; }

NET_IF=$(ip route show default 2>/dev/null | awk '/default/{print $5; exit}')
NET_IF=${NET_IF:-eth0}

# ══════════════════════════════════════════════
#  MODE --check
# ══════════════════════════════════════════════

# Helpers de vérification
_CHK_ERRORS=0; _CHK_WARNS=0

pkg_ok()  { dpkg -l "$1" 2>/dev/null | grep -q "^ii"; }
bin_ok()  { command -v "$1" &>/dev/null; }
file_ok() { [ -f "$1" ]; }
dir_ok()  { [ -d "$1" ]; }
exec_ok() { [ -x "$1" ]; }

chk() {   # chk "label" $? [détail optionnel si échec]
    local label="$1" rc="$2" detail="${3:-}"
    if [ "${rc}" -eq 0 ]; then
        ok "$label"
    else
        err "$label${detail:+  → $detail}"
        (( _CHK_ERRORS += 1 )) || true
    fi
}
chkw() {  # warning (non bloquant)
    local label="$1" rc="$2" detail="${3:-}"
    if [ "${rc}" -eq 0 ]; then
        ok "$label"
    else
        warn "$label${detail:+  → $detail}"
        (( _CHK_WARNS += 1 )) || true
    fi
}

run_checks() {
    echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   Vérification du rice i3 cyberpunk                 ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"

    # ── Paquets apt ───────────────────────────────────────────────────────────
    step "Paquets apt"
    local pkgs=(i3-wm polybar picom kitty rofi lightdm slick-greeter
                thunar gvfs-backends udiskie arandr
                lxappearance qt5ct papirus-icon-theme
                pavucontrol blueman dunst libnotify-bin
                scrot imagemagick
                zsh fzf tmux btop zoxide xclip xdotool
                fonts-font-awesome fonts-noto-core fonts-liberation
                dex xss-lock tealdeer)
    for p in "${pkgs[@]}"; do
        pkg_ok "$p"; chk "$p" $?
    done
    # eza/exa — l'un ou l'autre
    { pkg_ok eza || pkg_ok exa; }; chk "eza ou exa" $?
    # bat peut s'appeler batcat
    { pkg_ok bat || pkg_ok batcat; }; chk "bat / batcat" $?

    # ── Binaires ──────────────────────────────────────────────────────────────
    step "Binaires dans PATH"
    for b in i3 polybar picom kitty rofi dunst greenclip udiskie fzf tmux btop zoxide; do
        bin_ok "$b"; chk "$b" $?
    done
    { bin_ok bat || bin_ok batcat; };   chk "bat / batcat" $?
    { bin_ok eza || bin_ok exa; };      chk "eza / exa" $?
    bin_ok starship;                    chkw "starship (prompt)" $? "installe via: curl -sS https://starship.rs/install.sh | sh"
    bin_ok zsh;                         chk  "zsh" $?
    bin_ok fastfetch;                   chkw "fastfetch" $? "apt install fastfetch ou binaire GitHub"
    bin_ok neovim || bin_ok nvim;       chk  "neovim" $?
    bin_ok mpv;                         chk  "mpv" $?
    bin_ok zathura;                     chk  "zathura" $?
    bin_ok flameshot;                   chk  "flameshot" $?
    bin_ok playerctl;                   chk  "playerctl" $?
    bin_ok xautolock;                   chk  "xautolock" $?
    bin_ok redshift;                    chk  "redshift" $?
    bin_ok rg;                          chk  "ripgrep (rg)" $?
    bin_ok cava;                        chkw "cava" $? "apt install cava"

    # ── Scripts locaux ────────────────────────────────────────────────────────
    step "Scripts"
    exec_ok "$HOME/.local/bin/blurlock";            chk  "blurlock exécutable" $?
    exec_ok "$HOME/.local/bin/volume";              chk  "volume script exécutable" $?
    exec_ok "$HOME/.config/rofi/powermenu.sh";      chk  "rofi/powermenu.sh exécutable" $?
    exec_ok "$HOME/.config/polybar/launch.sh";      chk  "polybar/launch.sh exécutable" $?

    # ── Fichiers de config ────────────────────────────────────────────────────
    step "Fichiers de configuration"
    local configs=(
        "$HOME/.config/i3/config"
        "$HOME/.config/polybar/config.ini"
        "$HOME/.config/picom/picom.conf"
        "$HOME/.config/dunst/dunstrc"
        "$HOME/.config/rofi/config.rasi"
        "$HOME/.config/rofi/powermenu.sh"
        "$HOME/.config/starship.toml"
        "$HOME/.config/greenclip/greenclip.toml"
        "$HOME/.config/fastfetch/config.jsonc"
        "$HOME/.config/gtk-3.0/settings.ini"
        "$HOME/.config/gtk-4.0/settings.ini"
        "$HOME/.config/qt5ct/qt5ct.conf"
        "$HOME/.gtkrc-2.0"
        "$HOME/.icons/default/index.theme"
        "$HOME/.Xresources"
        "$HOME/.zshrc"
        "$HOME/.tmux.conf"
        "$HOME/.config/nvim/init.lua"
        "$HOME/.config/redshift.conf"
    )
    for f in "${configs[@]}"; do
        file_ok "$f"; chk "${f/#$HOME/~}" $?
    done

    # ── Syntaxe i3 ────────────────────────────────────────────────────────────
    step "Syntaxe i3 config"
    if bin_ok i3 && file_ok "$HOME/.config/i3/config"; then
        local i3out
        i3out=$(i3 -C -c "$HOME/.config/i3/config" 2>&1) && rc=0 || rc=$?
        if [ $rc -eq 0 ]; then
            ok "i3 config: syntaxe valide"
        else
            err "i3 config: erreurs de syntaxe"
            (( _CHK_ERRORS += 1 )) || true
            echo "$i3out" | grep -i "error\|ERROR" | head -8 | while IFS= read -r line; do
                echo -e "    ${RED}▸${NC} $line"
            done
        fi
    else
        warn "i3 ou config absent — syntaxe non vérifiable"
    fi

    # ── Polices ───────────────────────────────────────────────────────────────
    step "Polices"
    fc-list 2>/dev/null | grep -qi "JetBrainsMono\|JetBrains Mono";  chk  "JetBrains Mono Nerd Font" $? "télécharge via le script (section 5)"
    fc-list 2>/dev/null | grep -qi "FontAwesome\|Font Awesome";       chk  "FontAwesome" $?
    fc-list 2>/dev/null | grep -qi "Noto Sans";                        chk  "Noto Sans" $?
    fc-list 2>/dev/null | grep -qi "Liberation";                       chkw "fonts-liberation" $?

    # ── Tokyo Night GTK ───────────────────────────────────────────────────────
    step "Tokyo Night GTK / Kvantum"
    dir_ok "$HOME/.themes/Tokyonight-Dark";  chk  "Tokyo Night GTK theme" $? "clonage via section 23"
    grep -q "Tokyonight" "$HOME/.config/gtk-3.0/settings.ini" 2>/dev/null
    chk "gtk-3.0 → Tokyonight-Dark" $?
    file_ok "$HOME/.config/Kvantum/kvantum.kvconfig"; chkw "Kvantum config" $?
    grep -q 'style=kvantum' "$HOME/.config/qt5ct/qt5ct.conf" 2>/dev/null
    chkw "qt5ct → kvantum" $?

    # ── Curseur ───────────────────────────────────────────────────────────────
    step "Curseur"
    dir_ok "$HOME/.local/share/icons/Bibata-Modern-Ice";   chk "Bibata-Modern-Ice installé" $? "télécharge via le script (section 6)"
    grep -q "Bibata" "$HOME/.icons/default/index.theme" 2>/dev/null; chk "default cursor → Bibata" $?
    grep -q "Bibata" "$HOME/.Xresources" 2>/dev/null;      chk ".Xresources → Bibata" $?

    # ── Wallpaper & dossiers ──────────────────────────────────────────────────
    step "Wallpaper & dossiers"
    file_ok "$HOME/Images/samurai-jacket-5120x2160-18587.jpg";  chk "wallpaper présent" $? "télécharge via: section 21 du script"
    dir_ok "$HOME/Images/Screenshots";                           chk "dossier Screenshots" $?

    # ── Display manager ───────────────────────────────────────────────────────
    step "Display manager"
    [ "$(cat /etc/X11/default-display-manager 2>/dev/null)" = "/usr/sbin/lightdm" ]
    chk "lightdm = display manager par défaut" $?
    file_ok "/etc/lightdm/slick-greeter.conf";   chk "/etc/lightdm/slick-greeter.conf" $?
    file_ok "/etc/lightdm/lightdm.conf";         chk "/etc/lightdm/lightdm.conf" $?
    file_ok "/etc/X11/xorg.conf.d/10-vmware.conf"; chk "xorg.conf VMware" $?
    systemctl is-active lightdm &>/dev/null;     chkw "service lightdm actif" $? "normal si en TTY avant reboot"

    # ── Shell ─────────────────────────────────────────────────────────────────
    step "Shell"
    getent passwd "$(whoami)" | cut -d: -f7 | grep -q "zsh"
    chk "shell par défaut = zsh" $? "lance: chsh -s $(which zsh 2>/dev/null || echo zsh)"
    dir_ok "$HOME/.oh-my-zsh";   chk "Oh My Zsh installé" $?
    dir_ok "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions";     chk "plugin zsh-autosuggestions" $?
    dir_ok "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"; chk "plugin zsh-syntax-highlighting" $?
    grep -q "QT_QPA_PLATFORMTHEME" "$HOME/.profile" 2>/dev/null || \
    grep -q "QT_QPA_PLATFORMTHEME" "$HOME/.zshrc" 2>/dev/null
    chk "QT_QPA_PLATFORMTHEME exporté" $?

    # ── Réseau Polybar ────────────────────────────────────────────────────────
    step "Réseau (Polybar)"
    local poly_if
    poly_if=$(grep -A2 '\[module/network\]' "$HOME/.config/polybar/config.ini" 2>/dev/null \
              | awk '/^interface/{print $3}')
    if [ -n "$poly_if" ]; then
        ip link show "$poly_if" &>/dev/null
        chk "interface Polybar '$poly_if' existe" $? \
            "interfaces dispo: $(ip -o link show | awk -F': ' '{print $2}' | grep -v lo | tr '\n' ' ')"
    else
        warn "interface réseau non trouvée dans polybar/config.ini"
        (( _CHK_WARNS += 1 )) || true
    fi
    # Vérifier que l'interface dans la config correspond à la route par défaut
    if [ -n "$poly_if" ] && [ -n "$NET_IF" ] && [ "$poly_if" != "$NET_IF" ]; then
        warn "Polybar utilise '$poly_if' mais la route par défaut utilise '$NET_IF'"
        (( _CHK_WARNS += 1 )) || true
    fi

    # ── Résumé ────────────────────────────────────────────────────────────────
    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    if [ "$_CHK_ERRORS" -eq 0 ] && [ "$_CHK_WARNS" -eq 0 ]; then
        echo -e "${GREEN}  Tout est OK — aucune erreur, aucun avertissement.${NC}"
    elif [ "$_CHK_ERRORS" -eq 0 ]; then
        echo -e "${YELLOW}  $_CHK_WARNS avertissement(s) — aucune erreur bloquante.${NC}"
    else
        echo -e "${RED}  $_CHK_ERRORS erreur(s)${NC}, ${YELLOW}$_CHK_WARNS avertissement(s)${NC}"
        echo -e "  Relance ${CYAN}./setup-i3-cyberpunk.sh${NC} pour corriger les manquants."
    fi
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    return "$_CHK_ERRORS"
}

# ── Dispatch argument ─────────────────────────────────────────────────────────
if [[ "${1:-}" == "--check" ]]; then
    run_checks
    exit $?
elif [[ "${1:-}" == "--help" || "${1:-}" == "-h" ]]; then
    echo "Usage: $0 [--check]"
    echo "  (sans argument)  Installation complète du rice"
    echo "  --check          Vérifie l'état sans rien modifier"
    exit 0
fi

# ── 1. Paquets ────────────────────────────────────────────────────────────────
step "1. Paquets"
sudo apt update -qq
sudo apt install -y \
    i3-wm polybar picom kitty rofi lightdm slick-greeter \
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
    qt5-style-kvantum cava sassc pasystray

# eza peut s'appeler exa sur certaines versions
apt install -y eza 2>/dev/null || apt install -y exa 2>/dev/null || true

# Sur Ubuntu/Debian, bat s'appelle batcat — on crée un lien
if command -v batcat &>/dev/null && ! command -v bat &>/dev/null; then
    mkdir -p "$HOME/.local/bin"
    ln -sf "$(which batcat)" "$HOME/.local/bin/bat"
fi

ok "Paquets installés"

# ── 2. Désactiver Wayland dans GDM ───────────────────────────────────────────
if [ -f /etc/gdm3/custom.conf ]; then
    sudo sed -i 's/^#WaylandEnable=false/WaylandEnable=false/' /etc/gdm3/custom.conf
    if ! grep -q "WaylandEnable=false" /etc/gdm3/custom.conf; then
        sudo sed -i '/\[daemon\]/a WaylandEnable=false' /etc/gdm3/custom.conf
    fi
    ok "Wayland désactivé dans GDM3"
fi

# ── 3. LightDM default ───────────────────────────────────────────────────────
step "3. LightDM"
echo "/usr/sbin/lightdm" | sudo tee /etc/X11/default-display-manager > /dev/null
sudo dpkg-reconfigure -f noninteractive lightdm 2>/dev/null || true
ok "LightDM configuré"

# ── 4. Xorg VMware ───────────────────────────────────────────────────────────
step "4. Xorg"
sudo mkdir -p /etc/X11/xorg.conf.d
cat <<'EOF' | sudo tee /etc/X11/xorg.conf.d/10-vmware.conf > /dev/null
Section "Device"
    Identifier "VMware SVGA"
    Driver "modesetting"
EndSection
EOF
ok "xorg.conf VMware écrit"

# ── 5. Nerd Font (JetBrains Mono) ────────────────────────────────────────────
step "5. Nerd Font"
NF_DIR="$HOME/.local/share/fonts/NerdFonts"
mkdir -p "$NF_DIR"
if [ ! -f "$NF_DIR/JetBrainsMonoNerdFont-Regular.ttf" ]; then
    info "Téléchargement JetBrains Mono NF..."
    if curl -fsSL -o /tmp/JetBrainsMono.zip \
        "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.2.1/JetBrainsMono.zip"; then
        unzip -q -o /tmp/JetBrainsMono.zip -d "$NF_DIR" '*.ttf'
        rm /tmp/JetBrainsMono.zip
        fc-cache -fv > /dev/null 2>&1
        ok "JetBrains Mono NF installée"
    else
        warn "Échec — installe manuellement depuis nerdfonts.com"
    fi
else
    ok "JetBrains Mono NF déjà présente"
fi

# ── 6. Curseur Bibata ─────────────────────────────────────────────────────────
step "6. Curseur Bibata"
CURSOR_DIR="$HOME/.local/share/icons"
mkdir -p "$CURSOR_DIR"
if [ ! -d "$CURSOR_DIR/Bibata-Modern-Ice" ]; then
    info "Téléchargement Bibata-Modern-Ice..."
    if curl -fsSL -o /tmp/Bibata.tar.xz \
        "https://github.com/ful1e5/Bibata_Cursor/releases/download/v2.0.7/Bibata-Modern-Ice.tar.xz"; then
        tar -xf /tmp/Bibata.tar.xz -C "$CURSOR_DIR"
        rm /tmp/Bibata.tar.xz
        ok "Bibata-Modern-Ice installé"
    else
        warn "Échec téléchargement Bibata"
    fi
else
    ok "Bibata-Modern-Ice déjà présent"
fi

mkdir -p "$HOME/.icons/default"
cat <<'EOF' > "$HOME/.icons/default/index.theme"
[Icon Theme]
Name=Default
Comment=Default Cursor Theme
Inherits=Bibata-Modern-Ice
EOF

cat <<'EOF' > "$HOME/.Xresources"
Xcursor.theme: Bibata-Modern-Ice
Xcursor.size: 24
EOF

# ── 7. Greenclip (clipboard) ─────────────────────────────────────────────────
step "7. Greenclip"
if ! command -v greenclip &>/dev/null; then
    info "Téléchargement greenclip..."
    if curl -fsSL -o /tmp/greenclip \
        "https://github.com/erebe/greenclip/releases/download/v4.2/greenclip"; then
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
cat <<EOF > "$HOME/.config/greenclip/greenclip.toml"
[greenclip]
  history_file = "${HOME}/.local/share/greenclip.history"
  max_history_length = 50
  max_selection_size_bytes = 0
  trim_space_from_selection = true
  prevent_duplicate_on_top = true
  static_history = []
EOF

# ── 8. Lockscreen (blurlock) ─────────────────────────────────────────────────
step "8. Lockscreen"
mkdir -p "$HOME/.local/bin"
cat <<'EOF' > "$HOME/.local/bin/blurlock"
#!/usr/bin/env bash
TMPBG=$(mktemp /tmp/lock.XXXXXX.png)
scrot "$TMPBG"
convert "$TMPBG" -filter Gaussian -blur 0x8 "$TMPBG"
i3lock -i "$TMPBG" --nofork
rm -f "$TMPBG"
EOF
chmod +x "$HOME/.local/bin/blurlock"

grep -q 'HOME/.local/bin' "$HOME/.profile" 2>/dev/null \
    || echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.profile"
ok "blurlock écrit"

# ── 9. i3 config ─────────────────────────────────────────────────────────────
step "9. i3 config"
mkdir -p "$HOME/.config/i3" "$HOME/Images/Screenshots"

cat <<'EOF' > "$HOME/.config/i3/config"
# i3 config — Cyberpunk / Tokyo Night
set $mod Mod4

font pango:JetBrainsMono Nerd Font 10

# Autostart
exec --no-startup-id dex --autostart --environment i3
exec_always --no-startup-id picom -b
exec --no-startup-id dunst
exec --no-startup-id udiskie
exec --no-startup-id greenclip daemon
exec --no-startup-id nm-applet
exec --no-startup-id pasystray --notify=none
exec --no-startup-id conky -c ~/.config/conky/cheatsheet.conf
exec --no-startup-id xss-lock --transfer-sleep-lock -- ~/.local/bin/blurlock
exec --no-startup-id xautolock -time 10 -locker ~/.local/bin/blurlock -detectsleep
exec --no-startup-id redshift-gtk
exec --no-startup-id xdg-user-dirs-update
exec_always --no-startup-id feh --bg-fill ~/Images/samurai-jacket-5120x2160-18587.jpg
exec_always --no-startup-id ~/.config/polybar/launch.sh
exec --no-startup-id vmware-user-suid-manager
exec --no-startup-id kitty --title=scratchpad
exec --no-startup-id kitty --title=cava -e cava

# Scratchpad kitty
for_window [title="^scratchpad$"] floating enable, resize set 1200 700, move position center, move scratchpad
bindsym $mod+F12 [title="^scratchpad$"] scratchpad show
bindsym $mod+Shift+F12 move scratchpad

# Cava (visualiseur audio — toggle Mod+F11)
for_window [title="^cava$"] floating enable, resize set 900 260, move position center, move scratchpad
bindsym $mod+F11 [title="^cava$"] scratchpad show

# Volume (avec notification dunst)
bindsym XF86AudioRaiseVolume exec --no-startup-id ~/.local/bin/volume up
bindsym XF86AudioLowerVolume exec --no-startup-id ~/.local/bin/volume down
bindsym XF86AudioMute        exec --no-startup-id ~/.local/bin/volume mute
bindsym XF86AudioMicMute     exec --no-startup-id pactl set-source-mute @DEFAULT_SOURCE@ toggle

# Media keys
bindsym XF86AudioPlay exec --no-startup-id playerctl play-pause
bindsym XF86AudioNext exec --no-startup-id playerctl next
bindsym XF86AudioPrev exec --no-startup-id playerctl previous

floating_modifier $mod
tiling_drag modifier titlebar

# Lanceurs
bindsym $mod+Return exec kitty
bindsym $mod+Shift+a kill
bindsym $mod+d exec rofi -show drun -show-icons
bindsym $mod+c exec rofi -modi "clipboard:greenclip print" -show clipboard -run-command '{cmd}'
bindsym $mod+Shift+e exec ~/.config/rofi/powermenu.sh
bindsym Print       exec --no-startup-id flameshot gui
bindsym $mod+Print  exec --no-startup-id flameshot full -p ~/Images/Screenshots

# Focus (AZERTY : j k l m)
bindsym $mod+j focus left
bindsym $mod+k focus down
bindsym $mod+l focus up
bindsym $mod+m focus right
bindsym $mod+Left  focus left
bindsym $mod+Down  focus down
bindsym $mod+Up    focus up
bindsym $mod+Right focus right

# Move
bindsym $mod+Shift+j move left
bindsym $mod+Shift+k move down
bindsym $mod+Shift+l move up
bindsym $mod+Shift+m move right
bindsym $mod+Shift+Left  move left
bindsym $mod+Shift+Down  move down
bindsym $mod+Shift+Up    move up
bindsym $mod+Shift+Right move right

# Layout
bindsym $mod+h split h
bindsym $mod+v split v
bindsym $mod+f fullscreen toggle
bindsym $mod+s layout stacking
bindsym $mod+z layout tabbed
bindsym $mod+e layout toggle split
bindsym $mod+Shift+space floating toggle
bindsym $mod+space focus mode_toggle
bindsym $mod+q focus parent

# Workspaces (AZERTY)
set $ws1  "1"
set $ws2  "2"
set $ws3  "3"
set $ws4  "4"
set $ws5  "5"
set $ws6  "6"
set $ws7  "7"
set $ws8  "8"
set $ws9  "9"
set $ws10 "10"

bindsym $mod+ampersand   workspace number $ws1
bindsym $mod+eacute      workspace number $ws2
bindsym $mod+quotedbl    workspace number $ws3
bindsym $mod+apostrophe  workspace number $ws4
bindsym $mod+parenleft   workspace number $ws5
bindsym $mod+minus       workspace number $ws6
bindsym $mod+egrave      workspace number $ws7
bindsym $mod+underscore  workspace number $ws8
bindsym $mod+ccedilla    workspace number $ws9
bindsym $mod+agrave      workspace number $ws10

bindsym $mod+Shift+ampersand  move container to workspace number $ws1
bindsym $mod+Shift+eacute     move container to workspace number $ws2
bindsym $mod+Shift+quotedbl   move container to workspace number $ws3
bindsym $mod+Shift+apostrophe move container to workspace number $ws4
bindsym $mod+Shift+5          move container to workspace number $ws5
bindsym $mod+Shift+minus      move container to workspace number $ws6
bindsym $mod+Shift+egrave     move container to workspace number $ws7
bindsym $mod+Shift+underscore move container to workspace number $ws8
bindsym $mod+Shift+ccedilla   move container to workspace number $ws9
bindsym $mod+Shift+agrave     move container to workspace number $ws10

bindsym $mod+Shift+c reload
bindsym $mod+Shift+r restart

mode "resize" {
    bindsym j      resize shrink width  10 px or 10 ppt
    bindsym k      resize grow   height 10 px or 10 ppt
    bindsym l      resize shrink height 10 px or 10 ppt
    bindsym m      resize grow   width  10 px or 10 ppt
    bindsym Left   resize shrink width  10 px or 10 ppt
    bindsym Down   resize grow   height 10 px or 10 ppt
    bindsym Up     resize shrink height 10 px or 10 ppt
    bindsym Right  resize grow   width  10 px or 10 ppt
    bindsym Return mode "default"
    bindsym Escape mode "default"
    bindsym $mod+r mode "default"
}
bindsym $mod+r mode "resize"

# Gaps & borders
gaps top 55
gaps inner 4
gaps outer 0
default_border pixel 2
default_floating_border pixel 2
hide_edge_borders smart

# Couleurs cyberpunk — bordure cyan active, indicateur magenta
# class                 border   background text     indicator child_border
client.focused          #00d4ff  #1a1b26    #c0caf5  #bb9af7   #00d4ff
client.focused_inactive #24283b  #1a1b26    #565f89  #24283b   #24283b
client.unfocused        #1a1b26  #1a1b26    #414868  #1a1b26   #1a1b26
client.urgent           #f7768e  #2d1b1e    #f7768e  #f7768e   #f7768e
client.background       #1a1b26

# Floating rules
for_window [class="Thunar"]          floating enable
for_window [class="Pavucontrol"]     floating enable
for_window [class="Arandr"]          floating enable
for_window [class="Blueman-manager"] floating enable
for_window [class="flameshot"]       floating enable
for_window [class="mpv"]             floating enable, resize set 1280 720, move position center
for_window [class="Zathura"]         floating disable
EOF

ok "~/.config/i3/config écrit"

# ── 10. Polybar config — 4 îlots ─────────────────────────────────────────────
step "10. Polybar (4 îlots)"
mkdir -p "$HOME/.config/polybar"

# Détection résolution pour centrage dynamique de l'îlot horloge
SCREEN_W=$(xrandr --current 2>/dev/null | awk '/\* /{split($1,a,"x"); print a[1]; exit}')
SCREEN_W=${SCREEN_W:-1920}
CLOCK_W=200
CTRL_W=200
SYS_W=310
GAP=8
CLOCK_OFFSET=$(( (SCREEN_W - CLOCK_W) / 2 ))
CTRL_OFFSET=$(( SCREEN_W - CTRL_W - GAP ))
SYS_OFFSET=$(( SCREEN_W - CTRL_W - GAP - SYS_W - GAP ))

cat > "$HOME/.config/polybar/config.ini" <<EOF
[colors]
background = #1a1b26
foreground = #a9b1d6
primary    = #00d4ff
secondary  = #bb9af7
alert      = #f7768e
disabled   = #565f89
green      = #9ece6a

; ─── Îlot 1 : Workspaces ─────────────────────────────────────────────────────
[bar/workspaces]
width    = 240
height   = 28pt
radius   = 12
offset-x = 8
offset-y = 8
background        = \${colors.background}
foreground        = \${colors.foreground}
padding-left      = 1
padding-right     = 1
module-margin     = 0
font-0            = "JetBrainsMono Nerd Font:size=10;2"
modules-center    = xworkspaces
cursor-click      = pointer
override-redirect = true
enable-ipc        = true

; ─── Îlot 2 : Horloge / Calendrier ──────────────────────────────────────────
[bar/clock]
width    = ${CLOCK_W}
height   = 28pt
radius   = 12
offset-x = ${CLOCK_OFFSET}
offset-y = 8
background        = \${colors.background}
foreground        = \${colors.foreground}
padding-left      = 2
padding-right     = 2
module-margin     = 1
font-0            = "JetBrainsMono Nerd Font:size=10;2"
font-1            = "JetBrainsMono Nerd Font Mono:size=14;3"
modules-center    = date
cursor-click      = pointer
override-redirect = true
enable-ipc        = true

; ─── Îlot 3 : CPU / RAM / Réseau ─────────────────────────────────────────────
[bar/system]
width    = ${SYS_W}
height   = 28pt
radius   = 12
offset-x = ${SYS_OFFSET}
offset-y = 8
background        = \${colors.background}
foreground        = \${colors.foreground}
padding-left      = 2
padding-right     = 2
module-margin     = 1
font-0            = "JetBrainsMono Nerd Font:size=10;2"
modules-center    = cpu memory network
cursor-click      = pointer
override-redirect = true
enable-ipc        = true

; ─── Îlot 4 : Son / Bluetooth / Tray ─────────────────────────────────────────
[bar/controls]
width    = ${CTRL_W}
height   = 28pt
radius   = 12
offset-x = ${CTRL_OFFSET}
offset-y = 8
background        = \${colors.background}
foreground        = \${colors.foreground}
padding-left      = 2
padding-right     = 2
module-margin     = 1
font-0            = "JetBrainsMono Nerd Font:size=10;2"
tray-position     = right
tray-padding      = 4
tray-maxsize      = 18
modules-center    = pulseaudio bluetooth
cursor-click      = pointer
override-redirect = true
enable-ipc        = true

; ─── Modules ──────────────────────────────────────────────────────────────────

[module/xworkspaces]
type           = internal/xworkspaces
pin-workspaces = true
label-active            = %name%
label-active-foreground = \${colors.primary}
label-active-underline  = \${colors.primary}
label-active-padding    = 3
label-occupied          = %name%
label-occupied-padding  = 3
label-occupied-foreground = \${colors.foreground}
label-urgent            = %name%
label-urgent-background = \${colors.alert}
label-urgent-foreground = #1a1b26
label-urgent-padding    = 3
label-empty             = %name%
label-empty-foreground  = \${colors.disabled}
label-empty-padding     = 3

[module/date]
type             = internal/date
interval         = 1
date             = %H:%M
date-alt         = %a %d %b  %H:%M:%S
label            = %date%
label-foreground = \${colors.primary}
format-prefix    = "󰃰 "
format-prefix-foreground = \${colors.secondary}

[module/cpu]
type            = internal/cpu
interval        = 2
format-prefix   = "󰻠 "
format-prefix-foreground = \${colors.primary}
label           = %percentage%%
label-warn      = %percentage%%
label-warn-foreground = \${colors.alert}
warn-percentage = 80

[module/memory]
type            = internal/memory
interval        = 2
format-prefix   = "󰍛 "
format-prefix-foreground = \${colors.secondary}
label           = %percentage_used%%
label-warn      = %percentage_used%%
label-warn-foreground = \${colors.alert}
warn-percentage = 85

[module/network]
type      = internal/network
interface = ${NET_IF}
interval  = 3
format-connected-prefix   = "󰤨 "
format-connected-prefix-foreground = \${colors.green}
label-connected           = %downspeed:8%
format-disconnected-prefix   = "󰤭 "
format-disconnected-prefix-foreground = \${colors.alert}
label-disconnected        = offline

[module/pulseaudio]
type                    = internal/pulseaudio
use-ui-max              = false
format-volume-prefix    = "󰕾 "
format-volume-prefix-foreground = \${colors.primary}
format-volume           = <label-volume>
label-volume            = %percentage%%
label-muted             = "󰖁 muted"
label-muted-foreground  = \${colors.disabled}
click-right             = pavucontrol

[module/bluetooth]
type              = custom/script
exec              = bluetoothctl show 2>/dev/null | grep -q "Powered: yes" && echo "󰂯" || echo "󰂲"
interval          = 5
format-foreground = \${colors.secondary}
click-left        = blueman-manager

[settings]
screenchange-reload = true
pseudo-transparency = true
EOF

# ── 11. Polybar launch.sh ─────────────────────────────────────────────────────
cat <<'EOF' > "$HOME/.config/polybar/launch.sh"
#!/usr/bin/env bash
killall -q polybar
while pgrep -u $UID -x polybar >/dev/null; do sleep 1; done
for bar in workspaces clock system controls; do
    polybar "$bar" 2>&1 | tee -a /tmp/polybar.log & disown
done
EOF
chmod +x "$HOME/.config/polybar/launch.sh"
ok "Polybar 4 îlots écrits (interface: ${NET_IF}, écran détecté: ${SCREEN_W}px)"

# ── 12. Rofi + power menu ─────────────────────────────────────────────────────
step "12. Rofi"
mkdir -p "$HOME/.config/rofi"

cat <<'EOF' > "$HOME/.config/rofi/config.rasi"
configuration {
    font:            "JetBrainsMono Nerd Font 12";
    show-icons:      true;
    icon-theme:      "Papirus-Dark";
    display-drun:    " Apps";
    display-run:     " Run";
    display-window:  " Windows";
    drun-display-format: "{name}";
}

* {
    background-color:          #1a1b26;
    border-color:              #7aa2f7;
    text-color:                #a9b1d6;
    selected-background-color: #24283b;
    selected-text-color:       #c0caf5;
    normal-background:         #1a1b26;
    normal-foreground:         #a9b1d6;
    active-background:         #24283b;
    active-foreground:         #7aa2f7;
    urgent-background:         #1a1b26;
    urgent-foreground:         #f7768e;
}

window {
    background-color: @background-color;
    border:           2px;
    border-color:     @border-color;
    border-radius:    12px;
    padding:          16px;
    width:            520px;
}

mainbox  { background-color: @background-color; }
inputbar { background-color: @background-color; padding: 8px 12px; }
prompt   { background-color: @background-color; text-color: @border-color; }
entry    { background-color: @background-color; text-color: @text-color; }
listview { background-color: @background-color; padding: 4px 0; }
element  { background-color: @background-color; padding: 8px 12px; border-radius: 8px; }
element selected { background-color: @selected-background-color; text-color: @selected-text-color; }
element-text { background-color: transparent; text-color: inherit; }
element-icon { background-color: transparent; }
EOF

cat <<'EOF' > "$HOME/.config/rofi/powermenu.sh"
#!/usr/bin/env bash
LOCK="󰌾  Lock"
SUSPEND="󰤄  Suspend"
LOGOUT="󰍃  Logout"
REBOOT="  Reboot"
SHUTDOWN="󰐥  Shutdown"

CHOICE=$(printf '%s\n' "$LOCK" "$SUSPEND" "$LOGOUT" "$REBOOT" "$SHUTDOWN" | \
    rofi -dmenu -p "  Power" \
         -theme-str 'window { width: 240px; }' \
         -theme-str 'listview { lines: 5; }')

case "$CHOICE" in
    "$LOCK")     ~/.local/bin/blurlock ;;
    "$SUSPEND")  systemctl suspend ;;
    "$LOGOUT")   i3-msg exit ;;
    "$REBOOT")   systemctl reboot ;;
    "$SHUTDOWN") systemctl poweroff ;;
esac
EOF
chmod +x "$HOME/.config/rofi/powermenu.sh"
ok "Rofi + power menu configurés"

# ── 13. Picom (blur + coins arrondis) ─────────────────────────────────────────
step "13. Picom"
mkdir -p "$HOME/.config/picom"
cat <<'EOF' > "$HOME/.config/picom/picom.conf"
backend        = "glx";
vsync          = true;
glx-no-stencil = true;

# Ombres portées — plus marquées pour l'effet verre
shadow          = true;
shadow-radius   = 20;
shadow-offset-x = -20;
shadow-offset-y = -20;
shadow-opacity  = 0.65;
shadow-exclude = [
    "name = 'Notification'",
    "class_g = 'Polybar'",
    "_GTK_FRAME_EXTENTS@:c"
];

# Fondu
fading        = true;
fade-in-step  = 0.03;
fade-out-step = 0.03;

# Transparence — verre dépoli
inactive-opacity          = 0.80;
active-opacity            = 0.95;
frame-opacity             = 0.80;
inactive-opacity-override = false;
opacity-rule = [
    "92:class_g = 'kitty' && focused",
    "72:class_g = 'kitty' && !focused",
    "85:class_g = 'Rofi'",
    "88:class_g = 'dunst'",
    "90:class_g = 'Zathura'"
];

# Blur dual_kawase fort — effet liquid glass
blur-method           = "dual_kawase";
blur-strength         = 14;
blur-background       = true;
blur-background-frame = true;
blur-background-fixed = false;
blur-exclude = [
    "window_type = 'dock'",
    "window_type = 'desktop'",
    "_GTK_FRAME_EXTENTS@:c",
    "class_g = 'slop'"
];

# Coins arrondis
corner-radius = 12;
rounded-corners-exclude = [
    "window_type = 'dock'",
    "window_type = 'desktop'"
];

# use-damage désactivé pour éviter les artefacts avec un blur fort
use-damage             = false;
detect-rounded-corners = true;
detect-client-opacity  = true;
detect-transient       = true;

rules: ({
    match = "window_type = 'dock' || window_type = 'desktop' || _GTK_FRAME_EXTENTS@";
    blur-background = false;
}, {
    match = "window_type = 'tooltip'";
    fade    = false;
    shadow  = false;
    opacity = 0.85;
}, {
    match = "class_g = 'kitty'";
    blur-background = true;
});
EOF
ok "picom.conf écrit (dual_kawase blur, corner-radius 12)"

# ── 14. Dunst ─────────────────────────────────────────────────────────────────
step "14. Dunst"
mkdir -p "$HOME/.config/dunst"
cat <<'EOF' > "$HOME/.config/dunst/dunstrc"
[global]
    monitor         = 0
    follow          = mouse
    width           = 320
    height          = 200
    origin          = top-right
    offset          = 12x48
    notification_limit = 5
    progress_bar    = true
    progress_bar_height = 10
    frame_width     = 2
    frame_color     = "#7aa2f7"
    gap_size        = 6
    padding         = 12
    horizontal_padding = 12
    font            = JetBrainsMono Nerd Font 10
    markup          = full
    format          = "<b>%s</b>\n%b"
    alignment       = left
    corner_radius   = 10
    icon_theme      = "Papirus-Dark"
    enable_recursive_icon_lookup = true
    max_icon_size   = 32
    mouse_left_click  = close_current
    mouse_right_click = close_all

[urgency_low]
    background  = "#1a1b26"
    foreground  = "#a9b1d6"
    frame_color = "#414868"
    timeout     = 4

[urgency_normal]
    background  = "#1a1b26"
    foreground  = "#c0caf5"
    frame_color = "#7aa2f7"
    timeout     = 6

[urgency_critical]
    background  = "#1a1b26"
    foreground  = "#f7768e"
    frame_color = "#f7768e"
    timeout     = 0
EOF
ok "dunstrc écrit (Tokyo Night)"

# ── 15. GTK / Qt theming ──────────────────────────────────────────────────────
step "15. GTK + Qt"

cat <<'EOF' > "$HOME/.gtkrc-2.0"
gtk-theme-name="Adwaita-dark"
gtk-icon-theme-name="Papirus-Dark"
gtk-font-name="JetBrainsMono Nerd Font 10"
gtk-cursor-theme-name="Bibata-Modern-Ice"
gtk-cursor-theme-size=24
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle="hintfull"
gtk-xft-rgba="rgb"
EOF

mkdir -p "$HOME/.config/gtk-3.0"
cat <<'EOF' > "$HOME/.config/gtk-3.0/settings.ini"
[Settings]
gtk-theme-name=Adwaita-dark
gtk-icon-theme-name=Papirus-Dark
gtk-font-name=JetBrainsMono Nerd Font 10
gtk-cursor-theme-name=Bibata-Modern-Ice
gtk-cursor-theme-size=24
gtk-application-prefer-dark-theme=1
gtk-xft-antialias=1
gtk-xft-hinting=1
gtk-xft-hintstyle=hintfull
gtk-xft-rgba=rgb
EOF

mkdir -p "$HOME/.config/gtk-4.0"
cat <<'EOF' > "$HOME/.config/gtk-4.0/settings.ini"
[Settings]
gtk-application-prefer-dark-theme=1
gtk-icon-theme-name=Papirus-Dark
gtk-cursor-theme-name=Bibata-Modern-Ice
gtk-font-name=JetBrainsMono Nerd Font 10
EOF

mkdir -p "$HOME/.config/qt5ct"
cat <<'EOF' > "$HOME/.config/qt5ct/qt5ct.conf"
[Appearance]
icon_theme=Papirus-Dark
style=Adwaita-Dark

[Fonts]
fixed="JetBrainsMono Nerd Font,10,-1,5,50,0,0,0,0,0"
general="JetBrainsMono Nerd Font,10,-1,5,50,0,0,0,0,0"
EOF

grep -q 'QT_QPA_PLATFORMTHEME' "$HOME/.profile" 2>/dev/null \
    || echo 'export QT_QPA_PLATFORMTHEME=qt5ct' >> "$HOME/.profile"
ok "GTK2/3/4 + Qt5ct configurés"

# ── 16. LightDM slick-greeter ─────────────────────────────────────────────────
step "16. LightDM greeter"
cat <<EOF | sudo tee /etc/lightdm/slick-greeter.conf > /dev/null
[Greeter]
background=${HOME}/Images/samurai-jacket-5120x2160-18587.jpg
draw-user-backgrounds=false
theme-name=Adwaita-dark
icon-theme-name=Papirus-Dark
font-name=JetBrainsMono Nerd Font 12
cursor-theme-name=Bibata-Modern-Ice
cursor-theme-size=24
show-hostname=true
logo=
EOF

cat <<'EOF' | sudo tee /etc/lightdm/lightdm.conf > /dev/null
[Seat:*]
greeter-session=slick-greeter
user-session=i3
EOF
ok "slick-greeter configuré"

# ── 17. Starship ──────────────────────────────────────────────────────────────
step "17. Starship"
if ! command -v starship &>/dev/null; then
    info "Installation Starship..."
    curl -sS https://starship.rs/install.sh | sh -s -- --yes \
        && ok "Starship installé" \
        || warn "Starship install échoué — relance manuellement"
else
    ok "Starship déjà installé"
fi

cat <<'EOF' > "$HOME/.config/starship.toml"
"$schema" = 'https://starship.rs/config-schema.json'
add_newline  = true
command_timeout = 1000

format = """
[╭─](bold #7aa2f7)\
$os$username$directory$git_branch$git_status\
$python$nodejs$rust$golang$cmd_duration\
$line_break\
[╰─](bold #7aa2f7)$character"""

[os]
disabled = false
style    = "bold #bb9af3"

[os.symbols]
Ubuntu = ""
Linux  = ""

[directory]
style             = "bold #7aa2f7"
format            = "[ $path]($style)[$read_only]($read_only_style) "
truncation_length = 3
truncation_symbol = "…/"
read_only         = " 󰌾"

[git_branch]
style  = "bold #9ece6a"
format = "[$symbol$branch]($style) "
symbol = " "

[git_status]
style  = "bold #f7768e"
format = '([$all_status$ahead_behind]($style) )'

[cmd_duration]
min_time = 2000
style    = "bold #e0af68"
format   = "[⏱ $duration]($style) "

[character]
success_symbol = "[❯](bold #9ece6a)"
error_symbol   = "[❯](bold #f7768e)"

[python]
symbol = " "
style  = "bold #e0af68"

[nodejs]
symbol = " "
style  = "bold #9ece6a"
EOF
ok "starship.toml écrit"

# ── 18. Zsh + Oh My Zsh ───────────────────────────────────────────────────────
step "18. Zsh + Oh My Zsh"
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    info "Installation Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" \
        "" --unattended && ok "Oh My Zsh installé" || warn "Oh My Zsh install échoué"
else
    ok "Oh My Zsh déjà présent"
fi

ZSH_CUSTOM="${HOME}/.oh-my-zsh/custom"
[ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ] && \
    git clone --depth 1 https://github.com/zsh-users/zsh-autosuggestions \
        "$ZSH_CUSTOM/plugins/zsh-autosuggestions" 2>/dev/null || true
[ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ] && \
    git clone --depth 1 https://github.com/zsh-users/zsh-syntax-highlighting \
        "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" 2>/dev/null || true

cat <<'EOF' > "$HOME/.zshrc"
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
ENABLE_CORRECTION="true"
HIST_STAMPS="yyyy-mm-dd"
plugins=(git zsh-autosuggestions zsh-syntax-highlighting fzf z)
source $ZSH/oh-my-zsh.sh

export PATH="$HOME/.local/bin:$PATH"
export QT_QPA_PLATFORMTHEME=qt5ct
export BAT_THEME="Dracula"
export FZF_DEFAULT_OPTS='
  --color=bg+:#24283b,bg:#1a1b26,spinner:#7aa2f7,hl:#f7768e
  --color=fg:#a9b1d6,header:#f7768e,info:#9ece6a,pointer:#7aa2f7
  --color=marker:#7aa2f7,fg+:#c0caf5,prompt:#bb9af3,hl+:#f7768e'

# Aliases
alias ls='eza --icons --group-directories-first 2>/dev/null || ls --color=auto'
alias ll='eza -la --icons --group-directories-first 2>/dev/null || ls -la --color=auto'
alias lt='eza --tree --icons --level=2 2>/dev/null || true'
alias cat='bat --style=plain 2>/dev/null || cat'
alias grep='grep --color=auto'
alias ..='cd ..'
alias ...='cd ../..'
alias cp='cp -iv'
alias mv='mv -iv'
alias mkdir='mkdir -pv'

# zoxide
eval "$(zoxide init zsh 2>/dev/null)" || true

# Starship
eval "$(starship init zsh 2>/dev/null)" || true

# fastfetch au démarrage (terminal interactif hors tmux)
[[ $- == *i* && -z "$TMUX" ]] && command -v fastfetch &>/dev/null && fastfetch
EOF

if [ "$SHELL" != "$(which zsh 2>/dev/null)" ]; then
    chsh -s "$(which zsh)" 2>/dev/null \
        && ok "Shell → zsh" \
        || warn "chsh échoué — lance 'chsh -s $(which zsh)' manuellement"
fi
ok "Zsh + Oh My Zsh configurés"

# ── 19. Tmux ─────────────────────────────────────────────────────────────────
step "19. Tmux"
cat <<'EOF' > "$HOME/.tmux.conf"
set -g default-terminal "xterm-256color"
set -ga terminal-overrides ",xterm-256color:Tc"

set -g prefix C-a
unbind C-b
bind C-a send-prefix

set -g history-limit 50000
set -g mouse on
set -g base-index 1
setw -g pane-base-index 1
set -g renumber-windows on
setw -g automatic-rename on

bind h select-pane -L
bind j select-pane -D
bind k select-pane -U
bind l select-pane -R
bind | split-window -h -c "#{pane_current_path}"
bind - split-window -v -c "#{pane_current_path}"

# Tokyo Night
set -g status-style          "bg=#1a1b26,fg=#a9b1d6"
set -g status-left           "#[bg=#7aa2f7,fg=#1a1b26,bold] #{session_name} #[bg=#1a1b26,fg=#7aa2f7] "
set -g status-right          "#[fg=#bb9af3] %H:%M  #[fg=#7aa2f7,bold]%d %b "
set -g status-left-length    30
set -g status-right-length   40
setw -g window-status-format          "#[fg=#565f89] #I:#W "
setw -g window-status-current-format  "#[bg=#24283b,fg=#7aa2f7,bold] #I:#W "
set -g pane-border-style         "fg=#414868"
set -g pane-active-border-style  "fg=#7aa2f7"
set -g message-style             "bg=#7aa2f7,fg=#1a1b26"
EOF
ok "~/.tmux.conf écrit"

# ── 20. Fastfetch ─────────────────────────────────────────────────────────────
step "20. Fastfetch"
if ! command -v fastfetch &>/dev/null; then
    sudo apt install -y fastfetch 2>/dev/null || {
        FF_VER="2.21.3"
        info "Installation fastfetch depuis GitHub..."
        curl -fsSL -o /tmp/fastfetch.deb \
            "https://github.com/fastfetch-cli/fastfetch/releases/download/${FF_VER}/fastfetch-linux-amd64.deb" \
            && sudo dpkg -i /tmp/fastfetch.deb && rm /tmp/fastfetch.deb \
            || warn "fastfetch install échoué"
    }
fi

mkdir -p "$HOME/.config/fastfetch"
cat <<'EOF' > "$HOME/.config/fastfetch/config.jsonc"
{
  "$schema": "https://github.com/fastfetch-cli/fastfetch/raw/dev/doc/json_schema.json",
  "logo": { "source": "ubuntu", "color": { "1": "blue", "2": "cyan" } },
  "display": { "separator": "  ", "color": "blue" },
  "modules": [
    { "type": "title",  "color": { "user": "blue", "at": "cyan", "host": "blue" } },
    "separator",
    { "type": "os",     "key": "  OS",     "keyColor": "blue" },
    { "type": "kernel", "key": "  Kernel", "keyColor": "blue" },
    { "type": "wm",     "key": "  WM",     "keyColor": "cyan" },
    { "type": "shell",  "key": "  Shell",  "keyColor": "cyan" },
    { "type": "term",   "key": "  Term",   "keyColor": "cyan" },
    { "type": "cpu",    "key": "  CPU",    "keyColor": "magenta" },
    { "type": "memory", "key": "  RAM",    "keyColor": "magenta" },
    { "type": "disk",   "key": "  Disk",   "keyColor": "magenta" },
    { "type": "uptime", "key": "  Up",     "keyColor": "yellow" },
    "separator",
    { "type": "colors", "symbol": "circle" }
  ]
}
EOF
ok "fastfetch configuré"

# ── 22. Script volume (dunst notification) ───────────────────────────────────
step "22. Script volume"
mkdir -p "$HOME/.local/bin"
cat <<'EOF' > "$HOME/.local/bin/volume"
#!/usr/bin/env bash
case "${1:-}" in
    up)    pactl set-sink-volume @DEFAULT_SINK@ +5% ;;
    down)  pactl set-sink-volume @DEFAULT_SINK@ -5% ;;
    mute)  pactl set-sink-mute   @DEFAULT_SINK@ toggle ;;
esac

MUTED=$(pactl get-sink-mute   @DEFAULT_SINK@ | awk '{print $2}')
VOL=$(pactl   get-sink-volume @DEFAULT_SINK@ | grep -Po '\d+(?=%)' | head -1)

if [ "$MUTED" = "yes" ]; then
    ICON="󰖁"; MSG="Muet"; VOL=0
elif [ "$VOL" -ge 66 ]; then ICON="󰕾"; MSG="${VOL}%"
elif [ "$VOL" -ge 33 ]; then ICON="󰖀"; MSG="${VOL}%"
else                          ICON="󰕿"; MSG="${VOL}%"
fi

notify-send \
    -h string:x-canonical-private-synchronous:volume \
    -h int:value:"$VOL" \
    -t 1200 \
    "$ICON Volume" "$MSG"
EOF
chmod +x "$HOME/.local/bin/volume"
ok "~/.local/bin/volume écrit"

# ── 23. Tokyo Night GTK theme ─────────────────────────────────────────────────
step "23. Tokyo Night GTK theme"
THEMES_DIR="$HOME/.themes"
TN_THEME="Tokyonight-Dark"
mkdir -p "$THEMES_DIR"
if [ ! -d "$THEMES_DIR/$TN_THEME" ]; then
    info "Clonage + compilation Tokyo Night GTK (sassc)..."
    if git clone --depth 1 \
        https://github.com/Fausto-Korpsvart/Tokyo-Night-GTK-Theme.git \
        /tmp/tokyonight-gtk 2>/dev/null; then
        # Compilation depuis les sources Sass
        ( cd /tmp/tokyonight-gtk/themes && bash install.sh -c dark -t default 2>&1 ) \
            && ok "$TN_THEME compilé et installé dans ~/.themes" \
            || warn "Compilation échouée — vérifie que sassc est installé"
        # Icônes Tokyo Night (précompilées dans le repo)
        if [ -d /tmp/tokyonight-gtk/icons/Tokyonight-Dark ]; then
            mkdir -p "$HOME/.local/share/icons"
            cp -r /tmp/tokyonight-gtk/icons/Tokyonight-Dark "$HOME/.local/share/icons/"
            ok "Icônes Tokyonight-Dark installées"
        fi
        rm -rf /tmp/tokyonight-gtk
    else
        warn "Clonage échoué — Adwaita-dark utilisé à la place"
    fi
else
    ok "$TN_THEME déjà présent"
fi

# Patcher les configs GTK si le thème a bien été installé
if [ -d "$THEMES_DIR/$TN_THEME" ]; then
    sed -i "s/Adwaita-dark/$TN_THEME/g" \
        "$HOME/.gtkrc-2.0" \
        "$HOME/.config/gtk-3.0/settings.ini" \
        "$HOME/.config/gtk-4.0/settings.ini" 2>/dev/null || true
    ok "GTK patché → $TN_THEME"
fi

# ── 24. Kvantum (Qt full theming) ─────────────────────────────────────────────
step "24. Kvantum"
# Chercher le thème Kvantum Tokyo Night disponible
KV_THEME=""
for name in TokyonightDark Tokyonight-Dark TokyoNightDark; do
    if [ -f "$HOME/.config/Kvantum/${name}/${name}.kvconfig" ]; then
        KV_THEME="$name"; break
    fi
done

if [ -n "$KV_THEME" ]; then
    mkdir -p "$HOME/.config/Kvantum"
    cat <<EOF > "$HOME/.config/Kvantum/kvantum.kvconfig"
[General]
theme=$KV_THEME
EOF
    ok "Kvantum → thème $KV_THEME"
else
    # Fallback : KvGnomeDark inclus dans qt5-style-kvantum-themes
    mkdir -p "$HOME/.config/Kvantum"
    cat <<'EOF' > "$HOME/.config/Kvantum/kvantum.kvconfig"
[General]
theme=KvGnomeDark
EOF
    warn "Tokyo Night Kvantum non trouvé — KvGnomeDark utilisé (relance après section 23)"
fi

# Passer qt5ct de Adwaita-Dark à kvantum
sed -i 's/^style=.*/style=kvantum/' "$HOME/.config/qt5ct/qt5ct.conf" 2>/dev/null || true
ok "qt5ct → style=kvantum"

# ── 25. Redshift config ───────────────────────────────────────────────────────
step "25. Redshift"
cat <<'EOF' > "$HOME/.config/redshift.conf"
[redshift]
temp-day=6500
temp-night=3200
brightness-day=1.0
brightness-night=0.85
fade=1
location-provider=manual

; ── Mets tes coordonnées GPS ici ──────────────────
; Paris : lat=48.9  lon=2.3
; Montréal : lat=45.5  lon=-73.6
; Recherche : https://www.latlong.net
[manual]
lat=48.9
lon=2.3
EOF
ok "~/.config/redshift.conf écrit (édite lat/lon si besoin)"

# ── 26. Neovim config ─────────────────────────────────────────────────────────
step "26. Neovim"
mkdir -p "$HOME/.config/nvim"
cat <<'EOF' > "$HOME/.config/nvim/init.lua"
-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({ "git", "clone", "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git", "--branch=stable", lazypath })
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup({
    -- Colorscheme Tokyo Night
    { "folke/tokyonight.nvim", priority = 1000, opts = { style = "night" },
        config = function() vim.cmd.colorscheme("tokyonight-night") end },
    -- Statusline
    { "nvim-lualine/lualine.nvim",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        opts = { options = { theme = "tokyonight", globalstatus = true } } },
    -- Syntax highlighting
    { "nvim-treesitter/nvim-treesitter", build = ":TSUpdate",
        config = function()
            require("nvim-treesitter.configs").setup({
                ensure_installed = { "lua", "python", "bash", "javascript",
                                     "typescript", "json", "yaml", "markdown" },
                auto_install = true,
                highlight = { enable = true },
            })
        end },
    -- Fuzzy finder
    { "nvim-telescope/telescope.nvim",
        dependencies = { "nvim-lua/plenary.nvim" },
        keys = {
            { "<leader>ff", "<cmd>Telescope find_files<cr>",  desc = "Find files" },
            { "<leader>fg", "<cmd>Telescope live_grep<cr>",   desc = "Live grep" },
            { "<leader>fb", "<cmd>Telescope buffers<cr>",     desc = "Buffers" },
        } },
    -- File tree
    { "nvim-tree/nvim-tree.lua",
        dependencies = { "nvim-tree/nvim-web-devicons" },
        keys = { { "<leader>e", "<cmd>NvimTreeToggle<cr>" } },
        opts = {} },
    -- Git
    { "lewis6991/gitsigns.nvim", opts = {} },
    -- Auto-pairs & comments
    { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
    { "numToStr/Comment.nvim", opts = {} },
    -- Indent guides
    { "lukas-reineke/indent-blankline.nvim", main = "ibl",
        opts = { indent = { char = "│" } } },
    -- Which-key
    { "folke/which-key.nvim", event = "VeryLazy", opts = {} },
}, { ui = { border = "rounded" } })

-- Options
local o = vim.opt
o.number = true;         o.relativenumber = true
o.tabstop = 4;           o.shiftwidth = 4;       o.expandtab = true
o.termguicolors = true;  o.signcolumn = "yes";   o.cursorline = true
o.wrap = false;          o.scrolloff = 8;        o.splitright = true
o.ignorecase = true;     o.smartcase = true;     o.undofile = true
o.clipboard = "unnamedplus"

vim.g.mapleader = " "
vim.g.loaded_netrw = 1;  vim.g.loaded_netrwPlugin = 1

-- Keymaps
local map = vim.keymap.set
map("n", "<Esc>",      "<cmd>nohlsearch<cr>")
map("n", "<leader>w",  "<cmd>w<cr>")
map("n", "<leader>q",  "<cmd>q<cr>")
map("n", "<C-h>",      "<C-w>h")
map("n", "<C-j>",      "<C-w>j")
map("n", "<C-k>",      "<C-w>k")
map("n", "<C-l>",      "<C-w>l")
map("n", "<leader>bn", "<cmd>bnext<cr>")
map("n", "<leader>bp", "<cmd>bprev<cr>")
map("n", "<leader>bd", "<cmd>bdelete<cr>")
EOF
ok "~/.config/nvim/init.lua écrit (lazy.nvim + Tokyo Night)"

# ── 27. Kitty — liquid glass ──────────────────────────────────────────────────
step "27. Kitty (glass + Tokyo Night)"
mkdir -p "$HOME/.config/kitty"
cat <<'EOF' > "$HOME/.config/kitty/kitty.conf"
# Font
font_family      JetBrainsMono Nerd Font
bold_font        JetBrainsMono Nerd Font Bold
italic_font      JetBrainsMono Nerd Font Italic
font_size        11.0

# Liquid glass — picom gère le blur, kitty expose la transparence
background_opacity        0.78
dynamic_background_opacity yes

# Tokyo Night palette
foreground           #c0caf5
background           #1a1b26
selection_foreground #1a1b26
selection_background #7aa2f7

# Normal
color0  #15161e
color1  #f7768e
color2  #9ece6a
color3  #e0af68
color4  #7aa2f7
color5  #bb9af7
color6  #7dcfff
color7  #a9b1d6

# Bright
color8  #414868
color9  #f7768e
color10 #9ece6a
color11 #e0af68
color12 #7aa2f7
color13 #bb9af7
color14 #7dcfff
color15 #c0caf5

# Cursor
cursor            #00d4ff
cursor_shape      beam
cursor_beam_thickness 2
cursor_blink_interval 0.6

# Window
window_padding_width    10
confirm_os_window_close 0
draw_minimal_borders    yes

# Tabs
tab_bar_style           powerline
tab_powerline_style     slanted
active_tab_foreground   #1a1b26
active_tab_background   #00d4ff
inactive_tab_foreground #565f89
inactive_tab_background #1a1b26

# Misc
enable_audio_bell no
EOF
ok "~/.config/kitty/kitty.conf écrit (glass 78%, Tokyo Night)"

# ── 28. Conky — cheatsheet liquid glass ───────────────────────────────────────
step "28. Conky cheatsheet"
sudo apt install -y conky-all 2>/dev/null || sudo apt install -y conky 2>/dev/null \
    || warn "conky non trouvé — installe manuellement: apt install conky-all"

mkdir -p "$HOME/.config/conky"
cat <<'EOF' > "$HOME/.config/conky/cheatsheet.conf"
conky.config = {
    -- Position : coin supérieur droit, sous les îlots polybar
    alignment        = 'top_right',
    gap_x            = 20,
    gap_y            = 55,
    minimum_width    = 295,
    maximum_width    = 295,

    -- Fenêtre desktop (sous toutes les fenêtres, sticky)
    own_window           = true,
    own_window_type      = 'desktop',
    own_window_argb_visual = true,
    own_window_argb_value  = 195,
    own_window_colour      = '1a1b26',
    own_window_hints       = 'undecorated,below,sticky,skip_taskbar,skip_pager',

    double_buffer  = true,
    draw_shades    = false,
    draw_outline   = false,
    draw_borders   = false,
    border_width   = 0,

    use_xft        = true,
    font           = 'JetBrainsMono Nerd Font:size=9',
    xftalpha       = 1.0,

    -- Palette Tokyo Night cyberpunk
    default_color  = 'a9b1d6',
    color1         = '00d4ff',   -- cyan  (titres / touches)
    color2         = 'bb9af7',   -- violet (Super key)
    color3         = '9ece6a',   -- vert
    color4         = '414868',   -- gris séparateurs
    color5         = 'f7768e',   -- rouge urgent

    update_interval = 3600,
    background      = false,
    out_to_console  = false,
    out_to_stderr   = false,
}

conky.text = [[
${color1}󰌌  RACCOURCIS i3${color4}                   cyberpunk
${color4}────────────────────────────────────────────${color}
${color4}  LANCEMENT${color}
  ${color2}Super${color}+${color1}Return${color}       Terminal kitty
  ${color2}Super${color}+${color1}D${color}            Rofi launcher
  ${color2}Super${color}+${color1}C${color}            Presse-papiers
  ${color2}Super${color}+${color1}Shift+E${color}      Power menu

${color4}  FENÊTRES${color}
  ${color2}Super${color}+${color1}J/K/L/M${color}      Focus ← ↓ ↑ →
  ${color2}Super${color}+${color1}Shift${color}+dir     Déplacer fenêtre
  ${color2}Super${color}+${color1}F${color}             Plein écran toggle
  ${color2}Super${color}+${color1}Shift+Espace${color}  Flottant toggle
  ${color2}Super${color}+${color1}Shift+A${color}       Fermer fenêtre
  ${color2}Super${color}+${color1}R${color}             Mode resize

${color4}  LAYOUT${color}
  ${color2}Super${color}+${color1}H${color}             Split horizontal
  ${color2}Super${color}+${color1}V${color}             Split vertical
  ${color2}Super${color}+${color1}E${color}             Toggle split
  ${color2}Super${color}+${color1}S${color}             Stacking
  ${color2}Super${color}+${color1}Z${color}             Tabbed

${color4}  WORKSPACES${color}
  ${color2}Super${color}+${color1}1 … 9${color}         Changer de workspace
  ${color2}Super${color}+${color1}Shift+1…9${color}     Envoyer fenêtre

${color4}  CAPTURES${color}
  ${color1}Print${color}                Flameshot (annoter)
  ${color2}Super${color}+${color1}Print${color}         Screenshot complet

${color4}  SCRATCHPAD & MEDIA${color}
  ${color2}Super${color}+${color1}F12${color}           Kitty scratchpad
  ${color2}Super${color}+${color1}F11${color}           Cava visualiseur
  ${color1}XF86Audio${color}            Play / Prev / Next

${color4}  I3${color}
  ${color2}Super${color}+${color1}Shift+C${color}       Recharger config
  ${color2}Super${color}+${color1}Shift+R${color}       Redémarrer i3
]]
EOF
ok "~/.config/conky/cheatsheet.conf écrit"

# ── 21. Wallpaper ─────────────────────────────────────────────────────────────
step "21. Wallpaper"
WP_DIR="$HOME/Images"
WP_FILE="$WP_DIR/samurai-jacket-5120x2160-18587.jpg"
WP_URL="https://4kwallpapers.com/images/wallpapers/samurai-jacket-5120x2160-18587.jpg"

mkdir -p "$WP_DIR"
if [ ! -f "$WP_FILE" ]; then
    info "Téléchargement du wallpaper..."
    curl -fsSL --user-agent "Mozilla/5.0" -o "$WP_FILE" "$WP_URL" \
        && ok "Wallpaper téléchargé → $WP_FILE" \
        || warn "Téléchargement échoué — récupère l'image manuellement : $WP_URL"
else
    ok "Wallpaper déjà présent"
fi

# ── Résumé ────────────────────────────────────────────────────────────────────
echo ""
echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}  Setup cyberpunk v2 terminé.${NC}"
echo -e "${GREEN}══════════════════════════════════════════════════════${NC}"
echo ""
echo -e "  Interface réseau détectée pour Polybar : ${CYAN}${NET_IF}${NC}"
echo ""
warn "Étapes manuelles :"
echo "  1.  Édite ~/.config/redshift.conf  →  mets tes coordonnées GPS (lat/lon)"
echo "  2.  sudo reboot"
echo "  3.  LightDM → session 'i3'"
echo ""
echo "  Raccourcis :"
echo "    Mod+d          → rofi launcher"
echo "    Mod+c          → presse-papiers greenclip"
echo "    Mod+Shift+e    → power menu (lock/suspend/reboot/off)"
echo "    Mod+F12        → scratchpad kitty toggle"
echo "    Mod+F11        → cava visualiseur audio toggle"
echo "    Print          → flameshot (annotations/copie)"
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
