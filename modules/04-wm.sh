#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

# ── i3 config ─────────────────────────────────────────────────────────────────
step "4. i3 config"
mkdir -p "$HOME/.config/i3" "$HOME/Images/Screenshots"

backup_file "$HOME/.config/i3/config"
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
exec --no-startup-id volumeicon
exec --no-startup-id sh -c 'conky -c ~/.config/conky/cheatsheet.conf & xdotool search --sync --class Conky >/dev/null 2>&1 && sleep 0.4 && i3-msg "[class=Conky] move scratchpad"'
exec --no-startup-id xss-lock --transfer-sleep-lock -- ~/.local/bin/blurlock
exec --no-startup-id xautolock -time 10 -locker ~/.local/bin/blurlock
exec --no-startup-id redshift-gtk
exec --no-startup-id xdg-user-dirs-update
exec --no-startup-id feh --bg-fill ~/Images/samurai-jacket-5120x2160-18587.jpg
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

# Conky cheatsheet — toggle Super+?
for_window [class="[Cc]onky"] floating enable, border none, sticky enable
bindsym $mod+question [class="[Cc]onky"] scratchpad show

# RiceMenu — radial launcher (² sur AZERTY / grave sur QWERTY)
# X11BypassWindowManagerHint dans le script → pas besoin de for_window
bindsym $mod+twosuperior exec --no-startup-id ~/.local/bin/ricemenu

# Volume (avec notification dunst)
bindsym XF86AudioRaiseVolume exec --no-startup-id ~/.local/bin/volume up
bindsym XF86AudioLowerVolume exec --no-startup-id ~/.local/bin/volume down
bindsym XF86AudioMute        exec --no-startup-id ~/.local/bin/volume mute
bindsym XF86AudioMicMute     exec --no-startup-id pamixer --default-source --toggle-mute
# Fallback VMware (XF86 non transmis)
bindsym $mod+F2 exec --no-startup-id ~/.local/bin/volume down
bindsym $mod+F3 exec --no-startup-id ~/.local/bin/volume up
bindsym $mod+F4 exec --no-startup-id ~/.local/bin/volume mute

# Media keys
bindsym XF86AudioPlay exec --no-startup-id playerctl play-pause
bindsym XF86AudioNext exec --no-startup-id playerctl next
bindsym XF86AudioPrev exec --no-startup-id playerctl previous

floating_modifier $mod
tiling_drag modifier titlebar

# Lanceurs
bindsym $mod+Return exec kitty
bindsym $mod+Shift+a kill
bindsym $mod+Shift+q kill
bindsym $mod+d exec rofi -show drun -show-icons
bindsym $mod+c exec rofi -modi "clipboard:greenclip print" -show clipboard -run-command '{cmd}'
bindsym $mod+Shift+e exec ~/.config/rofi/powermenu.sh
bindsym $mod+Shift+f exec thunar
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
gaps top 26
gaps inner 4
gaps outer 0
default_border pixel 2
default_floating_border normal 2
hide_edge_borders smart

# Couleurs cyberpunk — palette identique au login SDDM
# class                 border   background text     indicator child_border
client.focused          #FCEE0A  #080808    #FCEE0A  #FF003C   #FCEE0A
client.focused_inactive #3C3C3C  #080808    #808080  #3C3C3C   #3C3C3C
client.unfocused        #1A1A1A  #080808    #404040  #1A1A1A   #1A1A1A
client.urgent           #FF003C  #1A0008    #FF003C  #FF003C   #FF003C
client.background       #080808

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

# ── Picom (blur + coins arrondis) ─────────────────────────────────────────────
step "4. Picom"
mkdir -p "$HOME/.config/picom"
backup_file "$HOME/.config/picom/picom.conf"
cat <<'EOF' > "$HOME/.config/picom/picom.conf"
backend = "glx";
vsync   = true;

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
inactive-opacity          = 0.78;
active-opacity            = 0.90;
frame-opacity             = 0.78;
inactive-dim              = 0.08;
inactive-opacity-override = false;
opacity-rule = [
    "92:class_g = 'kitty' && focused",
    "72:class_g = 'kitty' && !focused",
    "85:class_g = 'Rofi'",
    "88:class_g = 'dunst'",
    "90:class_g = 'Zathura'"
];

# Blur dual_kawase — effet liquid glass (strength réduit pour VM)
blur-method           = "dual_kawase";
blur-strength         = 8;
blur-background       = true;
blur-background-frame = true;
blur-background-fixed = true;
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
    "window_type = 'desktop'",
    "class_g = 'Polybar'"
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

# ── Conky — cheatsheet liquid glass ───────────────────────────────────────────
step "4. Conky cheatsheet"
sudo apt install -y conky-all 2>/dev/null || sudo apt install -y conky 2>/dev/null \
    || warn "conky non trouvé — installe manuellement: apt install conky-all"

mkdir -p "$HOME/.config/conky"
backup_file "$HOME/.config/conky/cheatsheet.conf"
cat <<'EOF' > "$HOME/.config/conky/cheatsheet.conf"
conky.config = {
    -- Position : coin supérieur droit, sous les îlots polybar
    alignment        = 'top_right',
    gap_x            = 20,
    gap_y            = 55,
    minimum_width    = 300,
    maximum_width    = 300,

    -- Fenêtre desktop (sous toutes les fenêtres, sticky)
    own_window           = true,
    own_window_type      = 'normal',
    own_window_class     = 'Conky',
    own_window_argb_visual = true,
    own_window_argb_value  = 195,
    own_window_colour      = '1a1b26',
    own_window_hints       = 'undecorated,skip_taskbar,skip_pager',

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
  ${color2}Super${color}+${color1}²${color}             Radial menu (RiceMenu)
  ${color2}Super${color}+${color1}Return${color}       Terminal kitty
  ${color2}Super${color}+${color1}D${color}            Rofi launcher
  ${color2}Super${color}+${color1}C${color}            Presse-papiers
  ${color2}Super${color}+${color1}Shift+E${color}      Power menu
  ${color2}Super${color}+${color1}Shift+F${color}      Fichiers (Thunar)

${color4}  FENÊTRES${color}
  ${color2}Super${color}+${color1}J/K/L/M${color}      Focus ← ↓ ↑ →
  ${color2}Super${color}+${color1}Shift${color}+dir     Déplacer fenêtre
  ${color2}Super${color}+${color1}F${color}             Plein écran toggle
  ${color2}Super${color}+${color1}Shift+Espace${color}  Flottant toggle
  ${color2}Super${color}+${color1}Shift+Q/A${color}     Fermer fenêtre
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
  ${color2}Super${color}+${color1}?${color}             Panneau raccourcis
  ${color1}XF86Audio${color}            Play / Prev / Next

${color4}  I3${color}
  ${color2}Super${color}+${color1}Shift+C${color}       Recharger config
  ${color2}Super${color}+${color1}Shift+R${color}       Redémarrer i3
]]
EOF
ok "~/.config/conky/cheatsheet.conf écrit"
