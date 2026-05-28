import QtQuick

Rectangle {
    id: root
    width:  Screen.width
    height: Screen.height
    color:  "#080808"

    // ── Palette (identique au HTML) ──────────────────────────────────────────
    readonly property string cBlack:  "#080808"
    readonly property string cYellow: "#FCEE0A"
    readonly property string cRed:    "#FF003C"
    readonly property string cCyan:   "#00F5FF"

    // ── SDDM context properties (injectées par le greeter, pas d'import nécessaire)
    property int    sessionIdx:   sessionModel.lastIndex || 0
    property var    sessionNames: []
    property string currentUser: {
        if (userModel.lastUser && userModel.lastUser !== "") return userModel.lastUser
        if (userModel.count > 0) {
            var n = userModel.data(userModel.index(0, 0), Qt.UserRole + 1)
            if (n && n !== "") return n
        }
        return ""
    }

    // Instantiator : seule façon fiable d'accéder aux rôles nommés d'un
    // QAbstractListModel C++ depuis QML sans passer par data() direct
    Instantiator {
        model: sessionModel
        delegate: QtObject {
            property int    sIdx:  index
            property string sName: model.name || model.display || ""
            Component.onCompleted: {
                var arr = root.sessionNames.slice()
                while (arr.length <= sIdx) arr.push("—")
                arr[sIdx] = sName !== "" ? sName : ("Session " + (sIdx + 1))
                root.sessionNames = arr
                if (sName.toLowerCase().indexOf("i3") !== -1)
                    root.sessionIdx = sIdx
            }
        }
    }

    Component.onCompleted: {
        pwdField.forceActiveFocus()
        Qt.callLater(function() { Qt.inputMethod.hide() })
    }

    // ════════════════════════════════════════════════════════════════════════
    //  LEFT PANEL  60%
    // ════════════════════════════════════════════════════════════════════════
    Item {
        id: leftPanel
        width:  parent.width * 0.60
        height: parent.height

        Rectangle { anchors.fill: parent; color: root.cBlack }

        // ── Katakana rain — jaune ─────────────────────────────────────────
        Canvas {
            id: rainCanvas
            anchors.fill: parent
            opacity: 0.55
            property var state: []
            readonly property string chars: "アイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホ0123456789"
            readonly property int fs: 22

            function initCols() {
                state = []
                var n = Math.floor(width / fs)
                for (var i = 0; i < n; i++) state.push(Math.floor(Math.random() * (height / fs)))
            }
            onWidthChanged:  initCols()
            onHeightChanged: initCols()
            Component.onCompleted: initCols()

            onPaint: {
                var ctx = getContext("2d")
                ctx.fillStyle = "rgba(8,8,8,0.15)"
                ctx.fillRect(0, 0, width, height)
                ctx.fillStyle = "#FCEE0A"
                ctx.font = "bold " + fs + "px monospace"
                for (var i = 0; i < state.length; i++) {
                    var c = chars.charAt(Math.floor(Math.random() * chars.length))
                    ctx.fillText(c, i * fs, state[i] * fs)
                    if (state[i] * fs > height && Math.random() > 0.975) state[i] = 0
                    else state[i]++
                }
            }
            Timer { interval: 60; running: true; repeat: true; onTriggered: rainCanvas.requestPaint() }
        }

        // ── Scanlines ─────────────────────────────────────────────────────
        Canvas {
            anchors.fill: parent
            opacity: 0.18
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                for (var y = 0; y < height; y += 4) {
                    ctx.fillStyle = "rgba(0,0,0,0.18)"
                    ctx.fillRect(0, y + 2, width, 2)
                }
            }
        }

        // ── Corner bracket — top-left ─────────────────────────────────────
        Item {
            anchors.top:  parent.top;  anchors.left: parent.left
            anchors.topMargin: 12;     anchors.leftMargin: 12
            width: 40; height: 40
            Rectangle { width: 40; height: 2; color: root.cYellow }
            Rectangle { width: 2;  height: 40; color: root.cYellow }
        }

        // ── Corner bracket — bottom-right ─────────────────────────────────
        Item {
            anchors.bottom: parent.bottom; anchors.right: parent.right
            anchors.bottomMargin: 12;      anchors.rightMargin: 12
            width: 40; height: 40
            Rectangle { anchors.bottom: parent.bottom; width: 40; height: 2; color: root.cYellow }
            Rectangle { anchors.right: parent.right;   width: 2;  height: 40; color: root.cYellow }
        }

        // ── Logo — top-left ───────────────────────────────────────────────
        Column {
            anchors.top:  parent.top;  anchors.left: parent.left
            anchors.topMargin: 32;     anchors.leftMargin: 40
            spacing: 4

            Row {
                spacing: 0
                Text { text: "CYBER";   font.pixelSize: 34; font.bold: true; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 4; color: root.cYellow }
                Text { text: "/";       font.pixelSize: 34; font.bold: true; font.family: "JetBrains Mono Nerd Font"; color: root.cRed }
                Text { text: "PUNK";    font.pixelSize: 34; font.bold: true; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 4; color: root.cYellow }
            }
            Text {
                text: "NIGHT CITY  //  SECURE TERMINAL"
                font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 4
                color: Qt.rgba(252/255, 238/255, 10/255, 0.55)
            }
        }

        // ── Tech info — bottom-left ───────────────────────────────────────
        Column {
            anchors.bottom: parent.bottom; anchors.left: parent.left
            anchors.bottomMargin: 28;      anchors.leftMargin: 40
            spacing: 5

            Row {
                spacing: 8
                Rectangle {
                    width: 7; height: 7; radius: 4; color: root.cCyan
                    anchors.verticalCenter: parent.verticalCenter
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { to: 1;   duration: 1200 }
                        NumberAnimation { to: 0.3; duration: 1200 }
                    }
                }
                Text { text: "SYSTEM ONLINE"; font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3; color: root.cCyan }
            }
            Text {
                id: sysDate
                font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3
                color: Qt.rgba(252/255, 238/255, 10/255, 0.45)
                Component.onCompleted: text = "SYS DATE: " + Qt.formatDate(new Date(), "ddd dd MMM yyyy").toUpperCase()
            }
            Text {
                text: "KERNEL — // X86_64"
                font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3
                color: Qt.rgba(252/255, 238/255, 10/255, 0.45)
            }
            Text {
                text: "NODE: " + sddm.hostName.toUpperCase()
                font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3
                color: Qt.rgba(252/255, 238/255, 10/255, 0.45)
            }
        }

        // ── Power buttons — bottom-right du panneau gauche ────────────────
        Row {
            anchors.bottom: parent.bottom; anchors.right: parent.right
            anchors.bottomMargin: 28;      anchors.rightMargin: 28
            spacing: 10

            Repeater {
                model: ListModel {
                    ListElement { label: "SUSPEND";  act: 2 }
                    ListElement { label: "RESTART";  act: 1 }
                    ListElement { label: "SHUTDOWN"; act: 0 }
                }
                delegate: Item {
                    property bool en:  [sddm.canPowerOff, sddm.canReboot, sddm.canSuspend][model.act]
                    property bool hov: false
                    visible: en
                    width:  en ? pwrCanvas.width  : 0
                    height: en ? pwrCanvas.height : 0

                    Canvas {
                        id: pwrCanvas
                        width:  pwrLbl.implicitWidth + 24
                        height: 26
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0, 0, width, height)
                            ctx.beginPath()
                            ctx.moveTo(6, 0); ctx.lineTo(width, 0)
                            ctx.lineTo(width - 6, height); ctx.lineTo(0, height)
                            ctx.closePath()
                            ctx.fillStyle   = parent.hov ? "rgba(252,238,10,0.08)" : "rgba(8,8,8,0.75)"
                            ctx.strokeStyle = parent.hov
                                ? (model.act === 0 ? root.cRed : root.cYellow)
                                : "rgba(252,238,10,0.25)"
                            ctx.lineWidth = 1
                            ctx.fill(); ctx.stroke()
                        }
                    }
                    Text {
                        id: pwrLbl
                        anchors.centerIn: parent
                        text: model.label
                        font.pixelSize: 9; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 2
                        color: parent.hov
                            ? (model.act === 0 ? root.cRed : root.cYellow)
                            : Qt.rgba(252/255, 238/255, 10/255, 0.5)
                    }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: { parent.hov = true;  pwrCanvas.requestPaint() }
                        onExited:  { parent.hov = false; pwrCanvas.requestPaint() }
                        onClicked: {
                            if (model.act === 0) sddm.powerOff()
                            else if (model.act === 1) sddm.reboot()
                            else sddm.suspend()
                        }
                    }
                }
            }
        }
    }

    // ════════════════════════════════════════════════════════════════════════
    //  RIGHT PANEL  40% — fond jaune
    // ════════════════════════════════════════════════════════════════════════
    Item {
        id: rightPanel
        x: parent.width * 0.60
        width: parent.width * 0.40
        height: parent.height

        // Glitch sur mauvais mot de passe
        SequentialAnimation {
            id: glitchAnim
            PropertyAnimation { target: rightPanel; property: "x"; to: root.width * 0.60 + 10; duration: 35 }
            PropertyAnimation { target: rightPanel; property: "x"; to: root.width * 0.60 - 7;  duration: 35 }
            PropertyAnimation { target: rightPanel; property: "x"; to: root.width * 0.60 + 4;  duration: 35 }
            PropertyAnimation { target: rightPanel; property: "x"; to: root.width * 0.60;       duration: 35 }
        }

        // Fond jaune
        Rectangle { anchors.fill: parent; color: root.cYellow }

        // Grille subtle
        Canvas {
            anchors.fill: parent; opacity: 0.04
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.strokeStyle = "#000"; ctx.lineWidth = 1
                for (var x = 0; x < width;  x += 4) { ctx.beginPath(); ctx.moveTo(x,0); ctx.lineTo(x,height); ctx.stroke() }
                for (var y = 0; y < height; y += 4) { ctx.beginPath(); ctx.moveTo(0,y); ctx.lineTo(width,y);  ctx.stroke() }
            }
        }

        // Barre rouge gauche
        Rectangle { width: 5; height: parent.height; color: root.cRed }

        // Deco haut (tirets noirs)
        Canvas {
            width: parent.width; height: 4; y: 0
            Component.onCompleted: requestPaint()
            onPaint: {
                var ctx = getContext("2d")
                ctx.fillStyle = "#000"
                for (var x = 0; x < width; x += 12) ctx.fillRect(x, 0, 8, 4)
            }
        }

        // ── Horloge — top-right avec coins scanner ───────────────────────
        Item {
            anchors.top:         parent.top
            anchors.right:       parent.right
            anchors.topMargin:   16
            anchors.rightMargin: 24
            width: 210; height: 80

            Column {
                anchors.right:          parent.right
                anchors.rightMargin:    12
                anchors.verticalCenter: parent.verticalCenter
                spacing: 4

                Text {
                    id: clockTime
                    anchors.right: parent.right
                    font.pixelSize: 30; font.family: "JetBrains Mono Nerd Font"; font.bold: true
                    color: root.cBlack; font.letterSpacing: 1
                    Component.onCompleted: text = Qt.formatTime(new Date(), "HH:mm:ss")
                    Timer {
                        interval: 1000; running: true; repeat: true
                        onTriggered: clockTime.text = Qt.formatTime(new Date(), "HH:mm:ss")
                    }
                }
                Text {
                    id: clockDate
                    anchors.right: parent.right
                    font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3
                    color: Qt.rgba(0, 0, 0, 0.40)
                    Component.onCompleted: text = Qt.formatDate(new Date(), "ddd dd MMM yyyy").toUpperCase()
                }
            }

            // ┐ coin haut-droite
            Rectangle { anchors.top: parent.top;       anchors.right: parent.right; width: 22; height: 2; color: root.cBlack; opacity: 0.5 }
            Rectangle { anchors.top: parent.top;       anchors.right: parent.right; width: 2;  height: 22; color: root.cBlack; opacity: 0.5 }
            // └ coin bas-gauche
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left;   width: 22; height: 2; color: root.cBlack; opacity: 0.5 }
            Rectangle { anchors.bottom: parent.bottom; anchors.left: parent.left;   width: 2;  height: 22; color: root.cBlack; opacity: 0.5 }
        }

        // ── Contenu principal ─────────────────────────────────────────────
        Column {
            anchors.verticalCenter: parent.verticalCenter
            anchors.left:  parent.left;  anchors.right: parent.right
            anchors.leftMargin: 48;      anchors.rightMargin: 48
            spacing: 0

            // System tag
            Row {
                spacing: 10
                Rectangle {
                    width: 8; height: 8; radius: 4; color: root.cRed
                    anchors.verticalCenter: parent.verticalCenter
                    SequentialAnimation on opacity {
                        loops: Animation.Infinite
                        NumberAnimation { to: 1;   duration: 800 }
                        NumberAnimation { to: 0.3; duration: 800 }
                    }
                }
                Text {
                    text: "NCPD // AUTH TERMINAL v3.14"
                    font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3
                    color: Qt.rgba(0,0,0,0.55)
                }
            }
            Item { width: 1; height: 28 }

            // Heading
            Text {
                text: "Welcome Back."
                font.pixelSize: 48; font.bold: true; font.family: "JetBrains Mono Nerd Font"
                color: root.cBlack
            }
            Item { width: 1; height: 28 }

            // User block
            Row {
                spacing: 14
                // Avatar biseauté
                Canvas {
                    id: avatarCanvas
                    width: 52; height: 52
                    onPaint: {
                        var ctx = getContext("2d"), b = 10
                        ctx.clearRect(0,0,width,height)
                        ctx.beginPath()
                        ctx.moveTo(b,0); ctx.lineTo(width,0); ctx.lineTo(width,height-b)
                        ctx.lineTo(width-b,height); ctx.lineTo(0,height); ctx.lineTo(0,b)
                        ctx.closePath()
                        ctx.fillStyle = root.cBlack; ctx.fill()
                        // Person icon (head + body)
                        ctx.fillStyle = root.cYellow
                        ctx.beginPath(); ctx.arc(26, 17, 7, 0, Math.PI*2); ctx.fill()
                        // ellipse via scale trick (ctx.ellipse not in QML Canvas)
                        ctx.save()
                        ctx.scale(1, 8/11)
                        ctx.beginPath(); ctx.arc(26, 38 * 11/8, 11, 0, Math.PI*2); ctx.fill()
                        ctx.restore()
                    }
                }

                Column {
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 3
                    Text {
                        text: root.currentUser !== "" ? root.currentUser.toUpperCase() : "—"
                        font.pixelSize: 22; font.bold: true; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3
                        color: root.cBlack
                    }
                    Text {
                        text: "Operator // Access Level 4"
                        font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 2
                        color: Qt.rgba(0,0,0,0.45)
                    }
                }
            }
            Item { width: 1; height: 28 }

            // ── Password — style soulignement ─────────────────────────────
            Item {
                width: parent.width; height: 52

                Text {
                    text: "AUTHORIZATION CODE"
                    anchors.top: parent.top
                    font.pixelSize: 9; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 4
                    color: Qt.rgba(0,0,0,0.45)
                }

                TextInput {
                    id: pwdField
                    anchors { bottom: parent.bottom; bottomMargin: 6; left: parent.left; right: parent.right; rightMargin: 36 }
                    echoMode: TextInput.Password
                    passwordMaskDelay: 400
                    font.pixelSize: 22; font.bold: true; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 8
                    color: root.cBlack
                    inputMethodHints: Qt.ImhHiddenText | Qt.ImhNoPredictiveText | Qt.ImhNoAutoUppercase
                    cursorDelegate: Rectangle { width: 2; color: root.cRed }
                    Keys.onReturnPressed: doLogin()
                    Keys.onEnterPressed:  doLogin()
                    onActiveFocusChanged: if (activeFocus) Qt.callLater(function() { Qt.inputMethod.hide() })

                    Text {
                        visible: pwdField.text.length === 0
                        text: "••••••••••••"
                        font: pwdField.font
                        color: Qt.rgba(0,0,0,0.25)
                        anchors.verticalCenter: parent.verticalCenter
                    }
                }

                // Underline fixe
                Rectangle {
                    anchors.bottom: parent.bottom; width: parent.width; height: 2
                    color: Qt.rgba(0,0,0,0.30)
                }
                // Underline rouge animé (focus)
                Rectangle {
                    anchors.bottom: parent.bottom; height: 2.5
                    color: root.cRed
                    width: pwdField.activeFocus ? parent.width : 0
                    Behavior on width { NumberAnimation { duration: 350 } }
                }
            }

            // ── Status ────────────────────────────────────────────────────
            Rectangle {
                width: parent.width; height: 22
                color: "transparent"
                Text {
                    id: statusMsg
                    text: ""; visible: text.length > 0
                    font.pixelSize: 10; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3
                    color: root.cRed
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
            Item { width: 1; height: 20 }

            // ── Bouton UNLOCK ─────────────────────────────────────────────
            Row {
                spacing: 20
                Item {
                    id: unlockBtn
                    width: Math.min(240, parent.parent.width * 0.65); height: 52
                    property bool hov: false

                    Canvas {
                        id: unlockCanvas
                        anchors.fill: parent
                        onPaint: {
                            var ctx = getContext("2d"), b = 14
                            ctx.clearRect(0, 0, width, height)
                            ctx.beginPath()
                            ctx.moveTo(b,0); ctx.lineTo(width,0); ctx.lineTo(width,height-b)
                            ctx.lineTo(width-b,height); ctx.lineTo(0,height); ctx.lineTo(0,b)
                            ctx.closePath()
                            ctx.fillStyle = unlockBtn.hov ? root.cRed : root.cBlack
                            ctx.fill()
                        }
                    }
                    Row {
                        anchors.centerIn: parent; spacing: 10
                        Text {
                            text: "UNLOCK"
                            font.pixelSize: 16; font.bold: true; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 5
                            color: unlockBtn.hov ? root.cBlack : root.cYellow
                        }
                        Text {
                            id: arrowText
                            text: "→"
                            font.pixelSize: 16; font.family: "JetBrains Mono Nerd Font"
                            color: unlockBtn.hov ? root.cBlack : root.cYellow
                            NumberAnimation on x { from: 0; to: 4; running: unlockBtn.hov; duration: 200 }
                        }
                    }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: { unlockBtn.hov = true;  unlockCanvas.requestPaint() }
                        onExited:  { unlockBtn.hov = false; unlockCanvas.requestPaint() }
                        onClicked: doLogin()
                    }
                }

                Text {
                    anchors.verticalCenter: parent.verticalCenter
                    text: "S16-AUTH\nENCRYPTED"
                    font.pixelSize: 9; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 2
                    color: Qt.rgba(0,0,0,0.40); lineHeight: 1.6; lineHeightMode: Text.ProportionalHeight
                }
            }

            Item { width: 1; height: 20 }

            // ── Session selector ──────────────────────────────────────────
            Row {
                spacing: 10
                visible: sessionModel.count > 0

                Text {
                    text: "SESSION /"
                    font.pixelSize: 9; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 3
                    color: Qt.rgba(0,0,0,0.40)
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item {
                    id: prevBtn; width: 18; height: 18
                    property bool hov: false
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        anchors.centerIn: parent; text: "◄"
                        font.pixelSize: 9; font.family: "JetBrains Mono Nerd Font"
                        color: prevBtn.hov ? root.cRed : Qt.rgba(0,0,0,0.40)
                    }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: prevBtn.hov = true; onExited: prevBtn.hov = false
                        onClicked: root.sessionIdx = (root.sessionIdx - 1 + sessionModel.count) % sessionModel.count
                    }
                }

                Text {
                    text: root.sessionNames.length > root.sessionIdx
                        ? root.sessionNames[root.sessionIdx].toUpperCase()
                        : "—"
                    font.pixelSize: 10; font.bold: true; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 2
                    color: root.cBlack
                    anchors.verticalCenter: parent.verticalCenter
                }

                Item {
                    id: nextBtn; width: 18; height: 18
                    property bool hov: false
                    anchors.verticalCenter: parent.verticalCenter
                    Text {
                        anchors.centerIn: parent; text: "►"
                        font.pixelSize: 9; font.family: "JetBrains Mono Nerd Font"
                        color: nextBtn.hov ? root.cRed : Qt.rgba(0,0,0,0.40)
                    }
                    MouseArea {
                        anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                        onEntered: nextBtn.hov = true; onExited: nextBtn.hov = false
                        onClicked: root.sessionIdx = (root.sessionIdx + 1) % sessionModel.count
                    }
                }
            }

            Item { width: 1; height: 12 }

            // ── Bottom deco tags ──────────────────────────────────────────
            Row {
                spacing: 8
                Repeater {
                    model: ["S16", "S24", "NET-4", "AES-256"]
                    delegate: Canvas {
                        width: tagLbl.implicitWidth + 18; height: 20
                        Component.onCompleted: requestPaint()
                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.clearRect(0,0,width,height)
                            ctx.beginPath()
                            ctx.moveTo(6,0); ctx.lineTo(width,0); ctx.lineTo(width-6,height); ctx.lineTo(0,height)
                            ctx.closePath()
                            ctx.strokeStyle = "rgba(0,0,0,0.25)"; ctx.lineWidth=1; ctx.stroke()
                        }
                        Text {
                            id: tagLbl
                            anchors.centerIn: parent
                            text: modelData
                            font.pixelSize: 9; font.family: "JetBrains Mono Nerd Font"; font.letterSpacing: 2
                            color: Qt.rgba(0,0,0,0.35)
                        }
                    }
                }
            }
        }
    }

    // ── Signaux SDDM ─────────────────────────────────────────────────────────
    Connections {
        target: sddm
        function onLoginFailed() {
            statusMsg.text = "// ACCESS DENIED — INVALID AUTHORIZATION CODE"
            pwdField.text = ""
            pwdField.forceActiveFocus()
            glitchAnim.start()
        }
        function onLoginSucceeded() { statusMsg.text = "" }
    }

    function doLogin() {
        statusMsg.text = ""
        sddm.login(root.currentUser, pwdField.text, root.sessionIdx)
        pwdField.text = ""
    }
}
