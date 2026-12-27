import QtQuick

Rectangle {
    id: root
    width: 1920; height: 1080; color: "black"
    property int userIndex: Math.max(0, userModel.lastIndex)
    property int sessionIndex: Math.max(0, sessionModel.lastIndex)
    property string gate: "idle"   // idle, wait, locked, open
    readonly property color aqua: "#64f0e4"
    readonly property color dim: "#aab8b6"

    FontLoader { id: medium; source: "orbitron-500.ttf" }
    FontLoader { id: bold; source: "orbitron-700.ttf" }

    // invisible lists that expose the selected user and session names
    ListView { id: users; width: 1; height: 1; opacity: 0; model: userModel; currentIndex: root.userIndex
        delegate: Item { property string label: model.name } }
    ListView { id: sessions; width: 1; height: 1; opacity: 0; model: sessionModel; currentIndex: root.sessionIndex
        delegate: Item { property string label: model.name } }
    readonly property string userName: users.currentItem ? users.currentItem.label : userModel.lastUser

    function login() {
        if (gate === "wait" || gate === "open") return
        gate = "wait"
        sddm.login(userName, password.text, sessionIndex)
    }
    Connections {
        target: sddm
        function onLoginFailed() { root.gate = "locked"; password.text = ""; shake.start() }
        function onLoginSucceeded() { root.gate = "open"; fade.start() }
    }

    component Label: Text {
        color: root.dim; font.family: medium.name; font.pixelSize: 18; font.letterSpacing: 3
    }
    component Button: Label {
        signal pressed()
        color: area.containsMouse ? root.aqua : root.dim
        MouseArea { id: area; anchors.fill: parent; anchors.margins: -12; hoverEnabled: true
            cursorShape: Qt.PointingHandCursor; onClicked: parent.pressed() }
    }

    Item {
        id: stage
        width: 1920; height: 1080; anchors.centerIn: parent
        scale: Math.max(root.width / 1920, root.height / 1080)

        Image { anchors.fill: parent; source: "background.png" }

        // drifting dust
        Repeater {
            model: 40
            Rectangle {
                id: dust
                property real startX: Math.random() * 1920
                property real startY: Math.random() * 900 + 100
                property int life: 9000 + Math.random() * 9000
                width: 2 + Math.random() * 2; height: width; radius: width / 2
                color: "#e8fff8"
                NumberAnimation on x { from: dust.startX; to: dust.startX + 90; duration: dust.life; loops: Animation.Infinite }
                NumberAnimation on y { from: dust.startY; to: dust.startY - 120; duration: dust.life; loops: Animation.Infinite }
                SequentialAnimation on opacity {
                    loops: Animation.Infinite
                    NumberAnimation { from: 0; to: 0.35; duration: dust.life / 2 }
                    NumberAnimation { to: 0; duration: dust.life / 2 }
                }
            }
        }

        // clock
        property date now: new Date()
        Timer { interval: 1000; running: true; repeat: true; onTriggered: stage.now = new Date() }
        Text { x: 66; y: 112; text: Qt.formatTime(stage.now, "HH:mm"); color: "#f4f8f8"
            font.family: bold.name; font.weight: Font.Bold; font.pixelSize: 140; font.letterSpacing: 4 }
        Rectangle { x: 74; y: 307; width: 40; height: 3; color: root.aqua }
        Label { x: 130; y: 295; color: "#f4f8f8"; font.pixelSize: 22; font.letterSpacing: 6
            text: stage.now.toLocaleDateString(Qt.locale("en_US"), "dddd / MMMM d").toUpperCase() }

        // login
        Item {
            id: form
            x: 1520; y: 805; width: 340; height: 150
            Button {
                anchors.right: parent.right
                text: root.userName.toUpperCase()
                font.family: bold.name; font.weight: Font.Bold; font.pixelSize: 28; font.letterSpacing: 5
                onPressed: if (users.count > 1) root.userIndex = (root.userIndex + 1) % users.count
            }
            TextInput {
                id: password
                y: 62; width: parent.width; height: 40; clip: true; focus: true
                echoMode: TextInput.Password; passwordCharacter: "•"
                color: root.aqua; font.pixelSize: 30; font.letterSpacing: 8
                onTextEdited: root.gate = "idle"
                onAccepted: root.login()
            }
            Rectangle { y: 108; width: parent.width; height: 2; color: root.gate === "locked" ? "#ff6b6b" : root.aqua }
            Label {
                y: 124; anchors.right: parent.right
                color: root.gate === "locked" ? "#ff6b6b" : root.aqua
                text: root.gate === "locked" ? "GATE LOCKED" : root.gate === "open" ? "GATES OPENING" : ""
            }
            SequentialAnimation {
                id: shake
                NumberAnimation { target: form; property: "x"; to: 1500; duration: 60 }
                NumberAnimation { target: form; property: "x"; to: 1535; duration: 60 }
                NumberAnimation { target: form; property: "x"; to: 1520; duration: 60 }
            }
        }

        // session and power
        Button { x: 60; y: 1018
            text: sessions.currentItem ? sessions.currentItem.label.toUpperCase() : ""
            onPressed: root.sessionIndex = (root.sessionIndex + 1) % sessions.count }
        Row {
            anchors.right: parent.right; anchors.rightMargin: 60; y: 1018; spacing: 40
            Button { text: "RESTART"; visible: sddm.canReboot; onPressed: sddm.reboot() }
            Button { text: "SHUT DOWN"; visible: sddm.canPowerOff; onPressed: sddm.powerOff() }
        }

        Rectangle { id: curtain; anchors.fill: parent; color: "black"; opacity: 0
            NumberAnimation on opacity { id: fade; running: false; from: 0; to: 1; duration: 900 } }
    }
    Component.onCompleted: password.forceActiveFocus()
}
