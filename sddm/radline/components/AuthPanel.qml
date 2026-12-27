import QtQuick
import QtQuick.Layouts

Item {
    id: panel

    property string monoFont: "Monospace"
    property color colorBgLight: "#FAF9F6"
    property color colorRecess: "#EAE7E0"
    property color colorSeam: "#D7D4CD"
    property color colorBorder: "#C4C0B8"
    property color colorMuted: "#6C6963"
    property color colorInkDark: "#0A0A0D"
    property color colorInkLight: "#FCFBFA"
    property color colorAccent: "#D51F1C"
    property color colorAccentHighlight: "#F45B3E"
    property color colorAccentShadow: "#7A0E0C"

    property bool capsLockOn: false
    property bool isAuthenticating: false
    property bool loginFailedState: false
    property bool loginGrantedState: false
    property string errorText: ""
    property bool showKeyboardHints: true
    property bool uiReady: false

    property int selectedUserIndex: (typeof userModel !== "undefined" && userModel && userModel.lastIndex >= 0 && userModel.lastIndex < userModel.count)
                                    ? userModel.lastIndex : 0
    property string selectedUserName: (typeof userModel !== "undefined" && userModel && userModel.lastUser)
                                      ? String(userModel.lastUser) : ""
    property bool revealPassword: false

    readonly property int userCount: (typeof userModel !== "undefined" && userModel) ? userModel.count : 0

    signal submitRequested(string username, string password)
    signal cycleSessionRequested(int delta)
    signal escapePressed()

    clip: true

    function focusPassword() {
        if (panel.userCount === 0) {
            manualUserInput.forceActiveFocus()
        } else {
            passwordInput.forceActiveFocus()
        }
    }

    function triggerError() {
        passwordInput.text = ""
        shakeAnim.restart()
        passwordInput.forceActiveFocus()
    }

    function selectUserByIndex(idx) {
        if (panel.userCount <= 0) return
        var wrapped = ((idx % panel.userCount) + panel.userCount) % panel.userCount
        panel.selectedUserIndex = wrapped
        if (userRepeater.count > wrapped && userRepeater.itemAt(wrapped)) {
            panel.selectedUserName = userRepeater.itemAt(wrapped).userName
        }
        passwordInput.forceActiveFocus()
    }

    function cycleUser(delta) {
        if (panel.userCount > 1) {
            panel.selectUserByIndex(panel.selectedUserIndex + delta)
        }
    }

    function activeUsername() {
        if (panel.userCount === 0)
            return manualUserInput.text
        if (userRepeater.count > panel.selectedUserIndex && userRepeater.itemAt(panel.selectedUserIndex))
            return userRepeater.itemAt(panel.selectedUserIndex).userName
        return panel.selectedUserName
    }

    // Subtle powder-coated ceramic white studio gradient
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#FCFBFA" }
            GradientStop { position: 0.55; color: panel.colorBgLight }
            GradientStop { position: 1.0; color: "#F1EFEA" }
        }
    }

    MouseArea {
        anchors.fill: parent
        onClicked: panel.focusPassword()
    }

    // =========================================================================
    // MILLED FACEPLATE SEAMS, FASTENERS & CAST SHADOW FROM 3D RED BULKHEAD
    // =========================================================================
    Canvas {
        id: faceplateCanvas
        anchors.fill: parent
        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            if (w <= 0 || h <= 0) return

            // 1. Ambient occlusion cast shadow from the raised 3D red rail on the left
            var ao = ctx.createLinearGradient(0, 0, 22, 0)
            ao.addColorStop(0.0, "rgba(10, 10, 14, 0.22)")
            ao.addColorStop(0.32, "rgba(10, 10, 14, 0.07)")
            ao.addColorStop(1.0, "rgba(10, 10, 14, 0.0)")
            ctx.fillStyle = ao
            ctx.fillRect(0, 0, 22, h)

            // Helper: 2-pass embossed engraved seam (dark shadow + bright catch-light)
            function drawEngravedPath(pts) {
                if (pts.length < 2) return
                // Dark recessed groove
                ctx.strokeStyle = "#CFCCC5"
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.moveTo(pts[0][0] + 0.5, pts[0][1] + 0.5)
                for (var i = 1; i < pts.length; i++)
                    ctx.lineTo(pts[i][0] + 0.5, pts[i][1] + 0.5)
                ctx.stroke()

                // 1px bright specular catch-light right beside groove
                ctx.strokeStyle = "rgba(255, 255, 255, 0.90)"
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.moveTo(pts[0][0] + 1.5, pts[0][1] + 1.5)
                for (var j = 1; j < pts.length; j++)
                    ctx.lineTo(pts[j][0] + 1.5, pts[j][1] + 1.5)
                ctx.stroke()
            }

            // 2. Stepped architectural panel seam running vertically along right margin
            var rx = w - 26
            drawEngravedPath([
                [rx, 0],
                [rx, Math.round(h * 0.20)],
                [rx - 10, Math.round(h * 0.20) + 10],
                [rx - 10, Math.round(h * 0.74)],
                [rx, Math.round(h * 0.74) + 10],
                [rx, h]
            ])

            // 3. Top header engraved horizontal rule
            var topY = 80
            drawEngravedPath([[0, topY], [w, topY]])

            // 4. Bottom footer engraved horizontal rule
            var botY = h - 88
            drawEngravedPath([[0, botY], [w, botY]])

            // 5. Recessed horizontal mechanical accent block locking into the red rail
            ctx.fillStyle = panel.colorAccent.toString()
            ctx.fillRect(0, topY - 2, 56, 5)
            ctx.fillStyle = panel.colorAccentHighlight.toString()
            ctx.fillRect(0, topY - 2, 56, 1)
            ctx.fillStyle = panel.colorAccentShadow.toString()
            ctx.fillRect(0, topY + 2, 56, 1)

            // 6. Subtle machined recessed fastener detents (top-right & bottom-right)
            function drawWhiteFastener(fx, fy) {
                // Outer beveled ring
                ctx.strokeStyle = "#BDB9B1"
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.arc(fx, fy, 5.5, 0, Math.PI * 2)
                ctx.stroke()
                // Inner socket
                ctx.strokeStyle = "#8C8880"
                ctx.lineWidth = 1.0
                ctx.beginPath()
                ctx.arc(fx, fy, 2.6, 0, Math.PI * 2)
                ctx.stroke()
                // Micro center cross
                ctx.beginPath()
                ctx.moveTo(fx - 1.5, fy)
                ctx.lineTo(fx + 1.5, fy)
                ctx.moveTo(fx, fy - 1.5)
                ctx.lineTo(fx, fy + 1.5)
                ctx.stroke()
            }
            drawWhiteFastener(w - 14, 18)
            drawWhiteFastener(w - 14, h - 18)

            // Tiny registration dot along the stepped right seam
            ctx.fillStyle = "#9C9890"
            ctx.beginPath()
            ctx.arc(rx - 10 + 0.5, Math.round(h * 0.50), 2.2, 0, Math.PI * 2)
            ctx.fill()
        }
    }

    // =========================================================================
    // TOP HEADER BAY
    // =========================================================================
    Item {
        id: panelHeader
        anchors.top: parent.top
        anchors.topMargin: 28
        anchors.left: parent.left
        anchors.leftMargin: 34
        anchors.right: parent.right
        anchors.rightMargin: 44
        height: 46

        RowLayout {
            anchors.fill: parent

            Column {
                Layout.alignment: Qt.AlignVCenter
                spacing: 2

                Text {
                    text: "AUTH // TERMINAL"
                    font.family: panel.monoFont
                    font.pixelSize: 12
                    font.bold: true
                    font.letterSpacing: 2.2
                    color: panel.colorInkDark
                }

            }

            Item { Layout.fillWidth: true }

            // 3D Beveled Mechanical Status Pill
            Item {
                width: badgeText.implicitWidth + 18
                height: 25
                Layout.alignment: Qt.AlignVCenter

                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 2
                    color: "#000000"
                    opacity: 0.3
                }

                Rectangle {
                    anchors.fill: parent
                    anchors.bottomMargin: 2
                    color: panel.capsLockOn
                           ? panel.colorAccent
                           : (panel.loginGrantedState ? "#1E6F3A" : panel.colorInkDark)

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 1
                        color: panel.capsLockOn ? panel.colorAccentHighlight : "#363642"
                    }

                    Text {
                        id: badgeText
                        anchors.centerIn: parent
                        text: panel.capsLockOn
                              ? "CAPS ON"
                              : (panel.loginGrantedState ? "UNLOCKED" : (panel.isAuthenticating ? "VERIFY" : "LOCKED"))
                        font.family: panel.monoFont
                        font.pixelSize: 10
                        font.bold: true
                        font.letterSpacing: 1.6
                        color: panel.colorInkLight
                    }
                }
            }
        }
    }

    // =========================================================================
    // MAIN MILLED AUTHENTICATION STACK (Vertically Centered)
    // =========================================================================
    Column {
        id: authStack
        anchors.left: parent.left
        anchors.leftMargin: 34
        anchors.right: parent.right
        anchors.rightMargin: 48
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -4
        spacing: 26

        opacity: panel.uiReady ? 1.0 : 0.0
        transform: Translate {
            x: panel.uiReady ? 0 : 18
            Behavior on x { NumberAnimation { duration: 380; easing.type: Easing.OutExpo } }
        }
        Behavior on opacity { NumberAnimation { duration: 360; easing.type: Easing.OutCubic } }

        // ---------------------------------------------------------------------
        // SECTION 1 : 3D MACHINED OPERATOR CARTRIDGES (Scales 1 -> 3+ users)
        // ---------------------------------------------------------------------
        Column {
            width: parent.width
            spacing: 10

            RowLayout {
                width: parent.width

                Text {
                    text: panel.userCount > 1 ? "CREW BAY" : "MEMBERS"
                    font.family: panel.monoFont
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 2.4
                    color: panel.colorMuted
                }

                Item { Layout.fillWidth: true }

                Text {
                    visible: panel.userCount > 1
                    text: ((panel.selectedUserIndex + 1 < 10 ? "0" : "") + (panel.selectedUserIndex + 1))
                          + " / "
                          + ((panel.userCount < 10 ? "0" : "") + panel.userCount)
                    font.family: panel.monoFont
                    font.pixelSize: 11
                    font.bold: true
                    font.letterSpacing: 1.4
                    color: panel.colorAccent
                }
            }

            Flickable {
                visible: panel.userCount > 0
                width: parent.width
                height: Math.min(234, userListCol.implicitHeight)
                contentHeight: userListCol.implicitHeight
                clip: true
                interactive: userListCol.implicitHeight > 234

                Column {
                    id: userListCol
                    width: parent.width
                    spacing: 8

                    Repeater {
                        id: userRepeater
                        model: userModel

                        delegate: Item {
                            id: userCard
                            width: userListCol.width
                            height: hasSubName ? 62 : 54

                            readonly property string userName: (model.name !== undefined && model.name !== null)
                                                               ? String(model.name) : ""
                            readonly property string realNameStr: (model.realName !== undefined && model.realName !== null)
                                                                  ? String(model.realName).trim() : ""
                            readonly property bool hasSubName: realNameStr.length > 0 && realNameStr.toLowerCase() !== userName.toLowerCase()
                            readonly property bool isActive: index === panel.selectedUserIndex

                            Component.onCompleted: {
                                if (index === panel.selectedUserIndex && userName.length > 0) {
                                    panel.selectedUserName = userName
                                }
                            }

                            // 3D Chamfered Hardware Cartridge Rendering
                            Canvas {
                                id: cardCanvas
                                anchors.fill: parent
                                property bool act: userCard.isActive
                                property bool hov: userMouse.containsMouse

                                onWidthChanged: requestPaint()
                                onHeightChanged: requestPaint()
                                onActChanged: requestPaint()
                                onHovChanged: requestPaint()

                                onPaint: {
                                    var ctx = getContext("2d")
                                    ctx.reset()
                                    var w = width
                                    var h = height
                                    var c = 9
                                    if (w <= 0 || h <= 0) return

                                    function traceCard(topOff, botOff) {
                                        ctx.beginPath()
                                        ctx.moveTo(0.5, topOff + 0.5)
                                        ctx.lineTo(w - 0.5, topOff + 0.5)
                                        ctx.lineTo(w - 0.5, h - botOff - c - 0.5)
                                        ctx.lineTo(w - c - 0.5, h - botOff - 0.5)
                                        ctx.lineTo(0.5, h - botOff - 0.5)
                                        ctx.closePath()
                                    }

                                    if (act) {
                                        // 3px physical drop extrusion onto white faceplate
                                        traceCard(3, 0)
                                        ctx.fillStyle = "rgba(0, 0, 0, 0.24)"
                                        ctx.fill()

                                        // Raised dark anodized operator cartridge
                                        traceCard(0, 3)
                                        var cg = ctx.createLinearGradient(0, 0, 0, h - 3)
                                        cg.addColorStop(0.0, "#17171E")
                                        cg.addColorStop(1.0, "#0A0A0E")
                                        ctx.fillStyle = cg
                                        ctx.fill()

                                        // Sculpted 3D signal-red locking tab on left edge
                                        var tabW = 10
                                        ctx.fillStyle = panel.colorAccent.toString()
                                        ctx.fillRect(1, 1, tabW, h - 5)
                                        // Specular bevel on red tab
                                        ctx.fillStyle = panel.colorAccentHighlight.toString()
                                        ctx.fillRect(1, 1, tabW, 1.5)
                                        // Engraved vertical seam inside red tab
                                        ctx.fillStyle = "#08080A"
                                        ctx.fillRect(tabW - 2, 1, 1, h - 5)
                                        ctx.fillRect(tabW + 1, 1, 1, h - 5)

                                        // Crisp outer edge & top catch-light
                                        traceCard(0, 3)
                                        ctx.strokeStyle = "#050507"
                                        ctx.lineWidth = 1
                                        ctx.stroke()

                                        ctx.strokeStyle = "rgba(255, 255, 255, 0.16)"
                                        ctx.beginPath()
                                        ctx.moveTo(tabW + 2, 1.5)
                                        ctx.lineTo(w - 1, 1.5)
                                        ctx.stroke()

                                        // Crisp angled //// hardware motif on right
                                        ctx.fillStyle = "rgba(252, 251, 250, 0.22)"
                                        for (var k = 0; k < 4; k++) {
                                            var sx = w - 42 + k * 7
                                            ctx.beginPath()
                                            ctx.moveTo(sx + 4, 15)
                                            ctx.lineTo(sx + 7, 15)
                                            ctx.lineTo(sx + 2, h - 18)
                                            ctx.lineTo(sx - 1, h - 18)
                                            ctx.closePath()
                                            ctx.fill()
                                        }
                                    } else {
                                        // Inactive: Recessed flush slot sunk into the white faceplate
                                        traceCard(1, 1)
                                        ctx.fillStyle = hov ? "#E3E0D8" : "#ECEAE3"
                                        ctx.fill()

                                        // Inner top recess shadow
                                        ctx.fillStyle = "rgba(0, 0, 0, 0.08)"
                                        ctx.fillRect(1, 2, w - 2, 2)

                                        // Border seam
                                        traceCard(1, 1)
                                        ctx.strokeStyle = hov ? "#9D9990" : "#CAC6BE"
                                        ctx.lineWidth = 1
                                        ctx.stroke()

                                        // Bottom bright catch-light rim
                                        ctx.strokeStyle = "#FFFFFF"
                                        ctx.beginPath()
                                        ctx.moveTo(1, h - 0.5)
                                        ctx.lineTo(w - c, h - 0.5)
                                        ctx.stroke()
                                    }
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: userCard.isActive ? 22 : 16
                                anchors.rightMargin: userCard.isActive ? 48 : 16
                                anchors.bottomMargin: userCard.isActive ? 3 : 0
                                spacing: 14

                                Text {
                                    text: (index + 1 < 10 ? "0" : "") + (index + 1)
                                    font.family: panel.monoFont
                                    font.pixelSize: 12
                                    font.bold: true
                                    color: userCard.isActive ? panel.colorAccent : panel.colorMuted
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Column {
                                    Layout.fillWidth: true
                                    Layout.alignment: Qt.AlignVCenter
                                    spacing: 2

                                    Text {
                                        width: parent.width
                                        text: userCard.userName.toUpperCase()
                                        font.family: panel.monoFont
                                        font.pixelSize: 15
                                        font.bold: true
                                        font.letterSpacing: 1.8
                                        color: userCard.isActive ? panel.colorInkLight : panel.colorInkDark
                                        elide: Text.ElideRight
                                    }

                                    Text {
                                        visible: userCard.hasSubName
                                        width: parent.width
                                        text: userCard.realNameStr
                                        font.family: panel.monoFont
                                        font.pixelSize: 11
                                        font.letterSpacing: 0.6
                                        color: userCard.isActive ? "#9898A4" : panel.colorMuted
                                        elide: Text.ElideRight
                                    }
                                }
                            }

                            MouseArea {
                                id: userMouse
                                anchors.fill: parent
                                hoverEnabled: true
                                cursorShape: panel.userCount > 1 ? Qt.PointingHandCursor : Qt.ArrowCursor
                                onClicked: {
                                    panel.selectedUserIndex = index
                                    panel.selectedUserName = userCard.userName
                                    passwordInput.forceActiveFocus()
                                }
                            }
                        }
                    }
                }
            }

            // Fallback manual username cavity (if HideUsers=true in SDDM)
            Item {
                visible: panel.userCount === 0
                width: parent.width
                height: 50

                Rectangle {
                    anchors.fill: parent
                    color: panel.colorRecess
                    border.width: 1
                    border.color: manualUserInput.activeFocus ? panel.colorInkDark : panel.colorBorder

                    Rectangle {
                        anchors.top: parent.top
                        anchors.left: parent.left
                        anchors.right: parent.right
                        height: 2
                        color: "#000000"
                        opacity: 0.10
                    }

                    Rectangle {
                        anchors.left: parent.left
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        width: 8
                        color: panel.colorAccent
                    }

                    TextInput {
                        id: manualUserInput
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 14
                        verticalAlignment: TextInput.AlignVCenter
                        font.family: panel.monoFont
                        font.pixelSize: 14
                        font.letterSpacing: 1.2
                        color: panel.colorInkDark
                        selectionColor: panel.colorAccent
                        selectedTextColor: panel.colorInkLight
                        clip: true
                        Keys.onTabPressed: function(event) {
                            if (event.modifiers & Qt.ControlModifier) {
                                panel.cycleUser(1)
                            } else {
                                panel.cycleSessionRequested(1)
                            }
                            event.accepted = true
                        }
                        Keys.onBacktabPressed: function(event) {
                            if (event.modifiers & Qt.ControlModifier) {
                                panel.cycleUser(-1)
                            } else {
                                panel.cycleSessionRequested(-1)
                            }
                            event.accepted = true
                        }
                        Keys.onReturnPressed: function(event) {
                            passwordInput.forceActiveFocus()
                            event.accepted = true
                        }
                        Keys.onEnterPressed: function(event) {
                            passwordInput.forceActiveFocus()
                            event.accepted = true
                        }

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "ENTER USERNAME"
                            font.family: panel.monoFont
                            font.pixelSize: 11
                            font.letterSpacing: 2.0
                            color: panel.colorMuted
                            visible: manualUserInput.text.length === 0
                        }
                    }
                }
            }
        }

        // ---------------------------------------------------------------------
        // SECTION 2 : MILLED RECESSED PASSKEY CAVITY & 3D ACTUATOR TRIGGER
        // ---------------------------------------------------------------------
        Column {
            id: passSection
            width: parent.width
            spacing: 12

            // Crisp mechanical horizontal shake on failed login
            SequentialAnimation {
                id: shakeAnim
                NumberAnimation { target: passCavity; property: "x"; to: -9; duration: 45; easing.type: Easing.InOutQuad }
                NumberAnimation { target: passCavity; property: "x"; to: 9; duration: 55; easing.type: Easing.InOutQuad }
                NumberAnimation { target: passCavity; property: "x"; to: -5; duration: 50; easing.type: Easing.InOutQuad }
                NumberAnimation { target: passCavity; property: "x"; to: 4; duration: 45; easing.type: Easing.InOutQuad }
                NumberAnimation { target: passCavity; property: "x"; to: 0; duration: 40; easing.type: Easing.OutQuad }
            }

            RowLayout {
                width: parent.width

                Text {
                    text: "PASSKEY SLOT"
                    font.family: panel.monoFont
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 2.4
                    color: panel.colorMuted
                }

                Item { Layout.fillWidth: true }

                Text {
                    visible: panel.capsLockOn
                    text: "CAPS LOCK ACTIVE"
                    font.family: panel.monoFont
                    font.pixelSize: 10
                    font.bold: true
                    font.letterSpacing: 1.4
                    color: panel.colorAccent
                }
            }

            // Milled Recessed Passkey Cavity
            Item {
                width: parent.width
                height: 52

                Item {
                    id: passCavity
                    width: parent.width
                    height: 52

                    Canvas {
                        id: cavityCanvas
                        anchors.fill: parent
                        property bool focused: passwordInput.activeFocus
                        property bool failed: panel.loginFailedState

                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                        onFocusedChanged: requestPaint()
                        onFailedChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            var w = width
                            var h = height
                            var c = 8
                            if (w <= 0 || h <= 0) return

                            function traceSlot() {
                                ctx.beginPath()
                                ctx.moveTo(0.5, 0.5)
                                ctx.lineTo(w - 0.5, 0.5)
                                ctx.lineTo(w - 0.5, h - c - 1.5)
                                ctx.lineTo(w - c - 0.5, h - 1.5)
                                ctx.lineTo(0.5, h - 1.5)
                                ctx.closePath()
                            }

                            // Recessed cavity fill
                            traceSlot()
                            ctx.fillStyle = focused ? "#ECE9E2" : "#E6E3DC"
                            ctx.fill()

                            // Inner top milled drop-shadow (simulates depth cut into faceplate)
                            ctx.save()
                            traceSlot()
                            ctx.clip()
                            var inShadow = ctx.createLinearGradient(0, 0, 0, 8)
                            inShadow.addColorStop(0.0, "rgba(0, 0, 0, 0.16)")
                            inShadow.addColorStop(1.0, "rgba(0, 0, 0, 0.0)")
                            ctx.fillStyle = inShadow
                            ctx.fillRect(0, 0, w, 8)

                            // 10px 3D machined signal-red lock block on left edge
                            ctx.fillStyle = panel.colorAccent.toString()
                            ctx.fillRect(1, 1, 10, h - 3)
                            ctx.fillStyle = panel.colorAccentHighlight.toString()
                            ctx.fillRect(1, 1, 10, 1.5)
                            ctx.fillStyle = "#08080A"
                            ctx.fillRect(8, 1, 1, h - 3)
                            ctx.fillRect(11, 1, 1, h - 3)
                            ctx.restore()

                            // Outer crisp border
                            traceSlot()
                            ctx.strokeStyle = failed
                                              ? panel.colorAccent.toString()
                                              : (focused ? panel.colorInkDark.toString() : "#B9B5AD")
                            ctx.lineWidth = focused || failed ? 1.5 : 1.0
                            ctx.stroke()

                            // 1px bright bottom rim catch-light on the white faceplate edge
                            ctx.strokeStyle = "#FFFFFF"
                            ctx.lineWidth = 1
                            ctx.beginPath()
                            ctx.moveTo(1, h - 0.5)
                            ctx.lineTo(w - c, h - 0.5)
                            ctx.stroke()
                        }
                    }

                    TextInput {
                        id: passwordInput
                        anchors.left: parent.left
                        anchors.leftMargin: 22
                        anchors.right: peekBtn.left
                        anchors.rightMargin: 8
                        anchors.top: parent.top
                        anchors.bottom: parent.bottom
                        anchors.bottomMargin: 2
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: panel.revealPassword ? TextInput.Normal : TextInput.Password
                        passwordCharacter: "■"
                        font.family: panel.monoFont
                        font.pixelSize: panel.revealPassword ? 14 : 12
                        font.letterSpacing: panel.revealPassword ? 1.0 : 4.0
                        color: panel.colorInkDark
                        selectionColor: panel.colorAccent
                        selectedTextColor: panel.colorInkLight
                        enabled: !panel.isAuthenticating
                        clip: true

                        Keys.onReturnPressed: function(event) {
                            panel.submitRequested(panel.activeUsername(), passwordInput.text)
                            event.accepted = true
                        }
                        Keys.onEnterPressed: function(event) {
                            panel.submitRequested(panel.activeUsername(), passwordInput.text)
                            event.accepted = true
                        }
                        Keys.onEscapePressed: function(event) {
                            passwordInput.text = ""
                            panel.escapePressed()
                            event.accepted = true
                        }
                        Keys.onUpPressed: function(event) {
                            if (panel.userCount > 1) {
                                panel.selectUserByIndex(panel.selectedUserIndex - 1)
                                event.accepted = true
                            }
                        }
                        Keys.onDownPressed: function(event) {
                            if (panel.userCount > 1) {
                                panel.selectUserByIndex(panel.selectedUserIndex + 1)
                                event.accepted = true
                            }
                        }
                        Keys.onTabPressed: function(event) {
                            if (event.modifiers & Qt.ControlModifier) {
                                panel.cycleUser(1)
                            } else {
                                panel.cycleSessionRequested(1)
                            }
                            event.accepted = true
                        }
                        Keys.onBacktabPressed: function(event) {
                            if (event.modifiers & Qt.ControlModifier) {
                                panel.cycleUser(-1)
                            } else {
                                panel.cycleSessionRequested(-1)
                            }
                            event.accepted = true
                        }

                        Text {
                            anchors.fill: parent
                            verticalAlignment: Text.AlignVCenter
                            text: "ENTER CREDENTIALS"
                            font.family: panel.monoFont
                            font.pixelSize: 11
                            font.letterSpacing: 2.0
                            color: "#9A968F"
                            visible: passwordInput.text.length === 0
                        }
                    }

                    // Recessed SHOW/HIDE micro-switch
                    Rectangle {
                        id: peekBtn
                        anchors.right: parent.right
                        anchors.rightMargin: 12
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.verticalCenterOffset: -1
                        width: peekLabel.implicitWidth + 14
                        height: 24
                        color: peekMouse.containsMouse ? "#DDD9D0" : "#F3F1EC"
                        border.width: 1
                        border.color: peekMouse.containsMouse ? "#9C9890" : "#C9C5BD"

                        Text {
                            id: peekLabel
                            anchors.centerIn: parent
                            text: panel.revealPassword ? "HIDE" : "SHOW"
                            font.family: panel.monoFont
                            font.pixelSize: 9
                            font.bold: true
                            font.letterSpacing: 1.4
                            color: peekMouse.containsMouse ? panel.colorInkDark : panel.colorMuted
                        }

                        MouseArea {
                            id: peekMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                panel.revealPassword = !panel.revealPassword
                                passwordInput.forceActiveFocus()
                            }
                        }
                    }
                }
            }

            // -----------------------------------------------------------------
            // 3D SCULPTED SIGNAL-RED MECHANICAL AUTHENTICATE ACTUATOR
            // Physically depresses 3px into its machined base when pressed!
            // -----------------------------------------------------------------
            Item {
                id: submitContainer
                width: parent.width
                height: 54

                // Fixed 3D deep-crimson + drop-shadow extrusion base
                Canvas {
                    anchors.fill: parent
                    property bool busy: panel.isAuthenticating
                    onWidthChanged: requestPaint()
                    onHeightChanged: requestPaint()
                    onBusyChanged: requestPaint()
                    onPaint: {
                        var ctx = getContext("2d")
                        ctx.reset()
                        var w = width
                        var h = height
                        var c = 11
                        if (w <= 0 || h <= 0) return

                        // Soft cast shadow on white faceplate
                        ctx.beginPath()
                        ctx.moveTo(2, 6)
                        ctx.lineTo(w, 6)
                        ctx.lineTo(w, h - c)
                        ctx.lineTo(w - c, h)
                        ctx.lineTo(2, h)
                        ctx.closePath()
                        ctx.fillStyle = "rgba(0, 0, 0, 0.20)"
                        ctx.fill()

                        // Solid deep-crimson physical wall thickness
                        ctx.beginPath()
                        ctx.moveTo(0, 4)
                        ctx.lineTo(w - 1, 4)
                        ctx.lineTo(w - 1, h - c - 2)
                        ctx.lineTo(w - c - 1, h - 2)
                        ctx.lineTo(0, h - 2)
                        ctx.closePath()
                        ctx.fillStyle = panel.isAuthenticating ? "#050507" : panel.colorAccentShadow.toString()
                        ctx.fill()
                        ctx.strokeStyle = "#08080A"
                        ctx.lineWidth = 1
                        ctx.stroke()
                    }
                }

                // Moving 3D Chamfered Actuator Cap
                Item {
                    id: submitCap
                    anchors.left: parent.left
                    anchors.right: parent.right
                    height: parent.height - 6
                    y: submitMouse.pressed ? 3 : 0
                    Behavior on y { NumberAnimation { duration: 60; easing.type: Easing.OutQuad } }

                    Canvas {
                        id: submitCapCanvas
                        anchors.fill: parent
                        property bool hov: submitMouse.containsMouse
                        property bool prs: submitMouse.pressed
                        property bool busy: panel.isAuthenticating

                        onWidthChanged: requestPaint()
                        onHeightChanged: requestPaint()
                        onHovChanged: requestPaint()
                        onPrsChanged: requestPaint()
                        onBusyChanged: requestPaint()

                        onPaint: {
                            var ctx = getContext("2d")
                            ctx.reset()
                            var w = width
                            var h = height
                            var c = 11
                            if (w <= 0 || h <= 0) return

                            function traceBtn() {
                                ctx.beginPath()
                                ctx.moveTo(0.5, 0.5)
                                ctx.lineTo(w - 1.5, 0.5)
                                ctx.lineTo(w - 1.5, h - c - 0.5)
                                ctx.lineTo(w - c - 1.5, h - 0.5)
                                ctx.lineTo(0.5, h - 0.5)
                                ctx.closePath()
                            }

                            traceBtn()
                            var bg = ctx.createLinearGradient(0, 0, 0, h)
                            if (busy) {
                                bg.addColorStop(0.0, "#1C1C24")
                                bg.addColorStop(1.0, "#0A0A0E")
                            } else if (prs) {
                                bg.addColorStop(0.0, "#B21815")
                                bg.addColorStop(1.0, "#9E1411")
                            } else if (hov) {
                                bg.addColorStop(0.0, "#E32A24")
                                bg.addColorStop(1.0, "#C41C18")
                            } else {
                                bg.addColorStop(0.0, "#DB241F")
                                bg.addColorStop(1.0, "#BC1A16")
                            }
                            ctx.fillStyle = bg
                            ctx.fill()

                            // Top & Left specular bevel catch-light
                            ctx.strokeStyle = busy ? "#444452" : panel.colorAccentHighlight.toString()
                            ctx.lineWidth = 1.5
                            ctx.beginPath()
                            ctx.moveTo(1.5, h - 1.5)
                            ctx.lineTo(1.5, 1.5)
                            ctx.lineTo(w - 2.5, 1.5)
                            ctx.stroke()

                            // Subtle engraved vertical mechanical notch on left side of button
                            ctx.strokeStyle = "rgba(8, 8, 10, 0.55)"
                            ctx.lineWidth = 1.2
                            ctx.beginPath()
                            ctx.moveTo(10.5, 4)
                            ctx.lineTo(10.5, h - 4)
                            ctx.stroke()

                            // Crisp outer outline
                            traceBtn()
                            ctx.strokeStyle = "#08080A"
                            ctx.lineWidth = 1.2
                            ctx.stroke()
                        }
                    }

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 22
                        anchors.rightMargin: 22

                        Text {
                            text: panel.isAuthenticating ? "VERIFYING..." : "AUTHENTICATE"
                            font.family: panel.monoFont
                            font.pixelSize: 13
                            font.bold: true
                            font.letterSpacing: 2.8
                            color: panel.colorInkLight
                            Layout.alignment: Qt.AlignVCenter
                        }

                        Item { Layout.fillWidth: true }

                        Text {
                            text: panel.isAuthenticating ? "//" : "→"
                            font.family: panel.monoFont
                            font.pixelSize: 17
                            font.bold: true
                            color: panel.colorInkLight
                            Layout.alignment: Qt.AlignVCenter
                        }
                    }
                }

                MouseArea {
                    id: submitMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    enabled: !panel.isAuthenticating
                    cursorShape: Qt.PointingHandCursor
                    onClicked: panel.submitRequested(panel.activeUsername(), passwordInput.text)
                }
            }

            // Fixed-height error / status feedback slot
            Item {
                width: parent.width
                height: 22

                Row {
                    visible: panel.errorText.length > 0
                    anchors.verticalCenter: parent.verticalCenter
                    spacing: 8

                    Rectangle {
                        width: 7
                        height: 7
                        anchors.verticalCenter: parent.verticalCenter
                        color: panel.colorAccent
                        border.width: 1
                        border.color: panel.colorInkDark
                    }

                    Text {
                        text: "ERR // " + panel.errorText
                        font.family: panel.monoFont
                        font.pixelSize: 11
                        font.bold: true
                        font.letterSpacing: 1.4
                        color: panel.colorAccent
                    }
                }
            }
        }
    }

    // =========================================================================
    // BOTTOM KEYCAP HINT BAR (Echoes the crisp bordered keycaps in GRUB)
    // =========================================================================
    Item {
        visible: panel.showKeyboardHints
        anchors.left: parent.left
        anchors.leftMargin: 34
        anchors.right: parent.right
        anchors.rightMargin: 46
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 26
        height: 44

        component KeyCapHint: Row {
            property string keyText: ""
            property string actionText: ""
            spacing: 7

            Rectangle {
                height: 22
                width: kLabel.implicitWidth + 12
                color: "#F3F1EC"
                border.width: 1
                border.color: "#B4B0A8"
                anchors.verticalCenter: parent.verticalCenter

                // Subtle bottom keycap lip
                Rectangle {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.bottom: parent.bottom
                    height: 2
                    color: "#D3CFC7"
                }

                Text {
                    id: kLabel
                    anchors.centerIn: parent
                    anchors.verticalCenterOffset: -1
                    text: keyText
                    font.family: panel.monoFont
                    font.pixelSize: 9
                    font.bold: true
                    font.letterSpacing: 1.0
                    color: panel.colorInkDark
                }
            }

            Text {
                text: actionText
                font.family: panel.monoFont
                font.pixelSize: 10
                font.letterSpacing: 1.4
                color: panel.colorMuted
                anchors.verticalCenter: parent.verticalCenter
            }
        }

        RowLayout {
            anchors.fill: parent

            KeyCapHint {
                keyText: "↵"
                actionText: "LOGIN"
                Layout.alignment: Qt.AlignVCenter
            }

            Item { Layout.fillWidth: true }

            KeyCapHint {
                keyText: "ESC"
                actionText: "CLEAR"
                Layout.alignment: Qt.AlignVCenter
            }
        }
    }
}
