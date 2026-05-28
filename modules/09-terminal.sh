#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

# ── Tmux ──────────────────────────────────────────────────────────────────────
step "9. Tmux"
backup_file "$HOME/.tmux.conf"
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

# ── Kitty — liquid glass ──────────────────────────────────────────────────────
step "9. Kitty (glass + Tokyo Night)"
mkdir -p "$HOME/.config/kitty"
backup_file "$HOME/.config/kitty/kitty.conf"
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
cursor_blink_interval 0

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
