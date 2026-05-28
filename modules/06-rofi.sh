#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

step "6. Rofi + power menu"
mkdir -p "$HOME/.config/rofi"

backup_file "$HOME/.config/rofi/config.rasi"
cat <<'EOF' > "$HOME/.config/rofi/config.rasi"
configuration {
    font:                "JetBrainsMono Nerd Font 12";
    show-icons:          true;
    icon-theme:          "Papirus-Dark";
    display-drun:        "  Apps";
    display-run:         "  Run";
    display-window:      "  Windows";
    drun-display-format: "{name}";
}

* {
    background-color:          #080808;
    border-color:              #FF003C;
    text-color:                #FCEE0A;
    selected-background-color: #1A1A1A;
    selected-text-color:       #FCEE0A;
    normal-background:         #080808;
    normal-foreground:         #FCEE0A;
    active-background:         #1A1A1A;
    active-foreground:         #FCEE0A;
    urgent-background:         #080808;
    urgent-foreground:         #FF003C;
}

window {
    background-color: #080808;
    border:           2px;
    border-color:     #FF003C;
    border-radius:    0;
    padding:          0;
    width:            520px;
}

mainbox {
    background-color: #080808;
    children:         [inputbar, listview];
}

inputbar {
    background-color: #080808;
    border:           0px 0px 2px 0px;
    border-color:     #FF003C;
    padding:          10px 14px;
}

prompt {
    background-color: #080808;
    text-color:       #FF003C;
    padding:          0 8px 0 0;
}

entry {
    background-color: #080808;
    text-color:       #FCEE0A;
}

listview {
    background-color: #080808;
    padding:          4px 0;
    scrollbar:        false;
}

element {
    background-color: #080808;
    padding:          8px 14px;
    border-radius:    0;
}

element selected {
    background-color: #1A1A1A;
    text-color:       #FCEE0A;
    border:           0px 0px 0px 2px;
    border-color:     #FF003C;
}

element-text { background-color: transparent; text-color: inherit; }
element-icon { background-color: transparent; size: 24px; }
EOF

backup_file "$HOME/.config/rofi/powermenu.sh"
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
