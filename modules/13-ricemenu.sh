#!/usr/bin/env bash
RICE_DIR="${RICE_DIR:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
source "$RICE_DIR/lib/common.sh"

step "13. RiceMenu — radial launcher cyberpunk"

# ── Dépendance Python ─────────────────────────────────────────────────────────
if ! python3 -c "import PyQt6" 2>/dev/null; then
    info "Installation PyQt6..."
    sudo apt install -y python3-pyqt6 2>/dev/null \
        || pip3 install --user PyQt6 \
        || { warn "PyQt6 introuvable — ricemenu ne fonctionnera pas"; }
fi

mkdir -p "$HOME/.local/bin"

# ── Script principal ──────────────────────────────────────────────────────────
backup_file "$HOME/.local/bin/ricemenu"
cat <<'PYEOF' > "$HOME/.local/bin/ricemenu"
#!/usr/bin/env python3
"""
ricemenu — Radial launcher cyberpunk pour i3wm
Apparaît à la position du curseur · Échap / clic externe → ferme
Config : ~/.config/ricemenu/apps.json
"""

import sys, json, subprocess, math
from pathlib import Path

try:
    from PyQt6.QtWidgets import QApplication, QWidget
    from PyQt6.QtCore    import Qt, QPointF, QRectF, QTimer
    from PyQt6.QtGui     import (QPainter, QColor, QFont, QPen, QBrush,
                                  QCursor, QRadialGradient, QFontMetrics)
except ImportError:
    print("PyQt6 requis : sudo apt install python3-pyqt6", file=sys.stderr)
    sys.exit(1)

# ── Config ────────────────────────────────────────────────────────────────────

CONFIG = Path("~/.config/ricemenu/apps.json").expanduser()

DEFAULTS = [
    {"label": "Terminal",   "icon": "",   "command": "kitty",                "color": "#00F5FF"},
    {"label": "Fichiers",   "icon": "󰉋",   "command": "thunar",               "color": "#FCEE0A"},
    {"label": "Navigateur", "icon": "󰈹",   "command": "firefox",              "color": "#FF6B35"},
    {"label": "Éditeur",    "icon": "",   "command": "kitty -e nvim",         "color": "#BB9AF7"},
    {"label": "Réseau",     "icon": "󰤨",   "command": "nm-connection-editor", "color": "#00F5FF"},
    {"label": "Moniteur",   "icon": "󰓅",   "command": "kitty -e btop",        "color": "#FF003C"},
    {"label": "Volume",     "icon": "󰕾",   "command": "pavucontrol",          "color": "#FCEE0A"},
    {"label": "Bluetooth",  "icon": "󰂯",   "command": "blueman-manager",      "color": "#9ECEFF"},
]

def load_apps() -> list:
    if CONFIG.exists():
        try:
            data = json.loads(CONFIG.read_text(encoding="utf-8"))
            if isinstance(data, list) and data:
                return data
        except (json.JSONDecodeError, OSError):
            pass
    CONFIG.parent.mkdir(parents=True, exist_ok=True)
    CONFIG.write_text(json.dumps(DEFAULTS, indent=2, ensure_ascii=False), encoding="utf-8")
    return DEFAULTS

# ── Palette ───────────────────────────────────────────────────────────────────

C_ITEM   = QColor( 13,  13,  13, 215)
C_HOVER  = QColor( 22,  22,  22, 240)
C_BORDER = QColor(255,   0,  60, 180)
C_ICON   = QColor(252, 238,  10, 210)
C_CENTER = QColor(  0,   0,   0, 235)
C_CYAN   = QColor(  0, 245, 255, 235)

# ── Widget ────────────────────────────────────────────────────────────────────

class RadialMenu(QWidget):

    OUTER_R     = 118    # distance centre → milieu item
    ITEM_R      = 32     # rayon item normal
    CENTER_R    = 36     # rayon cercle central
    HOVER_SCALE = 1.30   # facteur d'agrandissement au survol

    def __init__(self, apps: list):
        super().__init__()
        self.apps    = apps
        self.hovered = -1

        self.setWindowFlags(
            Qt.WindowType.FramelessWindowHint |
            Qt.WindowType.WindowStaysOnTopHint |
            Qt.WindowType.X11BypassWindowManagerHint
        )
        self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground)
        self.setAttribute(Qt.WidgetAttribute.WA_DeleteOnClose)
        self.setWindowTitle("__ricemenu__")
        self.setMouseTracking(True)

        margin = int(self.ITEM_R * self.HOVER_SCALE) + 32
        size   = (self.OUTER_R + margin) * 2
        self.resize(size, size)
        self._place_at_cursor()

    # ── Placement ─────────────────────────────────────────────────────────────

    def _place_at_cursor(self):
        scr = QApplication.primaryScreen().geometry()
        cur = QCursor.pos()
        x = max(0, min(cur.x() - self.width()  // 2, scr.width()  - self.width()))
        y = max(0, min(cur.y() - self.height() // 2, scr.height() - self.height()))
        self.move(x, y)

    # ── Géométrie ─────────────────────────────────────────────────────────────

    def _C(self) -> QPointF:
        return QPointF(self.width() / 2.0, self.height() / 2.0)

    def _item_pos(self, i: int) -> QPointF:
        n = len(self.apps)
        a = 2 * math.pi * i / n - math.pi / 2
        c = self._C()
        return QPointF(c.x() + self.OUTER_R * math.cos(a),
                       c.y() + self.OUTER_R * math.sin(a))

    def _hit(self, pos) -> int:
        fp  = QPointF(pos)
        thr = self.ITEM_R * self.HOVER_SCALE * 1.05
        for i in range(len(self.apps)):
            p = self._item_pos(i)
            if math.hypot(fp.x() - p.x(), fp.y() - p.y()) <= thr:
                return i
        return -1

    # ── Rendu ─────────────────────────────────────────────────────────────────

    def paintEvent(self, _):
        p = QPainter(self)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)
        p.setRenderHint(QPainter.RenderHint.TextAntialiasing)

        c  = self._C()
        cx, cy = c.x(), c.y()
        OR = self.OUTER_R

        # Fond radial sombre
        grad = QRadialGradient(cx, cy, OR + self.ITEM_R + 20)
        grad.setColorAt(0.00, QColor(8, 8, 8, 185))
        grad.setColorAt(0.78, QColor(4, 4, 4, 100))
        grad.setColorAt(1.00, QColor(0, 0, 0,   0))
        p.setBrush(QBrush(grad))
        p.setPen(Qt.PenStyle.NoPen)
        p.drawEllipse(c, OR + self.ITEM_R + 18, OR + self.ITEM_R + 18)

        # Anneau orbital pointillé rouge
        p.setBrush(Qt.BrushStyle.NoBrush)
        p.setPen(QPen(QColor(255, 0, 60, 55), 1.0, Qt.PenStyle.DashLine))
        p.drawEllipse(c, OR, OR)

        # Raies centre → items
        p.setPen(QPen(QColor(255, 0, 60, 35), 1.0))
        for i in range(len(self.apps)):
            p.drawLine(c, self._item_pos(i))

        for i, app in enumerate(self.apps):
            self._draw_item(p, i, app)

        self._draw_center(p, cx, cy)
        p.end()

    def _draw_item(self, p: QPainter, idx: int, app: dict):
        ip     = self._item_pos(idx)
        is_hov = (idx == self.hovered)
        r      = self.ITEM_R * (self.HOVER_SCALE if is_hov else 1.0)
        col    = QColor(app.get("color", "#FCEE0A"))

        # Halo lumineux au survol
        if is_hov:
            glow = QRadialGradient(ip, r * 2.5)
            gc   = QColor(col); gc.setAlpha(55)
            glow.setColorAt(0.0, gc)
            glow.setColorAt(1.0, QColor(0, 0, 0, 0))
            p.setBrush(QBrush(glow))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(ip, r * 2.5, r * 2.5)

        # Cercle de l'item
        p.setBrush(QBrush(C_HOVER if is_hov else C_ITEM))
        p.setPen(QPen(col if is_hov else C_BORDER, 1.5 if is_hov else 1.0))
        p.drawEllipse(ip, r, r)

        # Icône Nerd Font
        f = QFont("JetBrainsMono Nerd Font", max(8, int(r * 0.72)))
        p.setFont(f)
        p.setPen(QPen(col if is_hov else C_ICON))
        p.drawText(QRectF(ip.x()-r, ip.y()-r*1.05, r*2, r*2),
                   Qt.AlignmentFlag.AlignCenter, app.get("icon", "?"))

        # Label (côté éloigné du centre, visible seulement au survol)
        if is_hov:
            lf = QFont("JetBrainsMono Nerd Font", 9); lf.setBold(True)
            p.setFont(lf)
            label = app.get("label", "")
            fm = QFontMetrics(lf)
            lw = fm.horizontalAdvance(label) + 16
            lh = fm.height() + 8

            c0 = self._C()
            dx, dy = ip.x() - c0.x(), ip.y() - c0.y()
            d = math.hypot(dx, dy)
            nx, ny = (dx/d, dy/d) if d > 0 else (0.0, 1.0)
            lr = QRectF(ip.x() + nx*(r+10) - lw/2,
                        ip.y() + ny*(r+10) - lh/2,
                        lw, lh)

            p.setBrush(QBrush(QColor(8, 8, 8, 225)))
            p.setPen(QPen(col, 1.0))
            p.drawRect(lr)
            p.drawText(lr, Qt.AlignmentFlag.AlignCenter, label)

    def _draw_center(self, p: QPainter, cx: float, cy: float):
        c = QPointF(cx, cy)
        r = self.CENTER_R

        p.setBrush(QBrush(C_CENTER))
        p.setPen(QPen(C_CYAN, 2.0))
        p.drawEllipse(c, r, r)

        # Anneau décoratif intérieur
        p.setBrush(Qt.BrushStyle.NoBrush)
        p.setPen(QPen(QColor(0, 245, 255, 65), 1.0))
        p.drawEllipse(c, r - 7, r - 7)

        # Réticule cyberpunk
        p.setPen(QPen(C_CYAN, 1.5))
        g, arm = 5, r - 12
        p.drawLine(QPointF(cx, cy-arm), QPointF(cx, cy-g))
        p.drawLine(QPointF(cx, cy+g),   QPointF(cx, cy+arm))
        p.drawLine(QPointF(cx-arm, cy), QPointF(cx-g, cy))
        p.drawLine(QPointF(cx+g, cy),   QPointF(cx+arm, cy))

        p.setBrush(QBrush(C_CYAN))
        p.setPen(Qt.PenStyle.NoPen)
        p.drawEllipse(c, 4, 4)

    # ── Événements ────────────────────────────────────────────────────────────

    def showEvent(self, e):
        super().showEvent(e)
        # Attendre que la fenêtre soit visible avant de capturer les inputs
        QTimer.singleShot(80, self._grab_inputs)

    def _grab_inputs(self):
        self.activateWindow()
        self.raise_()
        self.grabMouse()
        self.grabKeyboard()

    def mouseMoveEvent(self, e):
        prev = self.hovered
        self.hovered = self._hit(e.pos())
        if self.hovered != prev:
            self.setCursor(Qt.CursorShape.PointingHandCursor
                           if self.hovered >= 0 else Qt.CursorShape.ArrowCursor)
            self.update()

    def mousePressEvent(self, e):
        if e.button() == Qt.MouseButton.LeftButton:
            idx = self._hit(e.pos())
            if idx >= 0:
                cmd = self.apps[idx].get("command", "")
                if cmd:
                    subprocess.Popen(cmd, shell=True,
                                     stdout=subprocess.DEVNULL,
                                     stderr=subprocess.DEVNULL,
                                     start_new_session=True)
        self.close()

    def keyPressEvent(self, e):
        if e.key() in (Qt.Key.Key_Escape, Qt.Key.Key_Q):
            self.close()

    def closeEvent(self, e):
        self.releaseMouse()
        self.releaseKeyboard()
        super().closeEvent(e)


# ── Main ──────────────────────────────────────────────────────────────────────

if __name__ == "__main__":
    app = QApplication(sys.argv)
    app.setQuitOnLastWindowClosed(True)
    win = RadialMenu(load_apps())
    win.show()
    sys.exit(app.exec())
PYEOF
chmod +x "$HOME/.local/bin/ricemenu"
ok "~/.local/bin/ricemenu écrit"

# ── Config JSON par défaut (créée au 1er lancement si absente) ────────────────
# Le script la génère lui-même, mais on l'écrit ici aussi pour que l'utilisateur
# la trouve directement après installation, sans avoir à lancer ricemenu d'abord.
mkdir -p "$HOME/.config/ricemenu"
if [[ ! -f "$HOME/.config/ricemenu/apps.json" ]]; then
    backup_file "$HOME/.config/ricemenu/apps.json"
    cat <<'EOF' > "$HOME/.config/ricemenu/apps.json"
[
  {"label": "Terminal",   "icon": "",   "command": "kitty",                "color": "#00F5FF"},
  {"label": "Fichiers",   "icon": "󰉋",   "command": "thunar",               "color": "#FCEE0A"},
  {"label": "Navigateur", "icon": "󰈹",   "command": "firefox",              "color": "#FF6B35"},
  {"label": "Éditeur",    "icon": "",   "command": "kitty -e nvim",         "color": "#BB9AF7"},
  {"label": "Réseau",     "icon": "󰤨",   "command": "nm-connection-editor", "color": "#00F5FF"},
  {"label": "Moniteur",   "icon": "󰓅",   "command": "kitty -e btop",        "color": "#FF003C"},
  {"label": "Volume",     "icon": "󰕾",   "command": "pavucontrol",          "color": "#FCEE0A"},
  {"label": "Bluetooth",  "icon": "󰂯",   "command": "blueman-manager",      "color": "#9ECEFF"}
]
EOF
    ok "~/.config/ricemenu/apps.json créé"
else
    ok "~/.config/ricemenu/apps.json déjà présent (non écrasé)"
fi
ok "RiceMenu installé — édite ~/.config/ricemenu/apps.json pour personnaliser"
