import QtQuick

Item {
    id: menu

    property bool isOpen: false
    property int selectedIndex: 0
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

    signal sessionSelected(int idx, string name)
    signal initialSessionResolved(int idx, string name)

    function cycleSession(delta) {
        var count = sessionRepeater.count
        if (count <= 0)
            return
        var nextIdx = ((menu.selectedIndex + delta) % count + count) % count
        var item = sessionRepeater.itemAt(nextIdx)
        var nextName = (item && item.sessName) ? item.sessName : ("SESSION " + (nextIdx + 1))
        menu.sessionSelected(nextIdx, nextName)
    }

    visible: opacity > 0.01
    opacity: isOpen ? 1.0 : 0.0
    Behavior on opacity { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

    height: Math.min(340, headerStrip.height + sessionCol.implicitHeight + 22)

    // Physical extruded drop-shadow shell
    Rectangle {
        anchors.fill: parent
        anchors.leftMargin: 4
        anchors.topMargin: 4
        color: "#000000"
        opacity: 0.72
    }

    // Main Machined Cartridge Body
    Rectangle {
        id: cardBody
        anchors.fill: parent
        anchors.rightMargin: 4
        anchors.bottomMargin: 4
        color: "#0A0A0E"
        border.width: 1
        border.color: menu.colorBevel
        clip: true

        // 3D Beveled Signal-Red Top Cap
        Rectangle {
            anchors.top: parent.top
            anchors.left: parent.left
            anchors.right: parent.right
            height: 4
            color: menu.colorAccent

            Rectangle {
                anchors.top: parent.top
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: menu.colorAccentHighlight
            }
        }

        Item {
            id: headerStrip
            anchors.top: parent.top
            anchors.topMargin: 4
            anchors.left: parent.left
            anchors.right: parent.right
            height: 34

            Text {
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: "ENV // SELECT TARGET"
                font.family: menu.monoFont
                font.pixelSize: 10
                font.bold: true
                font.letterSpacing: 1.8
                color: menu.colorMuted
            }

            Rectangle {
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                anchors.right: parent.right
                height: 1
                color: menu.colorHairline
            }
        }

        Flickable {
            anchors.top: headerStrip.bottom
            anchors.topMargin: 6
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 6
            anchors.left: parent.left
            anchors.right: parent.right
            contentHeight: sessionCol.implicitHeight
            clip: true

            Column {
                id: sessionCol
                width: parent.width
                spacing: 3

                Repeater {
                    id: sessionRepeater
                    model: sessionModel

                    delegate: Rectangle {
                        id: sessRow
                        width: sessionCol.width
                        height: 38
                        readonly property string sessName: (model.name !== undefined && model.name !== null)
                                                           ? String(model.name) : ("SESSION " + (index + 1))
                        readonly property bool isSelected: index === menu.selectedIndex

                        color: isSelected
                               ? "#16161D"
                               : (rowMouse.containsMouse ? "#111117" : "transparent")

                        Component.onCompleted: {
                            if (index === menu.selectedIndex || (menu.selectedIndex < 0 && index === 0)) {
                                menu.initialSessionResolved(index, sessName)
                            }
                        }

                        // 3D beveled red lock tab on selected session
                        Rectangle {
                            visible: sessRow.isSelected
                            anchors.left: parent.left
                            anchors.top: parent.top
                            anchors.bottom: parent.bottom
                            width: 5
                            color: menu.colorAccent

                            Rectangle {
                                anchors.top: parent.top
                                anchors.left: parent.left
                                anchors.right: parent.right
                                height: 1
                                color: menu.colorAccentHighlight
                            }
                        }

                        Row {
                            anchors.left: parent.left
                            anchors.leftMargin: 16
                            anchors.right: parent.right
                            anchors.rightMargin: 14
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 12

                            Text {
                                text: (index + 1 < 10 ? "0" : "") + (index + 1)
                                font.family: menu.monoFont
                                font.pixelSize: 11
                                font.bold: true
                                color: sessRow.isSelected ? menu.colorAccent : menu.colorMuted
                            }

                            Text {
                                text: sessRow.sessName.toUpperCase()
                                font.family: menu.monoFont
                                font.pixelSize: 12
                                font.bold: sessRow.isSelected
                                font.letterSpacing: 1.3
                                color: sessRow.isSelected ? menu.colorInkLight : "#B8B8C4"
                                elide: Text.ElideRight
                                width: parent.width - 38
                            }
                        }

                        MouseArea {
                            id: rowMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: menu.sessionSelected(index, sessRow.sessName)
                        }
                    }
                }
            }
        }
    }
}
