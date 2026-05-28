#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

# ── GTK 2 / 3 / 4 + Qt5ct ────────────────────────────────────────────────────
step "7. GTK + Qt"

backup_file "$HOME/.gtkrc-2.0"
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
backup_file "$HOME/.config/gtk-3.0/settings.ini"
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
backup_file "$HOME/.config/gtk-4.0/settings.ini"
cat <<'EOF' > "$HOME/.config/gtk-4.0/settings.ini"
[Settings]
gtk-application-prefer-dark-theme=1
gtk-icon-theme-name=Papirus-Dark
gtk-cursor-theme-name=Bibata-Modern-Ice
gtk-font-name=JetBrainsMono Nerd Font 10
EOF

mkdir -p "$HOME/.config/qt5ct"
backup_file "$HOME/.config/qt5ct/qt5ct.conf"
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

# ── CSS cyberpunk — overrides GTK3 ────────────────────────────────────────────
step "7. GTK3 CSS cyberpunk"
backup_file "$HOME/.config/gtk-3.0/gtk.css"
cat <<'EOF' > "$HOME/.config/gtk-3.0/gtk.css"
/* ── Fenêtres ── */
window.background, .background {
  background-color: #0D0D0D;
  color: #FCEE0A;
}

/* ── Header bar CSD (Thunar, apps modernes) ── */
headerbar, .titlebar {
  background: #080808;
  border-bottom: 2px solid #FF003C;
  color: #FCEE0A;
  box-shadow: none;
  padding: 2px 6px;
}
headerbar .title { color: #FCEE0A; font-weight: bold; }
headerbar .subtitle { color: rgba(252,238,10,0.55); font-size: smaller; }

/* ── Boutons titre — X rouge cyberpunk ── */
button.titlebutton.close {
  background: transparent;
  border: 1px solid #FF003C;
  color: #FF003C;
  border-radius: 2px;
  min-width: 16px;
  min-height: 16px;
  padding: 1px 4px;
}
button.titlebutton.close:hover {
  background: #FF003C;
  color: #080808;
}
button.titlebutton {
  background: transparent;
  border: 1px solid #3C3C3C;
  color: rgba(252,238,10,0.6);
  border-radius: 2px;
}
button.titlebutton:hover { border-color: #FCEE0A; color: #FCEE0A; }

/* ── Boutons génériques ── */
button {
  background: #1A1A1A;
  border: 1px solid #3C3C3C;
  color: #FCEE0A;
  border-radius: 0;
}
button:hover { background: #2A2A2A; border-color: #FCEE0A; }
button:active, button.suggested-action {
  background: #FCEE0A;
  color: #080808;
  border-color: #FCEE0A;
}
button.destructive-action { background: #1A0008; border-color: #FF003C; color: #FF003C; }
button.destructive-action:hover { background: #FF003C; color: #080808; }

/* ── Champs de saisie ── */
entry {
  background: #111111;
  border: 1px solid #3C3C3C;
  color: #FCEE0A;
  border-radius: 0;
  caret-color: #FCEE0A;
}
entry:focus { border-color: #FCEE0A; }

/* ── Sélection ── */
*:selected, selection { background-color: #FCEE0A; color: #080808; }

/* ── Menus ── */
menu, .menu, .context-menu {
  background: #0D0D0D;
  border: 1px solid #FF003C;
  padding: 2px 0;
}
menuitem { color: #FCEE0A; padding: 3px 12px; }
menuitem:hover { background: #FCEE0A; color: #080808; }
menuitem label { color: inherit; }
separator { background: #FF003C; min-height: 1px; margin: 3px 0; }

/* ── Sidebar fichiers ── */
placessidebar .sidebar-row { color: rgba(252,238,10,0.8); }
placessidebar .sidebar-row:selected { background: #FCEE0A; color: #080808; }
placessidebar .sidebar-row:hover { background: rgba(252,238,10,0.12); }

/* ── Onglets ── */
notebook > header { background: #080808; border-bottom: 1px solid #FF003C; }
notebook > header tab { color: #808080; padding: 4px 10px; }
notebook > header tab:checked { color: #FCEE0A; border-bottom: 2px solid #FCEE0A; }

/* ── Scrollbars ── */
scrollbar { background: #080808; border: none; }
scrollbar slider { background: #3C3C3C; border-radius: 0; min-width: 6px; min-height: 6px; }
scrollbar slider:hover { background: #FF003C; }

/* ── Toolbar ── */
toolbar, .toolbar { background: #080808; border-bottom: 1px solid #1A1A1A; }

/* ── Listes / treeview ── */
treeview { background: #0D0D0D; color: #FCEE0A; }
treeview:selected { background: #FCEE0A; color: #080808; }

/* ── Popover ── */
popover { background: #0D0D0D; border: 1px solid #FF003C; }
EOF
ok "~/.config/gtk-3.0/gtk.css écrit (cyberpunk)"

# ── CSS cyberpunk — overrides GTK4 ────────────────────────────────────────────
step "7. GTK4 CSS cyberpunk"
backup_file "$HOME/.config/gtk-4.0/gtk.css"
cat <<'EOF' > "$HOME/.config/gtk-4.0/gtk.css"
/* ── Variables palette ── */
@define-color accent_color #FCEE0A;
@define-color accent_bg_color #FCEE0A;
@define-color accent_fg_color #080808;
@define-color window_bg_color #0D0D0D;
@define-color window_fg_color #FCEE0A;
@define-color view_bg_color #111111;
@define-color view_fg_color #FCEE0A;
@define-color headerbar_bg_color #080808;
@define-color headerbar_fg_color #FCEE0A;
@define-color card_bg_color #111111;
@define-color card_fg_color #FCEE0A;
@define-color popover_bg_color #0D0D0D;
@define-color popover_fg_color #FCEE0A;
@define-color sidebar_bg_color #080808;
@define-color sidebar_fg_color #FCEE0A;

/* Bouton fermer rouge */
button.titlebutton.close {
  background: transparent;
  border: 1px solid #FF003C;
  color: #FF003C;
  border-radius: 2px;
}
button.titlebutton.close:hover {
  background: #FF003C;
  color: #080808;
}

/* Séparateur header rouge */
headerbar { border-bottom: 2px solid #FF003C; }

/* Sélection */
*:selected { background-color: #FCEE0A; color: #080808; }
EOF
ok "~/.config/gtk-4.0/gtk.css écrit (cyberpunk)"

# ── Tokyo Night GTK theme ─────────────────────────────────────────────────────
step "7. Tokyo Night GTK theme"
THEMES_DIR="$HOME/.themes"
TN_THEME="Tokyonight-Dark"
mkdir -p "$THEMES_DIR"
if [[ ! -d "$THEMES_DIR/$TN_THEME" ]]; then
    info "Clonage + compilation Tokyo Night GTK (sassc)..."
    if git clone --depth 1 \
        https://github.com/Fausto-Korpsvart/Tokyo-Night-GTK-Theme.git \
        /tmp/tokyonight-gtk 2>/dev/null; then
        ( cd /tmp/tokyonight-gtk/themes && bash install.sh -c dark -t default 2>&1 ) \
            && ok "$TN_THEME compilé et installé dans ~/.themes" \
            || warn "Compilation échouée — vérifie que sassc est installé"
        if [[ -d /tmp/tokyonight-gtk/icons/Tokyonight-Dark ]]; then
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

# Patcher les configs GTK si le thème a été installé
if [[ -d "$THEMES_DIR/$TN_THEME" ]]; then
    sed -i "s/Adwaita-dark/$TN_THEME/g" \
        "$HOME/.gtkrc-2.0" \
        "$HOME/.config/gtk-3.0/settings.ini" \
        "$HOME/.config/gtk-4.0/settings.ini" 2>/dev/null || true
    ok "GTK patché → $TN_THEME"
fi

# ── Kvantum (Qt theming complet) ──────────────────────────────────────────────
step "7. Kvantum"
KV_THEME=""
for name in TokyonightDark Tokyonight-Dark TokyoNightDark; do
    if [[ -f "$HOME/.config/Kvantum/${name}/${name}.kvconfig" ]]; then
        KV_THEME="$name"; break
    fi
done

mkdir -p "$HOME/.config/Kvantum"
backup_file "$HOME/.config/Kvantum/kvantum.kvconfig"
if [[ -n "$KV_THEME" ]]; then
    cat <<EOF > "$HOME/.config/Kvantum/kvantum.kvconfig"
[General]
theme=$KV_THEME
EOF
    ok "Kvantum → thème $KV_THEME"
else
    cat <<'EOF' > "$HOME/.config/Kvantum/kvantum.kvconfig"
[General]
theme=KvGnomeDark
EOF
    warn "Tokyo Night Kvantum non trouvé — KvGnomeDark utilisé (relance après clonage Tokyo Night)"
fi

sed -i 's/^style=.*/style=kvantum/' "$HOME/.config/qt5ct/qt5ct.conf" 2>/dev/null || true
ok "qt5ct → style=kvantum"
