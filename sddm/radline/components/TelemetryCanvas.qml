import QtQuick
import QtQuick.Layouts

Item {
    id: hud

    property string monoFont: "Monospace"
    property color colorBgDark: "#040405"
    property color colorPlate: "#0B0B0F"
    property color colorAccent: "#D51F1C"
    property color colorAccentHighlight: "#F45B3E"
    property color colorAccentShadow: "#7A0E0C"
    property color colorInkLight: "#FCFBFA"
    property color colorHairline: "#1F1F25"
    property color colorBevel: "#2D2D36"
    property color colorMuted: "#6F6F7A"
    property color colorSecondary: "#B2B2BC"

    property bool use24Hour: true
    property bool showSeconds: true
    property bool showSchematicFrame: true
    property bool showHostname: true
    property bool showKeyboardHints: true
    property string hostLabel: "LOCALHOST"
    property string statusLabel: "STANDBY"
    property bool isError: false
    property bool isVerifying: false
    property bool isGranted: false
    property string selectedSessionName: "DEFAULT"
    property bool sessionMenuOpen: false
    property bool uiReady: false

    // Exposes horizontal anchor for SessionMenu dropdown under topBar ENV switch
    readonly property real sessionAnchorX: topBar.x + sessionSwitch.x

    property bool sessionFlashing: false

    signal toggleSessionMenu()
    signal canvasClicked()

    property string timeMain: "00:00"
    property string timeSec: "00"
    property string timeMeridiem: ""
    property string dateWeekday: "THU"
    property string dateNumeric: "2026.01.01"
    property string dateWeek: "WK 01"

    function flashSessionSwitch() {
        hud.sessionFlashing = true
        sessionFlashTimer.restart()
    }

    Timer {
        id: sessionFlashTimer
        interval: 340
        repeat: false
        onTriggered: hud.sessionFlashing = false
    }

    function updateClock() {
        var now = new Date()
        var hours = now.getHours()
        var mins = now.getMinutes()
        var secs = now.getSeconds()

        if (!hud.use24Hour) {
            hud.timeMeridiem = hours >= 12 ? "PM" : "AM"
            hours = hours % 12
            if (hours === 0) hours = 12
        } else {
            hud.timeMeridiem = ""
        }

        var hh = (hours < 10 ? "0" : "") + hours
        var mm = (mins < 10 ? "0" : "") + mins
        var ss = (secs < 10 ? "0" : "") + secs

        hud.timeMain = hh + ":" + mm
        hud.timeSec = ss

        var days = ["SUN", "MON", "TUE", "WED", "THU", "FRI", "SAT"]
        var yyyy = now.getFullYear()
        var mo = now.getMonth() + 1
        var dd = now.getDate()
        var moStr = (mo < 10 ? "0" : "") + mo
        var ddStr = (dd < 10 ? "0" : "") + dd

        hud.dateWeekday = days[now.getDay()]
        hud.dateNumeric = yyyy + "." + moStr + "." + ddStr

        var tmp = new Date(Date.UTC(now.getFullYear(), now.getMonth(), now.getDate()))
        var dayNum = tmp.getUTCDay() || 7
        tmp.setUTCDate(tmp.getUTCDate() + 4 - dayNum)
        var yearStart = new Date(Date.UTC(tmp.getUTCFullYear(), 0, 1))
        var weekNo = Math.ceil((((tmp - yearStart) / 86400000) + 1) / 7)
        hud.dateWeek = "WK " + (weekNo < 10 ? "0" : "") + weekNo
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: hud.updateClock()
    }

    MouseArea {
        anchors.fill: parent
        onClicked: hud.canvasClicked()
    }

    // =========================================================================
    // MACHINED RECESSED CHASSIS & HARDWARE DETAIL LAYER
    // =========================================================================
    Canvas {
        id: chassisLayer
        anchors.fill: parent
        visible: hud.showSchematicFrame
        opacity: hud.uiReady ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()
        onVisibleChanged: if (visible) requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            if (w <= 0 || h <= 0) return

            var m = 28
            var chamfer = 22
            var topBandY = m + 52
            var botBandY = h - m - 60

            // Subtle radial matte studio vignette on dark bay
            var bgGrad = ctx.createRadialGradient(w * 0.35, h * 0.45, 40, w * 0.4, h * 0.5, Math.max(w, h) * 0.8)
            bgGrad.addColorStop(0.0, "#0A0A0E")
            bgGrad.addColorStop(1.0, hud.colorBgDark.toString())
            ctx.fillStyle = bgGrad
            ctx.fillRect(0, 0, w, h)

            function traceChassis(inset) {
                var a = m + inset
                var c = Math.max(8, chamfer - inset)
                ctx.beginPath()
                ctx.moveTo(a + c + 0.5, a + 0.5)
                ctx.lineTo(w - m - inset + 0.5, a + 0.5)
                ctx.lineTo(w - m - inset + 0.5, h - a + 0.5)
                ctx.lineTo(a + 0.5, h - a + 0.5)
                ctx.lineTo(a + 0.5, a + c + 0.5)
                ctx.closePath()
            }

            // Outer housing plate fill
            traceChassis(0)
            ctx.fillStyle = "#09090D"
            ctx.fill()
            ctx.strokeStyle = "#22222A"
            ctx.lineWidth = 1
            ctx.stroke()

            // Inner recessed bay (sunk 6px inside outer bevel wall)
            traceChassis(6)
            ctx.fillStyle = "#050507"
            ctx.fill()
            ctx.strokeStyle = "#17171D"
            ctx.lineWidth = 1
            ctx.stroke()

            // Top-left 3D chamfered red mechanical corner clamp
            ctx.strokeStyle = hud.colorAccent.toString()
            ctx.lineWidth = 3
            ctx.beginPath()
            ctx.moveTo(m + 1.5, m + chamfer + 22)
            ctx.lineTo(m + 1.5, m + chamfer)
            ctx.lineTo(m + chamfer, m + 1.5)
            ctx.lineTo(m + chamfer + 34, m + 1.5)
            ctx.stroke()

            // Fine specular highlight along the red corner clamp
            ctx.strokeStyle = hud.colorAccentHighlight.toString()
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.moveTo(m + chamfer, m + 0.5)
            ctx.lineTo(m + chamfer + 34, m + 0.5)
            ctx.stroke()

            // Double-bevel horizontal divider rules (top header & bottom rail)
            function drawBevelRule(yPos) {
                ctx.strokeStyle = "#000000"
                ctx.lineWidth = 1
                ctx.beginPath()
                ctx.moveTo(m + 6, yPos - 0.5)
                ctx.lineTo(w - m - 6, yPos - 0.5)
                ctx.stroke()

                ctx.strokeStyle = "#1E1E25"
                ctx.beginPath()
                ctx.moveTo(m + 6, yPos + 0.5)
                ctx.lineTo(w - m - 6, yPos + 0.5)
                ctx.stroke()
            }
            drawBevelRule(topBandY)
            drawBevelRule(botBandY)

            // Stepped internal schematic trace line framing the left instrument bay
            var railX = m + 36
            ctx.strokeStyle = "#191920"
            ctx.lineWidth = 1
            ctx.beginPath()
            ctx.moveTo(railX + 0.5, topBandY + 14)
            ctx.lineTo(railX + 0.5, Math.round(h * 0.42))
            ctx.lineTo(railX - 10 + 0.5, Math.round(h * 0.42) + 10)
            ctx.lineTo(railX - 10 + 0.5, Math.round(h * 0.62))
            ctx.lineTo(railX + 0.5, Math.round(h * 0.62) + 10)
            ctx.lineTo(railX + 0.5, botBandY - 14)
            ctx.stroke()

            // Subtle graduated vertical micro-ticks along left channel
            var tickTop = Math.round(h * 0.25)
            var tickBot = Math.round(h * 0.75)
            var tickCount = 24
            var stepY = (tickBot - tickTop) / tickCount
            for (var t = 0; t <= tickCount; t++) {
                var ty = Math.round(tickTop + t * stepY) + 0.5
                var isMajor = (t % 6 === 0)
                ctx.strokeStyle = isMajor ? "#353540" : "#1E1E26"
                ctx.beginPath()
                ctx.moveTo(m + 10, ty)
                ctx.lineTo(m + (isMajor ? 21 : 15), ty)
                ctx.stroke()
            }

            // Subtle machined corner fastener detents
            function drawFastener(fx, fy) {
                ctx.strokeStyle = "#2A2A33"
                ctx.lineWidth = 1
                ctx.beginPath()
                ctx.arc(fx, fy, 4.5, 0, Math.PI * 2)
                ctx.stroke()
                ctx.fillStyle = "#16161C"
                ctx.beginPath()
                ctx.arc(fx, fy, 1.8, 0, Math.PI * 2)
                ctx.fill()
            }
            drawFastener(w - m - 14, m + 14)
            drawFastener(m + 14, h - m - 14)
            drawFastener(w - m - 14, h - m - 14)

            // Crisp registration crosshairs outside corners
            ctx.strokeStyle = "#363642"
            ctx.lineWidth = 1
            var cs = 5
            var corners = [
                [m - 12, h - m + 10],
                [w - m - 2, m - 12]
            ]
            for (var ci = 0; ci < corners.length; ci++) {
                var cx = corners[ci][0] + 0.5
                var cy = corners[ci][1] + 0.5
                ctx.beginPath()
                ctx.moveTo(cx - cs, cy)
                ctx.lineTo(cx + cs, cy)
                ctx.moveTo(cx, cy - cs)
                ctx.lineTo(cx, cy + cs)
                ctx.stroke()
            }

            // Red mechanical bridge locking top header directly into the 3D StructuralRail
            ctx.fillStyle = hud.colorAccent.toString()
            ctx.fillRect(w - m - 6, topBandY - 2, m + 6, 4)
            ctx.fillStyle = hud.colorAccentHighlight.toString()
            ctx.fillRect(w - m - 6, topBandY - 2, m + 6, 1)
        }
    }

    // =========================================================================
    // TOP TELEMETRY HEADER BAR (Hostname + Session Selector + Status Pill)
    // =========================================================================
    Item {
        id: topBar
        anchors.top: parent.top
        anchors.topMargin: 34
        anchors.left: parent.left
        anchors.leftMargin: 52
        anchors.right: parent.right
        anchors.rightMargin: 46
        height: 46

        RowLayout {
            anchors.fill: parent
            spacing: 16

            // Beveled red node indicator block
            Rectangle {
                width: 10
                height: 10
                color: hud.colorAccent
                border.width: 1
                border.color: hud.colorAccentHighlight
                Layout.alignment: Qt.AlignVCenter
            }

            Text {
                visible: hud.showHostname
                text: "NODE // " + hud.hostLabel
                font.family: hud.monoFont
                font.pixelSize: 12
                font.bold: true
                font.letterSpacing: 2.2
                color: hud.colorInkLight
                Layout.alignment: Qt.AlignVCenter
            }

            // Subtle vertical seam separating host node from environment switch
            Rectangle {
                visible: hud.showHostname
                width: 1
                height: 20
                color: "#262630"
                Layout.alignment: Qt.AlignVCenter
            }

            // Session Switcher (Hyprland / Plasma / etc.) docked in the header
            MachinedSwitch {
                id: sessionSwitch
                Layout.preferredHeight: 34
                Layout.alignment: Qt.AlignVCenter
                prefix: "ENV"
                label: hud.selectedSessionName.toUpperCase()
                suffix: hud.sessionMenuOpen ? "▲" : "▼"
                accentCap: true
                activeState: hud.sessionMenuOpen || hud.sessionFlashing
                monoFont: hud.monoFont
                colorAccent: hud.colorAccent
                colorAccentHighlight: hud.colorAccentHighlight
                colorAccentShadow: hud.colorAccentShadow
                colorInkLight: hud.colorInkLight
                colorMuted: hud.colorMuted
                colorSecondary: hud.colorSecondary
                onClicked: hud.toggleSessionMenu()
            }

            Item { Layout.fillWidth: true }

            // High-contrast hardware status readout
            Row {
                spacing: 10
                Layout.alignment: Qt.AlignVCenter

                Text {
                    text: "SYS.STATE"
                    font.family: hud.monoFont
                    font.pixelSize: 10
                    font.letterSpacing: 1.8
                    color: hud.colorMuted
                    anchors.verticalCenter: parent.verticalCenter
                }

                Rectangle {
                    height: 22
                    width: statePillText.implicitWidth + 16
                    color: hud.isError
                           ? hud.colorAccent
                           : (hud.isGranted ? hud.colorInkLight : "#16161C")
                    border.width: 1
                    border.color: hud.isError
                                  ? hud.colorAccentHighlight
                                  : (hud.isVerifying ? hud.colorInkLight : "#343440")
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        id: statePillText
                        anchors.centerIn: parent
                        text: hud.statusLabel
                        font.family: hud.monoFont
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: 1.6
                        color: hud.isGranted ? "#060608" : hud.colorInkLight
                    }
                }
            }
        }
    }

    // =========================================================================
    // HERO CLOCK & MACHINED DUAL-READOUT INSTRUMENT BAY (Center-Left)
    // =========================================================================
    Column {
        id: clockBlock
        anchors.left: parent.left
        anchors.leftMargin: Math.max(84, Math.round(parent.width * 0.085))
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -10
        spacing: 0

        opacity: hud.uiReady ? 1.0 : 0.0
        transform: Translate {
            y: hud.uiReady ? 0 : 14
            Behavior on y { NumberAnimation { duration: 420; easing.type: Easing.OutExpo } }
        }
        Behavior on opacity { NumberAnimation { duration: 420; easing.type: Easing.OutCubic } }

        // Subtle recessed eyebrow tag
        Row {
            spacing: 10
            bottomPadding: 10

            Rectangle {
                width: 14
                height: 3
                color: hud.colorAccent
                anchors.verticalCenter: parent.verticalCenter
            }

            Text {
                text: "CHRONO // LOCAL"
                font.family: hud.monoFont
                font.pixelSize: 11
                font.letterSpacing: 2.6
                color: hud.colorMuted
            }
        }

        // Primary Time + 3D Beveled Signal-Red Seconds Module
        Row {
            spacing: 16

            Text {
                id: mainTimeText
                text: hud.timeMain
                font.family: hud.monoFont
                font.pixelSize: Math.max(76, Math.min(138, Math.round(hud.width * 0.105)))
                font.weight: Font.Light
                font.letterSpacing: -3
                color: hud.colorInkLight
                lineHeight: 0.90
            }

            Column {
                anchors.bottom: mainTimeText.bottom
                anchors.bottomMargin: Math.round(mainTimeText.font.pixelSize * 0.13)
                spacing: 8

                // 3D Beveled Signal-Red Seconds Block
                Item {
                    visible: hud.showSeconds
                    width: secText.implicitWidth + 20
                    height: secText.implicitHeight + 13

                    // Bottom physical extrusion thickness
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        height: 3
                        color: hud.colorAccentShadow
                    }

                    // Main red cap
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 3
                        gradient: Gradient {
                            GradientStop { position: 0.0; color: "#DE2520" }
                            GradientStop { position: 1.0; color: "#BC1B17" }
                        }
                        border.width: 1
                        border.color: "#0A0A0D"

                        Rectangle {
                            anchors.top: parent.top
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.margins: 1
                            height: 1
                            color: hud.colorAccentHighlight
                        }

                        Text {
                            id: secText
                            anchors.centerIn: parent
                            text: ":" + hud.timeSec
                            font.family: hud.monoFont
                            font.pixelSize: Math.max(20, Math.round(mainTimeText.font.pixelSize * 0.24))
                            font.bold: true
                            font.letterSpacing: 1.0
                            color: hud.colorInkLight
                        }
                    }
                }

                Text {
                    visible: !hud.use24Hour && hud.timeMeridiem.length > 0
                    text: hud.timeMeridiem
                    font.family: hud.monoFont
                    font.pixelSize: 13
                    font.bold: true
                    font.letterSpacing: 2.4
                    color: hud.colorSecondary
                }
            }
        }

        // Stepped Machined Horizontal Instrument Rail (separates Time and Date cleanly)
        Item {
            id: clockDivider
            width: Math.max(360, Math.min(560, mainTimeText.implicitWidth + 110))
            height: 32

            // Recessed dark groove
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                height: 3
                color: "#000000"
                border.width: 1
                border.color: "#1B1B22"
            }

            // Raised 3D red lead bar with top highlight
            Rectangle {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: 72
                height: 4
                color: hud.colorAccent

                Rectangle {
                    anchors.top: parent.top
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: 1
                    color: hud.colorAccentHighlight
                }
            }

            // Precision graduated ruler ticks along right end
            Row {
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                spacing: 9
                Repeater {
                    model: 16
                    delegate: Rectangle {
                        width: 1
                        height: (index % 5 === 0) ? 10 : 5
                        anchors.verticalCenter: parent.verticalCenter
                        color: (index === 15) ? hud.colorAccent : (index % 5 === 0 ? "#4D4D5C" : "#2A2A34")
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // HIGHLIGHTED DATE MODULE (Inverted Stark-White Day Plate + Machined Housing)
        // Distinct tonal contrast (white/charcoal) so it highlights cleanly without
        // competing with the signal-red :SS accent or hero clock numerals above.
        // ---------------------------------------------------------------------
        Item {
            id: dateModule
            width: dateRowContent.implicitWidth + 6
            height: 40

            // 3D Bottom extrusion drop-shadow
            Canvas {
                anchors.fill: parent
                onWidthChanged: requestPaint()
                onHeightChanged: requestPaint()
                onPaint: {
                    var ctx = getContext("2d")
                    ctx.reset()
                    var w = width
                    var h = height
                    var c = 8
                    if (w <= 0 || h <= 0) return

                    // Extruded black shadow base
                    ctx.beginPath()
                    ctx.moveTo(0, 3)
                    ctx.lineTo(w, 3)
                    ctx.lineTo(w, h - c)
                    ctx.lineTo(w - c, h)
                    ctx.lineTo(0, h)
                    ctx.closePath()
                    ctx.fillStyle = "#000000"
                    ctx.fill()

                    // Machined dark-anodized housing surface
                    ctx.beginPath()
                    ctx.moveTo(0.5, 0.5)
                    ctx.lineTo(w - 0.5, 0.5)
                    ctx.lineTo(w - 0.5, h - c - 3.5)
                    ctx.lineTo(w - c - 0.5, h - 3.5)
                    ctx.lineTo(0.5, h - 3.5)
                    ctx.closePath()

                    var g = ctx.createLinearGradient(0, 0, 0, h - 3)
                    g.addColorStop(0.0, "#17171E")
                    g.addColorStop(1.0, "#0E0E13")
                    ctx.fillStyle = g
                    ctx.fill()

                    // Crisp outer gunmetal bevel border
                    ctx.strokeStyle = "#32323E"
                    ctx.lineWidth = 1
                    ctx.stroke()

                    // Subtle top catch-light along machined edge
                    ctx.strokeStyle = "rgba(252, 251, 250, 0.16)"
                    ctx.beginPath()
                    ctx.moveTo(1, 1.5)
                    ctx.lineTo(w - 1, 1.5)
                    ctx.stroke()
                }
            }

            Row {
                id: dateRowContent
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 3
                spacing: 0

                // Inverted Stark-White Day Plate (echoes right faceplate & GRUB status badges)
                Rectangle {
                    id: dayBadge
                    width: dayText.implicitWidth + 24
                    height: parent.height
                    color: "#FAF9F6"
                    border.width: 1
                    border.color: "#09090B"

                    // Subtle top white sheen & bottom machined lip
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 1
                        height: 2
                        color: "#D4D1C9"
                    }

                    Text {
                        id: dayText
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -1
                        text: hud.dateWeekday
                        font.family: hud.monoFont
                        font.pixelSize: 14
                        font.bold: true
                        font.letterSpacing: 2.6
                        color: "#07070A"
                    }
                }

                // Bright Stark-White Date Readout inside dark anodized bay
                Item {
                    width: dateNumText.implicitWidth + 32
                    height: parent.height

                    Text {
                        id: dateNumText
                        anchors.centerIn: parent
                        text: hud.dateNumeric
                        font.family: hud.monoFont
                        font.pixelSize: 17
                        font.bold: true
                        font.letterSpacing: 3.2
                        color: hud.colorInkLight
                    }
                }

                // Machined vertical separator
                Rectangle {
                    width: 1
                    height: parent.height - 14
                    anchors.verticalCenter: parent.verticalCenter
                    color: "#2C2C36"
                }

                // ISO Week Tag
                Item {
                    width: weekText.implicitWidth + 28
                    height: parent.height

                    Text {
                        id: weekText
                        anchors.centerIn: parent
                        text: hud.dateWeek
                        font.family: hud.monoFont
                        font.pixelSize: 12
                        font.bold: true
                        font.letterSpacing: 2.0
                        color: "#9A9AA8"
                    }
                }
            }
        }
    }

    // =========================================================================
    // BOTTOM TACTILE 3D KEYCAP CONTROL RAIL
    // =========================================================================
    Item {
        id: bottomRail
        anchors.left: parent.left
        anchors.leftMargin: 44
        anchors.right: parent.right
        anchors.rightMargin: 44
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 38
        height: 46

        component DarkKeyHint: Row {
            property string keyText: ""
            property string actionText: ""
            spacing: 7

            Rectangle {
                height: 22
                width: dkLabel.implicitWidth + 12
                color: "#111116"
                border.width: 1
                border.color: "#2D2D38"
                anchors.verticalCenter: parent.verticalCenter

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 2
                    color: "#07070A"
                }

                Text {
                    id: dkLabel
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -1
                    text: keyText
                    font.family: hud.monoFont
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.0
                    color: hud.colorSecondary
                }
            }

            Text {
                text: actionText
                font.family: hud.monoFont
                font.pixelSize: 10
                font.letterSpacing: 1.6
                color: hud.colorMuted
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        RowLayout {
            anchors.fill: parent
            spacing: 16

            // Auto-shown Keyboard Layout Switcher (>1 configured layout)
            MachinedSwitch {
                id: kbSwitch
                readonly property int layoutLen: (typeof keyboard !== "undefined" && keyboard && keyboard.layouts)
                                                 ? keyboard.layouts.length : 0
                readonly property string currentLayoutShort: {
                    if (layoutLen > 0 && keyboard.currentLayout >= 0 && keyboard.currentLayout < layoutLen) {
                        var l = keyboard.layouts[keyboard.currentLayout]
                        return l && l.shortName ? String(l.shortName).toUpperCase() : "US"
                    }
                    return ""
                }
                visible: layoutLen > 1
                prefix: "KEY"
                label: currentLayoutShort
                monoFont: hud.monoFont
                colorAccent: hud.colorAccent
                colorAccentHighlight: hud.colorAccentHighlight
                colorAccentShadow: hud.colorAccentShadow
                colorInkLight: hud.colorInkLight
                colorMuted: hud.colorMuted
                colorSecondary: hud.colorSecondary
                Layout.alignment: Qt.AlignVCenter
                onClicked: {
                    if (layoutLen > 1) {
                        keyboard.currentLayout = (keyboard.currentLayout + 1) % layoutLen
                    }
                }
            }

            // Subtle machined keycap hints for the new session / user shortcuts
            Row {
                visible: hud.showKeyboardHints
                spacing: 18
                Layout.alignment: Qt.AlignVCenter

                DarkKeyHint {
                    keyText: "TAB"
                    actionText: "SESSION"
                }

                DarkKeyHint {
                    keyText: "CTRL+TAB"
                    actionText: "USER"
                }
            }

            Item { Layout.fillWidth: true }

            PowerBar {
                Layout.alignment: Qt.AlignVCenter
                monoFont: hud.monoFont
                colorAccent: hud.colorAccent
                colorAccentHighlight: hud.colorAccentHighlight
                colorAccentShadow: hud.colorAccentShadow
                colorInkLight: hud.colorInkLight
                colorMuted: hud.colorMuted
                colorSecondary: hud.colorSecondary
            }
        }
    }
}
