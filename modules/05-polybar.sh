#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

step "5. Polybar (barre cyberpunk)"
mkdir -p "$HOME/.config/polybar"

backup_file "$HOME/.config/polybar/config.ini"
cat > "$HOME/.config/polybar/config.ini" <<EOF
; ── Palette identique au thème SDDM ──────────────────────────────────────────
[colors]
bg    = #E6080808
fg    = #FCEE0A
red   = #FF003C
cyan  = #00F5FF
dim   = #80FCEE0A
off   = #3C3C3C

; ── Barre unique — fine, collée en haut, bords droits ────────────────────────
[bar/top]
width        = 100%
height       = 22
offset-x     = 0
offset-y     = 0
fixed-center = true
bottom       = false
radius       = 0

background = \${colors.bg}
foreground = \${colors.fg}

padding-left  = 2
padding-right = 2
module-margin-left  = 0
module-margin-right = 0

; Bord bas rouge — écho de la bordure gauche rouge du panneau login
border-bottom-size  = 2
border-bottom-color = \${colors.red}

font-0 = "JetBrainsMono Nerd Font:size=9;2"

modules-left   = workspaces
modules-center = date
modules-right  = cpu sep memory sep network sep pulseaudio sep bluetooth

tray-position = right
tray-padding  = 6
tray-maxsize  = 14

cursor-click = pointer
enable-ipc   = true

; ── Modules ───────────────────────────────────────────────────────────────────

; Séparateur / rouge — style CYBER/PUNK du login
[module/sep]
type            = custom/text
content         = /
content-foreground = \${colors.red}
content-padding = 1

; Module workspaces natif i3 — event-driven, zéro polling
[module/workspaces]
type            = internal/i3
index-sort      = true
enable-click    = true
enable-scroll   = false
strip-wsnums    = false

label-focused            = %index%
label-focused-foreground = \${colors.fg}
label-focused-underline  = \${colors.fg}
label-focused-padding    = 2

label-unfocused          = %index%
label-unfocused-foreground = \${colors.off}
label-unfocused-padding  = 2

label-visible            = %index%
label-visible-foreground = \${colors.dim}
label-visible-padding    = 2

label-urgent             = %index%
label-urgent-foreground  = \${colors.red}
label-urgent-padding     = 2

[module/date]
type             = internal/date
interval         = 2
date             = %H:%M:%S
date-alt         = %a %d %b  %H:%M:%S
label            = %date%
label-foreground = \${colors.fg}

[module/cpu]
type                  = internal/cpu
interval              = 5
format-prefix         = "󰻠 "
format-prefix-foreground = \${colors.cyan}
label                 = %percentage%%
label-warn            = %percentage%%
label-warn-foreground = \${colors.red}
warn-percentage       = 80

[module/memory]
type                  = internal/memory
interval              = 5
format-prefix         = "󰍛 "
format-prefix-foreground = \${colors.cyan}
label                 = %percentage_used%%
label-warn            = %percentage_used%%
label-warn-foreground = \${colors.red}
warn-percentage       = 85

[module/network]
type      = internal/network
interface = ${NET_IF}
interval  = 5
format-connected            = <label-connected>
format-connected-prefix     = "󰤨 "
format-connected-prefix-foreground = \${colors.cyan}
label-connected             = ↓%downspeed%  ↑%upspeed%
label-connected-foreground  = \${colors.fg}
format-disconnected         = <label-disconnected>
format-disconnected-prefix  = "󰤭 "
format-disconnected-prefix-foreground = \${colors.red}
label-disconnected          = OFFLINE
label-disconnected-foreground = \${colors.red}

[module/pulseaudio]
type                        = internal/pulseaudio
use-ui-max                  = false
format-volume-prefix        = "󰕾 "
format-volume-prefix-foreground = \${colors.cyan}
format-volume               = <label-volume> <bar-volume>
label-volume                = %percentage%%
label-muted                 = "󰖁 MUTE"
label-muted-foreground      = \${colors.off}

bar-volume-width            = 8
bar-volume-gradient         = false
bar-volume-indicator        = |
bar-volume-indicator-foreground = \${colors.fg}
bar-volume-fill             = -
bar-volume-fill-foreground  = \${colors.cyan}
bar-volume-empty            = -
bar-volume-empty-foreground = \${colors.off}

click-left                  = pavucontrol
click-middle                = ~/.local/bin/volume mute
click-right                 = pavucontrol
scroll-up                   = ~/.local/bin/volume up
scroll-down                 = ~/.local/bin/volume down

[module/bluetooth]
type      = custom/script
exec      = bluetoothctl show 2>/dev/null | grep -q "Powered: yes" && echo "󰂯 ON" || echo "󰂲 OFF"
interval  = 30
format-foreground = \${colors.dim}
click-left        = blueman-manager

[settings]
screenchange-reload = true
pseudo-transparency = true
EOF

# ── Script de lancement ───────────────────────────────────────────────────────
backup_file "$HOME/.config/polybar/launch.sh"
cat <<'EOF' > "$HOME/.config/polybar/launch.sh"
#!/usr/bin/env bash
killall -q polybar || true
count=0
while pgrep -u $UID -x polybar >/dev/null; do
    sleep 0.1
    (( ++count > 50 )) && break
done
polybar top 2>&1 | tee -a /tmp/polybar.log & disown
EOF
chmod +x "$HOME/.config/polybar/launch.sh"
ok "Polybar cyberpunk écrit (interface: ${NET_IF})"
