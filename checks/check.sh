#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

run_checks() {
    echo -e "${CYAN}╔══════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║   Vérification du rice i3 cyberpunk                 ║${NC}"
    echo -e "${CYAN}╚══════════════════════════════════════════════════════╝${NC}"

    # ── Paquets apt ───────────────────────────────────────────────────────────
    step "Paquets apt"
    local pkgs=(i3-wm polybar picom kitty rofi sddm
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
    { pkg_ok eza || pkg_ok exa; }; chk "eza ou exa" $?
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
    { bin_ok neovim || bin_ok nvim; };  chk  "neovim" $?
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
        "$HOME/.config/kitty/kitty.conf"
        "$HOME/.config/conky/cheatsheet.conf"
    )
    for f in "${configs[@]}"; do
        file_ok "$f"; chk "${f/#$HOME/~}" $?
    done

    # ── Syntaxe i3 ────────────────────────────────────────────────────────────
    step "Syntaxe i3 config"
    if bin_ok i3 && file_ok "$HOME/.config/i3/config"; then
        local i3out rc
        i3out=$(i3 -C -c "$HOME/.config/i3/config" 2>&1) && rc=0 || rc=$?
        if [[ $rc -eq 0 ]]; then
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
    fc-list 2>/dev/null | grep -qi "JetBrainsMono\|JetBrains Mono"; chk  "JetBrains Mono Nerd Font" $? "télécharge via: module fonts"
    fc-list 2>/dev/null | grep -qi "FontAwesome\|Font Awesome";      chk  "FontAwesome" $?
    fc-list 2>/dev/null | grep -qi "Noto Sans";                       chk  "Noto Sans" $?
    fc-list 2>/dev/null | grep -qi "Liberation";                      chkw "fonts-liberation" $?

    # ── Tokyo Night GTK ───────────────────────────────────────────────────────
    step "Tokyo Night GTK / Kvantum"
    dir_ok "$HOME/.themes/Tokyonight-Dark"; chk  "Tokyo Night GTK theme" $? "relance: ./setup.sh --only theming"
    grep -q "Tokyonight" "$HOME/.config/gtk-3.0/settings.ini" 2>/dev/null
    chk "gtk-3.0 → Tokyonight-Dark" $?
    file_ok "$HOME/.config/Kvantum/kvantum.kvconfig"; chkw "Kvantum config" $?
    grep -q 'style=kvantum' "$HOME/.config/qt5ct/qt5ct.conf" 2>/dev/null
    chkw "qt5ct → kvantum" $?

    # ── Curseur ───────────────────────────────────────────────────────────────
    step "Curseur"
    dir_ok "$HOME/.local/share/icons/Bibata-Modern-Ice";   chk "Bibata-Modern-Ice installé" $?
    grep -q "Bibata" "$HOME/.icons/default/index.theme" 2>/dev/null; chk "default cursor → Bibata" $?
    grep -q "Bibata" "$HOME/.Xresources" 2>/dev/null;      chk ".Xresources → Bibata" $?

    # ── Wallpaper & dossiers ──────────────────────────────────────────────────
    step "Wallpaper & dossiers"
    file_ok "$HOME/Images/samurai-jacket-5120x2160-18587.jpg"; chk "wallpaper présent" $? "relance: ./setup.sh --only wallpaper"
    dir_ok "$HOME/Images/Screenshots";                         chk "dossier Screenshots" $?

    # ── Display manager ───────────────────────────────────────────────────────
    step "Display manager"
    [[ "$(cat /etc/X11/default-display-manager 2>/dev/null)" == "/usr/bin/sddm" ]]
    chk "sddm = display manager par défaut" $?
    file_ok "/etc/sddm.conf.d/cyberpunk.conf"; chk "/etc/sddm.conf.d/cyberpunk.conf" $?
    dir_ok  "/usr/share/sddm/themes/cyberpunk"; chk "thème SDDM cyberpunk déployé" $? "relance: ./setup.sh --only display"
    file_ok "/usr/share/sddm/themes/cyberpunk/Main.qml"; chk "Main.qml présent" $?
    file_ok "/etc/X11/xorg.conf.d/10-vmware.conf"; chk "xorg.conf VMware" $?
    systemctl is-active sddm &>/dev/null;   chkw "service sddm actif" $? "normal si en TTY avant reboot"

    # ── Shell ─────────────────────────────────────────────────────────────────
    step "Shell"
    getent passwd "$(whoami)" | cut -d: -f7 | grep -q "zsh"
    chk "shell par défaut = zsh" $? "lance: chsh -s \$(which zsh)"
    dir_ok "$HOME/.oh-my-zsh"; chk "Oh My Zsh installé" $?
    dir_ok "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions";     chk "plugin zsh-autosuggestions" $?
    dir_ok "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"; chk "plugin zsh-syntax-highlighting" $?
    { grep -q "QT_QPA_PLATFORMTHEME" "$HOME/.profile" 2>/dev/null || \
      grep -q "QT_QPA_PLATFORMTHEME" "$HOME/.zshrc" 2>/dev/null; }
    chk "QT_QPA_PLATFORMTHEME exporté" $?

    # ── Réseau Polybar ────────────────────────────────────────────────────────
    step "Réseau (Polybar)"
    local poly_if
    poly_if=$(grep -A2 '\[module/network\]' "$HOME/.config/polybar/config.ini" 2>/dev/null \
              | awk '/^interface/{print $3}')
    if [[ -n "$poly_if" ]]; then
        ip link show "$poly_if" &>/dev/null
        chk "interface Polybar '$poly_if' existe" $? \
            "interfaces dispo: $(ip -o link show | awk -F': ' '{print $2}' | grep -v lo | tr '\n' ' ')"
    else
        warn "interface réseau non trouvée dans polybar/config.ini"
        (( _CHK_WARNS += 1 )) || true
    fi
    if [[ -n "$poly_if" && -n "$NET_IF" && "$poly_if" != "$NET_IF" ]]; then
        warn "Polybar utilise '$poly_if' mais la route par défaut utilise '$NET_IF'"
        (( _CHK_WARNS += 1 )) || true
    fi

    # ── Résumé ────────────────────────────────────────────────────────────────
    echo ""
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    if [[ "$_CHK_ERRORS" -eq 0 && "$_CHK_WARNS" -eq 0 ]]; then
        echo -e "${GREEN}  Tout est OK — aucune erreur, aucun avertissement.${NC}"
    elif [[ "$_CHK_ERRORS" -eq 0 ]]; then
        echo -e "${YELLOW}  $_CHK_WARNS avertissement(s) — aucune erreur bloquante.${NC}"
    else
        echo -e "${RED}  $_CHK_ERRORS erreur(s)${NC}, ${YELLOW}$_CHK_WARNS avertissement(s)${NC}"
        echo -e "  Relance ${CYAN}./setup.sh${NC} pour corriger les manquants."
    fi
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo ""
    return "$_CHK_ERRORS"
}
