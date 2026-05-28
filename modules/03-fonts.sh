#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

# ── JetBrains Mono Nerd Font ──────────────────────────────────────────────────
step "3. Nerd Font (JetBrains Mono)"
NF_DIR="$HOME/.local/share/fonts/NerdFonts"
mkdir -p "$NF_DIR"
if [[ ! -f "$NF_DIR/JetBrainsMonoNerdFont-Regular.ttf" ]]; then
    info "Téléchargement JetBrains Mono NF..."
    if curl -fsSL -o /tmp/JetBrainsMono.zip \
        "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.zip"; then
        unzip -q -o /tmp/JetBrainsMono.zip -d "$NF_DIR" '*.ttf'
        rm /tmp/JetBrainsMono.zip
        fc-cache -fv > /dev/null 2>&1
        ok "JetBrains Mono NF installée"
    else
        warn "Échec téléchargement — installe manuellement depuis nerdfonts.com"
    fi
else
    ok "JetBrains Mono NF déjà présente"
fi

# ── Curseur Bibata-Modern-Ice ─────────────────────────────────────────────────
step "3. Curseur Bibata"
CURSOR_DIR="$HOME/.local/share/icons"
mkdir -p "$CURSOR_DIR"
if [[ ! -d "$CURSOR_DIR/Bibata-Modern-Ice" ]]; then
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

# ── Thème de curseur par défaut ───────────────────────────────────────────────
mkdir -p "$HOME/.icons/default"

backup_file "$HOME/.icons/default/index.theme"
cat <<'EOF' > "$HOME/.icons/default/index.theme"
[Icon Theme]
Name=Default
Comment=Default Cursor Theme
Inherits=Bibata-Modern-Ice
EOF

backup_file "$HOME/.Xresources"
cat <<'EOF' > "$HOME/.Xresources"
Xcursor.theme: Bibata-Modern-Ice
Xcursor.size: 24
EOF

ok "Curseur Bibata configuré"
