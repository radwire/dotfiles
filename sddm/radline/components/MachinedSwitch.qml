import QtQuick

Item {
    id: sw

    property string prefix: ""
    property string label: ""
    property string suffix: ""
    property bool accentCap: false
    property bool destructive: false
    property bool activeState: false
    property string monoFont: "Monospace"

    property color colorAccent: "#D51F1C"
    property color colorAccentHighlight: "#F45B3E"
    property color colorAccentShadow: "#7A0E0C"
    property color colorInkLight: "#FCFBFA"
    property color colorMuted: "#72727D"
    property color colorSecondary: "#B4B4BE"

    signal clicked()

    implicitHeight: 38
    implicitWidth: contentRow.implicitWidth + (accentCap ? 34 : 28)

    readonly property bool isPressed: mouseArea.pressed
    readonly property bool isHovered: mouseArea.containsMouse

    // Solid 3D bottom extrusion base (stays fixed while top cap depresses)
    Canvas {
        id: baseShadow
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            var c = 6
            if (w <= 0 || h <= 0) return

            ctx.beginPath()
            ctx.moveTo(0, 3)
            ctx.lineTo(w, 3)
            ctx.lineTo(w, h - c)
            ctx.lineTo(w - c, h)
            ctx.lineTo(0, h)
            ctx.closePath()
            ctx.fillStyle = "#000000"
            ctx.fill()
        }
    }

    // Moving 3D Beveled Keycap Surface
    Item {
        id: keycap
        anchors.left: parent.left
        anchors.right: parent.right
        height: parent.height - 3
        y: sw.isPressed ? 2 : 0
        Behavior on y { NumberAnimation { duration: 55; easing.type: Easing.OutQuad } }

        Canvas {
            id: capCanvas
            anchors.fill: parent
            property bool hov: sw.isHovered
            property bool act: sw.activeState
            property bool prs: sw.isPressed
            property bool acc: sw.accentCap
            property bool dest: sw.destructive

            onWidthChanged: requestPaint()
            onHeightChanged: requestPaint()
            onHovChanged: requestPaint()
            onActChanged: requestPaint()
            onPrsChanged: requestPaint()
            onAccChanged: requestPaint()
            onDestChanged: requestPaint()

            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                var w = width
                var h = height
                var c = 6
                if (w <= 0 || h <= 0) return

                function traceCap() {
                    ctx.beginPath()
                    ctx.moveTo(0.5, 0.5)
                    ctx.lineTo(w - 0.5, 0.5)
                    ctx.lineTo(w - 0.5, h - c - 0.5)
                    ctx.lineTo(w - c - 0.5, h - 0.5)
                    ctx.lineTo(0.5, h - 0.5)
                    ctx.closePath()
                }

                // Anodized dark gunmetal gradient
                traceCap()
                var g = ctx.createLinearGradient(0, 0, 0, h)
                if (prs) {
                    g.addColorStop(0, dest ? "#240909" : "#0D0D11")
                    g.addColorStop(1, dest ? "#180606" : "#121217")
                } else if (hov || act) {
                    g.addColorStop(0, "#1D1D24")
                    g.addColorStop(1, "#121217")
                } else {
                    g.addColorStop(0, "#15151B")
                    g.addColorStop(1, "#0C0C10")
                }
                ctx.fillStyle = g
                ctx.fill()

                // Optional 3D machined signal-red left accent cap (for ENV selector)
                if (acc) {
                    ctx.fillStyle = sw.colorAccent.toString()
                    ctx.fillRect(1, 1, 5, h - 2)
                    ctx.fillStyle = sw.colorAccentHighlight.toString()
                    ctx.fillRect(1, 1, 5, 1)
                    ctx.fillStyle = "#08080A"
                    ctx.fillRect(6, 1, 1, h - 2)
                }

                // Crisp outer hairline frame
                traceCap()
                ctx.strokeStyle = act
                                  ? sw.colorAccent.toString()
                                  : (hov ? (dest ? sw.colorAccent.toString() : "#4A4A57") : "#26262F")
                ctx.lineWidth = 1
                ctx.stroke()

                // 1px Top specular bevel catch-light (gives genuine machined thickness)
                ctx.strokeStyle = hov ? "rgba(255,255,255,0.20)" : "rgba(255,255,255,0.10)"
                ctx.lineWidth = 1
                ctx.beginPath()
                ctx.moveTo(acc ? 7 : 1, 1.5)
                ctx.lineTo(w - 1, 1.5)
                ctx.stroke()
            }
        }

        Row {
            id: contentRow
            anchors.verticalCenter: parent.verticalCenter
            anchors.left: parent.left
            anchors.leftMargin: sw.accentCap ? 15 : 13
            spacing: 9

            // Recessed geometric actuator pip (always red on destructive / POWEROFF)
            Rectangle {
                visible: !sw.accentCap
                width: 6
                height: 6
                anchors.verticalCenter: parent.verticalCenter
                color: sw.destructive
                       ? sw.colorAccent
                       : (sw.isHovered ? sw.colorInkLight : "#3C3C48")
                border.width: 1
                border.color: sw.destructive ? sw.colorAccentHighlight : "#18181E"
            }

            Text {
                visible: sw.prefix.length > 0
                text: sw.prefix
                font.family: sw.monoFont
                font.pixelSize: 10
                font.letterSpacing: 1.6
                color: sw.colorMuted
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: sw.label
                font.family: sw.monoFont
                font.pixelSize: 11
                font.bold: sw.accentCap || sw.isHovered
                font.letterSpacing: 1.6
                color: (sw.isHovered || sw.activeState || sw.accentCap) ? sw.colorInkLight : sw.colorSecondary
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                visible: sw.suffix.length > 0
                text: sw.suffix
                font.family: sw.monoFont
                font.pixelSize: 8
                color: sw.colorAccent
                anchors.verticalCenter: parent.verticalCenter
            }
        }
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: sw.clicked()
    }
}
