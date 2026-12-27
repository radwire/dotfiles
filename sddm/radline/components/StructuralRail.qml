import QtQuick

Item {
    id: rail

    property int coreWidth: 68
    property int overhangWidth: 16
    property string monoFont: "Monospace"

    property color colorAccent: "#D51F1C"
    property color colorAccentHighlight: "#F45B3E"
    property color colorAccentWarmBevel: "#E67A28"
    property color colorAccentShadow: "#7A0E0C"
    property color colorInkLight: "#FCFBFA"

    property bool isAuthenticating: false
    property bool loginFailedState: false
    property bool loginGrantedState: false
    property bool capsLockOn: false
    property int selectedUserIndex: 0
    property int userCount: 1

    // =========================================================================
    // 3D MACHINED BULKHEAD SILHOUETTE, BEVELS, SEAMS & INTERLOCKING POCKETS
    // =========================================================================
    Canvas {
        id: bulkheadCanvas
        anchors.fill: parent
        antialiasing: true

        onWidthChanged: requestPaint()
        onHeightChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            if (w <= 0 || h <= 0) return

            var stepL = 4                      // Leftmost protruding machined flange
            var bodyL = rail.overhangWidth     // Main vertical face edge (~16px)
            var seamR = w - 10                 // Right-side engraved vertical seam

            // Proportional vertical landmarks for stepped industrial silhouette
            var yTopEnd    = Math.round(h * 0.135)
            var yTopChamf  = yTopEnd + 16
            var yTabTop    = Math.round(h * 0.235)
            var yTabBot    = Math.round(h * 0.275)
            var yMidStart  = Math.round(h * 0.355)
            var yMidChamf  = yMidStart + 16
            var yMidEnd    = Math.round(h * 0.625)
            var yMidOut    = yMidEnd + 16
            var yTrapTop   = Math.round(h * 0.755)
            var yTrapIn1   = yTrapTop + 18
            var yTrapIn2   = Math.round(h * 0.855)
            var yTrapBot   = yTrapIn2 + 18

            function traceOuterPath(dx, dy) {
                ctx.beginPath()
                ctx.moveTo(w + dx, 0 + dy)
                ctx.lineTo(stepL + dx, 0 + dy)
                ctx.lineTo(stepL + dx, yTopEnd + dy)
                ctx.lineTo(bodyL + dx, yTopChamf + dy)

                // Small protruding alignment dog-tab
                ctx.lineTo(bodyL + dx, yTabTop + dy)
                ctx.lineTo(bodyL - 6 + dx, yTabTop + 5 + dy)
                ctx.lineTo(bodyL - 6 + dx, yTabBot - 5 + dy)
                ctx.lineTo(bodyL + dx, yTabBot + dy)

                // Center locking shoulder stepping outward
                ctx.lineTo(bodyL + dx, yMidStart + dy)
                ctx.lineTo(stepL + dx, yMidChamf + dy)
                ctx.lineTo(stepL + dx, yMidEnd + dy)
                ctx.lineTo(bodyL + dx, yMidOut + dy)

                // Lower trapezoidal interlocking pocket (recessed inward)
                ctx.lineTo(bodyL + dx, yTrapTop + dy)
                ctx.lineTo(bodyL + 15 + dx, yTrapIn1 + dy)
                ctx.lineTo(bodyL + 15 + dx, yTrapIn2 + dy)
                ctx.lineTo(bodyL + dx, yTrapBot + dy)

                ctx.lineTo(bodyL + dx, h + dy)
                ctx.lineTo(w + dx, h + dy)
                ctx.closePath()
            }

            // -----------------------------------------------------------------
            // 1. 3D EXTRUDED THICKNESS WALL (left/down physical depth edge)
            // -----------------------------------------------------------------
            traceOuterPath(-3, 2)
            ctx.fillStyle = "#000000"
            ctx.fill()

            traceOuterPath(-2, 1)
            ctx.fillStyle = rail.colorAccentShadow.toString()
            ctx.fill()

            // -----------------------------------------------------------------
            // 2. MAIN ANODIZED RED BODY WITH DIRECTIONAL STUDIO SHADING
            // -----------------------------------------------------------------
            traceOuterPath(0, 0)
            var bodyGrad = ctx.createLinearGradient(stepL, 0, w, 0)
            bodyGrad.addColorStop(0.0, "#DE2621")
            bodyGrad.addColorStop(0.28, rail.colorAccent.toString())
            bodyGrad.addColorStop(0.82, "#BE1C18")
            bodyGrad.addColorStop(1.0, "#9E1411")
            ctx.fillStyle = bodyGrad
            ctx.fill()

            // Clip subtle internal details to body
            ctx.save()
            traceOuterPath(0, 0)
            ctx.clip()

            // Subtle vertical anodized specular sheen strip near left machined ridge
            var sheenGrad = ctx.createLinearGradient(bodyL, 0, bodyL + 14, 0)
            sheenGrad.addColorStop(0.0, "rgba(255, 160, 140, 0.16)")
            sheenGrad.addColorStop(1.0, "rgba(255, 160, 140, 0.0)")
            ctx.fillStyle = sheenGrad
            ctx.fillRect(bodyL, 0, 14, h)

            // Recessed horizontal machined lock notch cutting across upper shoulder
            ctx.fillStyle = "#08080A"
            ctx.fillRect(stepL, yTopEnd - 10, 20, 7)
            ctx.fillStyle = rail.colorAccentShadow.toString()
            ctx.fillRect(stepL, yTopEnd - 3, 20, 2)

            // Recessed dark alignment bar below center locking shoulder
            ctx.fillStyle = "#08080A"
            ctx.fillRect(stepL, yMidEnd - 8, 18, 6)

            // -----------------------------------------------------------------
            // 3. SPECULAR BEVEL HIGHLIGHTS (Catches light along milled 45° edges)
            // -----------------------------------------------------------------
            ctx.strokeStyle = rail.colorAccentHighlight.toString()
            ctx.lineWidth = 1.5
            ctx.beginPath()
            // Top protruding flange left rim
            ctx.moveTo(stepL + 1, 0)
            ctx.lineTo(stepL + 1, yTopEnd)
            // Dog-tab upper chamfer catch-light
            ctx.moveTo(bodyL, yTabTop)
            ctx.lineTo(bodyL - 5, yTabTop + 5)
            ctx.lineTo(bodyL - 5, yTabBot - 5)
            // Center locking shoulder upper bevel & front rim
            ctx.moveTo(bodyL + 1, yMidStart + 1)
            ctx.lineTo(stepL + 1, yMidChamf)
            ctx.lineTo(stepL + 1, yMidEnd)
            // Lower base rim
            ctx.moveTo(bodyL + 1, yTrapBot + 1)
            ctx.lineTo(bodyL + 1, h)
            ctx.stroke()

            // Warm anodized machined bevel highlight inside the trapezoidal pocket
            // (directly echoes the signature chamfer bevel glint in the GRUB rail)
            ctx.strokeStyle = rail.colorAccentWarmBevel.toString()
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(bodyL + 2, yTrapTop + 1)
            ctx.lineTo(bodyL + 17, yTrapIn1 + 1)
            ctx.lineTo(bodyL + 17, yTrapIn2 - 1)
            ctx.lineTo(bodyL + 2, yTrapBot - 1)
            ctx.stroke()

            // Downward-facing dark bevels (shadow faces)
            ctx.strokeStyle = rail.colorAccentShadow.toString()
            ctx.lineWidth = 2.0
            ctx.beginPath()
            ctx.moveTo(stepL + 1, yTopEnd + 1)
            ctx.lineTo(bodyL + 1, yTopChamf + 1)
            ctx.moveTo(stepL + 1, yMidEnd + 1)
            ctx.lineTo(bodyL + 1, yMidOut + 1)
            ctx.stroke()

            // -----------------------------------------------------------------
            // 4. ENGRAVED DOUBLE-WALLED BLACK PANEL SEAM CHANNELS (#0A0A0C)
            // -----------------------------------------------------------------
            ctx.strokeStyle = "#09090B"
            ctx.lineWidth = 1.6

            // Left inner stepped contour seam (offset ~8px inside silhouette)
            ctx.beginPath()
            ctx.moveTo(stepL + 8, 0)
            ctx.lineTo(stepL + 8, yTopEnd - 2)
            ctx.lineTo(bodyL + 7, yTopChamf + 2)
            ctx.lineTo(bodyL + 7, yMidStart - 2)
            ctx.lineTo(stepL + 8, yMidChamf + 2)
            ctx.lineTo(stepL + 8, yMidEnd - 2)
            ctx.lineTo(bodyL + 7, yMidOut + 2)
            ctx.lineTo(bodyL + 7, yTrapTop - 4)
            ctx.lineTo(bodyL + 21, yTrapIn1 - 1)
            ctx.lineTo(bodyL + 21, yTrapIn2 + 1)
            ctx.lineTo(bodyL + 7, yTrapBot + 4)
            ctx.lineTo(bodyL + 7, h)
            ctx.stroke()

            // Tiny crisp red highlight hugging the right edge of the engraved groove
            ctx.strokeStyle = "rgba(255, 110, 88, 0.35)"
            ctx.lineWidth = 1.0
            ctx.beginPath()
            ctx.moveTo(seamR + 1.5, 0)
            ctx.lineTo(seamR + 1.5, h)
            ctx.stroke()

            // Right-side continuous vertical sheet-metal panel seam + perpendicular ticks
            ctx.strokeStyle = "#09090B"
            ctx.lineWidth = 1.6
            ctx.beginPath()
            ctx.moveTo(seamR, 0)
            ctx.lineTo(seamR, h)
            // Perpendicular alignment ticks intersecting right seam
            ctx.moveTo(seamR, Math.round(h * 0.19))
            ctx.lineTo(seamR - 9, Math.round(h * 0.19))
            ctx.moveTo(seamR, Math.round(h * 0.50))
            ctx.lineTo(seamR - 10, Math.round(h * 0.50))
            ctx.moveTo(seamR, Math.round(h * 0.72))
            ctx.lineTo(seamR - 8, Math.round(h * 0.72))
            ctx.stroke()

            // -----------------------------------------------------------------
            // 5. CNC-MILLED DIAGONAL GRIP POCKET (Lower Chassis Section)
            // -----------------------------------------------------------------
            var gx = bodyL + 11
            var gw = Math.max(18, seamR - gx - 7)
            var gy = Math.round(h * 0.895)
            var gh = Math.min(64, Math.max(36, Math.round(h * 0.062)))
            if (gy + gh < h - 14 && gw >= 16) {
                // Recessed dark cavity
                ctx.fillStyle = "#0A0A0C"
                ctx.fillRect(gx, gy, gw, gh)

                // Draw crisp parallel 45-degree milled red ribs inside pocket
                ctx.save()
                ctx.beginPath()
                ctx.rect(gx + 1, gy + 1, gw - 2, gh - 2)
                ctx.clip()

                ctx.strokeStyle = "#C81E1A"
                ctx.lineWidth = 3.2
                for (var s = -gh; s < gw + gh; s += 7) {
                    ctx.beginPath()
                    ctx.moveTo(gx + s, gy + gh)
                    ctx.lineTo(gx + s + gh, gy)
                    ctx.stroke()
                }
                // Subtle top catch-light on each milled rib
                ctx.strokeStyle = "rgba(255, 115, 92, 0.32)"
                ctx.lineWidth = 1.0
                for (var s2 = -gh; s2 < gw + gh; s2 += 7) {
                    ctx.beginPath()
                    ctx.moveTo(gx + s2 - 1, gy + gh)
                    ctx.lineTo(gx + s2 + gh - 1, gy)
                    ctx.stroke()
                }
                ctx.restore()

                // Recessed bevel frame around milled pocket
                ctx.strokeStyle = "#050507"
                ctx.lineWidth = 1.5
                ctx.strokeRect(gx + 0.5, gy + 0.5, gw - 1, gh - 1)
                ctx.strokeStyle = "rgba(255, 110, 88, 0.4)"
                ctx.lineWidth = 1
                ctx.beginPath()
                ctx.moveTo(gx, gy + gh + 1)
                ctx.lineTo(gx + gw, gy + gh + 1)
                ctx.stroke()
            }

            ctx.restore() // end body clip

            // -----------------------------------------------------------------
            // 6. INNER FLOATING LOCK LUG INSIDE TRAPEZOIDAL POCKET
            // -----------------------------------------------------------------
            var lugX = bodyL - 1
            var lugTop = yTrapIn1 + 6
            var lugBot = yTrapIn2 - 6
            if (lugBot - lugTop > 18) {
                // Dark shadow behind lug
                ctx.fillStyle = "#050507"
                ctx.beginPath()
                ctx.moveTo(lugX, lugTop - 2)
                ctx.lineTo(lugX + 11, lugTop + 5)
                ctx.lineTo(lugX + 11, lugBot - 5)
                ctx.lineTo(lugX, lugBot + 2)
                ctx.closePath()
                ctx.fill()

                // Raised red locking lug
                ctx.fillStyle = "#B81B17"
                ctx.beginPath()
                ctx.moveTo(lugX + 1, lugTop)
                ctx.lineTo(lugX + 10, lugTop + 6)
                ctx.lineTo(lugX + 10, lugBot - 6)
                ctx.lineTo(lugX + 1, lugBot)
                ctx.closePath()
                ctx.fill()

                // Crisp top bevel glint on lug
                ctx.strokeStyle = rail.colorAccentHighlight.toString()
                ctx.lineWidth = 1.2
                ctx.beginPath()
                ctx.moveTo(lugX + 1, lugTop)
                ctx.lineTo(lugX + 10, lugTop + 6)
                ctx.stroke()
            }

            // -----------------------------------------------------------------
            // 7. OUTER BLACK OUTLINE & HARD RIGHT SEAM LINE
            // -----------------------------------------------------------------
            traceOuterPath(0, 0)
            ctx.strokeStyle = "#08080A"
            ctx.lineWidth = 1.5
            ctx.stroke()

            // Crisp dark mechanical joint meeting the white AuthPanel
            ctx.fillStyle = "#09090B"
            ctx.fillRect(w - 2, 0, 2, h)
        }
    }

    // =========================================================================
    // TOP RECESSED LOUVER BADGE (Crisp //// industrial mark)
    // =========================================================================
    Canvas {
        id: topSlashBadge
        anchors.top: parent.top
        anchors.topMargin: 36
        anchors.left: parent.left
        anchors.leftMargin: rail.overhangWidth + 10
        width: Math.max(28, rail.coreWidth - 28)
        height: 18
        onWidthChanged: requestPaint()

        onPaint: {
            var ctx = getContext("2d")
            ctx.reset()
            var w = width
            var h = height
            if (w <= 0 || h <= 0) return

            // Recessed dark slot
            ctx.fillStyle = "#0B0B0D"
            ctx.fillRect(0, 0, w, h)

            // Crisp stark-white diagonal bars inside
            ctx.save()
            ctx.beginPath()
            ctx.rect(2, 2, w - 4, h - 4)
            ctx.clip()
            ctx.fillStyle = rail.colorInkLight.toString()
            for (var x = -6; x < w + 8; x += 8) {
                ctx.beginPath()
                ctx.moveTo(x + 4, 2)
                ctx.lineTo(x + 8, 2)
                ctx.lineTo(x + 4, h - 2)
                ctx.lineTo(x, h - 2)
                ctx.closePath()
                ctx.fill()
            }
            ctx.restore()
        }
    }

    // =========================================================================
    // UPPER STENCIL: LOCK STATUS + TRIANGLE MARKER
    // =========================================================================
    Column {
        anchors.top: parent.top
        anchors.topMargin: Math.round(parent.height * 0.175)
        anchors.left: parent.left
        anchors.leftMargin: rail.overhangWidth + 10
        spacing: 4

        Text {
            text: rail.loginGrantedState ? "OPEN" : (rail.loginFailedState ? "DENY" : "LOCK")
            font.family: rail.monoFont
            font.pixelSize: 10
            font.bold: true
            font.letterSpacing: 1.4
            color: rail.colorInkLight
        }

        // Crisp geometric downward pointer
        Canvas {
            width: 10
            height: 7
            onPaint: {
                var ctx = getContext("2d")
                ctx.reset()
                ctx.fillStyle = rail.colorInkLight.toString()
                ctx.beginPath()
                ctx.moveTo(0, 0)
                ctx.lineTo(10, 0)
                ctx.lineTo(5, 7)
                ctx.closePath()
                ctx.fill()
            }
        }
    }

    // =========================================================================
    // CENTER INTERACTIVE MECHANICAL LATCH & ACTIVE OPERATOR INDEX
    // Physically shifts inside its milled housing during authentication!
    // =========================================================================
    Item {
        id: centerLatchHousing
        anchors.left: parent.left
        anchors.leftMargin: 15
        anchors.verticalCenter: parent.verticalCenter
        anchors.verticalCenterOffset: -6
        width: Math.max(36, rail.coreWidth - 12)
        height: 120

        // Recessed machined track slot
        Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 12
            color: "#09090B"
            border.width: 1
            border.color: "#040406"

            // Subtle inner bottom rim glint
            Rectangle {
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                height: 1
                color: rail.colorAccentHighlight
                opacity: 0.45
            }

            // Sliding physical plunger inside the channel
            Rectangle {
                id: plunger
                anchors.horizontalCenter: parent.horizontalCenter
                width: 6
                height: 38
                y: rail.loginGrantedState ? 74 : (rail.isAuthenticating ? 41 : 8)
                color: rail.loginGrantedState
                       ? rail.colorInkLight
                       : (rail.loginFailedState ? "#FF5733" : (rail.capsLockOn ? rail.colorInkLight : "#C8201B"))
                border.width: 1
                border.color: rail.loginGrantedState ? "#FFFFFF" : rail.colorAccentHighlight

                Behavior on y { NumberAnimation { duration: 260; easing.type: Easing.OutExpo } }
                Behavior on color { ColorAnimation { duration: 150 } }
            }
        }

        // Active Operator Number Readout (01, 02, 03...)
        Column {
            anchors.left: parent.left
            anchors.leftMargin: 18
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            Text {
                text: "OP"
                font.family: rail.monoFont
                font.pixelSize: 9
                font.letterSpacing: 1.4
                color: "#FFD4CE"
                opacity: 0.85
            }

            Text {
                text: ((rail.selectedUserIndex + 1 < 10 ? "0" : "") + (rail.selectedUserIndex + 1))
                font.family: rail.monoFont
                font.pixelSize: 15
                font.bold: true
                font.letterSpacing: 1.0
                color: rail.colorInkLight
            }

            Rectangle {
                width: 16
                height: 2
                color: rail.colorInkLight
                opacity: 0.75
            }
        }
    }

    // =========================================================================
    // LOWER STENCIL: AUTH.RAIL / AR-01 (Echoes SERV.RAIL SR-01 craftsmanship)
    // =========================================================================
    Column {
        anchors.top: parent.top
        anchors.topMargin: Math.round(parent.height * 0.67)
        anchors.left: parent.left
        anchors.leftMargin: rail.overhangWidth + 7
        width: Math.max(24, rail.coreWidth - 19)
        spacing: 3

        Text {
            width: parent.width
            text: "AUTH.R"
            font.family: rail.monoFont
            font.pixelSize: Math.max(8, Math.min(10, Math.round(rail.coreWidth * 0.13)))
            font.bold: true
            font.letterSpacing: 0.6
            color: rail.colorInkLight
            opacity: 0.92
            elide: Text.ElideRight
        }

        Text {
            width: parent.width
            text: "AR-01"
            font.family: rail.monoFont
            font.pixelSize: Math.max(8, Math.min(10, Math.round(rail.coreWidth * 0.13)))
            font.letterSpacing: 0.8
            color: "#FFD2CC"
            opacity: 0.85
            elide: Text.ElideRight
        }
    }
}
