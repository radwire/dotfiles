import QtQuick
import QtQuick.Layouts
import "components"

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: colorBgDark
    focus: true

    // ---- Config Helpers (SDDM supplies theme.conf values as strings) ----
    function cfgStr(key, fallback) {
        if (typeof config !== "undefined" && config && config[key] !== undefined && String(config[key]).trim().length > 0)
            return String(config[key]).trim()
        return fallback
    }

    function cfgBool(key, fallback) {
        if (typeof config !== "undefined" && config && config[key] !== undefined && String(config[key]).trim().length > 0) {
            var v = String(config[key]).trim().toLowerCase()
            return v === "true" || v === "1" || v === "yes" || v === "on"
        }
        return fallback
    }

    function cfgNum(key, fallback) {
        if (typeof config !== "undefined" && config && config[key] !== undefined && String(config[key]).trim().length > 0) {
            var n = Number(config[key])
            if (!isNaN(n) && isFinite(n))
                return n
        }
        return fallback
    }

    function resolveMonoFont() {
        var preferred = cfgStr("FontFamily", "")
        var installed = Qt.fontFamilies()
        if (preferred.length > 0 && installed.indexOf(preferred) !== -1)
            return preferred

        var candidates = [
            "JetBrains Mono",
            "IBM Plex Mono",
            "Iosevka",
            "Iosevka Term",
            "Space Mono",
            "Share Tech Mono",
            "Fira Code",
            "Hack",
            "Cascadia Mono",
            "Source Code Pro",
            "DejaVu Sans Mono",
            "Noto Sans Mono",
            "Liberation Mono"
        ]
        for (var i = 0; i < candidates.length; i++) {
            if (installed.indexOf(candidates[i]) !== -1)
                return candidates[i]
        }
        return "Monospace"
    }

    // ---- Theme Tokens ----
    readonly property string monoFont: resolveMonoFont()
    readonly property color colorBgDark: cfgStr("ColorBgDark", "#040405")
    readonly property color colorBgLight: cfgStr("ColorBgLight", "#FAF9F6")
    readonly property color colorAccent: cfgStr("ColorAccent", "#D51F1C")
    readonly property color colorAccentHighlight: cfgStr("ColorAccentHighlight", "#F45B3E")
    readonly property color colorAccentWarmBevel: cfgStr("ColorAccentWarmBevel", "#E67A28")
    readonly property color colorAccentShadow: cfgStr("ColorAccentShadow", "#7A0E0C")
    readonly property color colorInkDark: cfgStr("ColorInkDark", "#0A0A0D")
    readonly property color colorInkLight: cfgStr("ColorInkLight", "#FCFBFA")

    readonly property color colorDarkPlate: "#0B0B0F"
    readonly property color colorDarkHairline: "#1F1F25"
    readonly property color colorDarkBevel: "#2D2D36"
    readonly property color colorDarkMuted: "#6F6F7A"
    readonly property color colorDarkSecondary: "#B2B2BC"

    readonly property color colorLightSeam: "#D7D4CD"
    readonly property color colorLightRecess: "#EAE7E0"
    readonly property color colorLightBorder: "#C4C0B8"
    readonly property color colorLightMuted: "#6C6963"

    readonly property bool use24Hour: cfgBool("Use24HourClock", true)
    readonly property bool showSeconds: cfgBool("ShowSeconds", true)
    readonly property bool showSchematicFrame: cfgBool("ShowSchematicFrame", true)
    readonly property bool showHostname: cfgBool("ShowHostname", true)
    readonly property bool showKeyboardHints: cfgBool("ShowKeyboardHints", true)

    // Responsive 70 / 30 architecture with sculpted 3D structural rail
    readonly property real panelRatio: Math.max(0.25, Math.min(0.38, cfgNum("AuthPanelRatio", 0.30)))
    readonly property int authPanelWidth: Math.max(380, Math.min(720, Math.round(root.width * panelRatio)))
    readonly property int railCoreWidth: Math.max(58, Math.min(84, Math.round(root.width * 0.038)))
    readonly property int railOverhang: Math.round(railCoreWidth * 0.24)

    // ---- Runtime State ----
    property int selectedSessionIndex: (typeof sessionModel !== "undefined" && sessionModel && sessionModel.lastIndex >= 0)
                                       ? sessionModel.lastIndex : 0
    property string selectedSessionName: "DEFAULT"
    property bool sessionMenuOpen: false
    property bool isAuthenticating: false
    property bool loginFailedState: false
    property bool loginGrantedState: false
    property string statusLabel: "STANDBY"
    property string errorText: ""

    readonly property bool capsLockOn: (typeof keyboard !== "undefined" && keyboard) ? keyboard.capsLock : false
    readonly property string hostLabel: (typeof sddm !== "undefined" && sddm && sddm.hostName)
                                        ? String(sddm.hostName).toUpperCase() : "LOCALHOST"

    property bool uiReady: false

    Component.onCompleted: {
        uiReady = true
        authPanel.focusPassword()
    }

    // Global shortcut fallback: Tab switches session, Ctrl+Tab switches user
    Keys.onTabPressed: function(event) {
        if (event.modifiers & Qt.ControlModifier) {
            authPanel.cycleUser(1)
        } else {
            root.cycleSession(1)
        }
        event.accepted = true
    }

    Keys.onBacktabPressed: function(event) {
        if (event.modifiers & Qt.ControlModifier) {
            authPanel.cycleUser(-1)
        } else {
            root.cycleSession(-1)
        }
        event.accepted = true
    }

    function cycleSession(delta) {
        sessionMenu.cycleSession(delta)
        telemetryCanvas.flashSessionSwitch()
    }

    // ---- SDDM Signals (Qt6 function syntax) ----
    Connections {
        target: sddm
        function onLoginSucceeded() {
            root.isAuthenticating = false
            root.loginFailedState = false
            root.loginGrantedState = true
            root.errorText = ""
            root.statusLabel = "GRANTED"
        }
        function onLoginFailed() {
            root.isAuthenticating = false
            root.loginGrantedState = false
            root.loginFailedState = true
            root.statusLabel = "DENIED"
            root.errorText = "AUTHENTICATION FAILED"
            authPanel.triggerError()
            resetStatusTimer.restart()
        }
        function onInformationMessage(message) {
            if (message && message.length > 0) {
                root.errorText = String(message).toUpperCase()
            }
        }
    }

    Timer {
        id: resetStatusTimer
        interval: 3500
        repeat: false
        onTriggered: {
            if (!root.isAuthenticating && !root.loginGrantedState) {
                root.loginFailedState = false
                root.statusLabel = "STANDBY"
            }
        }
    }

    function attemptLogin(username, password) {
        if (root.isAuthenticating)
            return
        if (!username || username.trim().length === 0) {
            root.loginFailedState = true
            root.errorText = "OPERATOR REQUIRED"
            authPanel.triggerError()
            return
        }
        root.sessionMenuOpen = false
        root.isAuthenticating = true
        root.loginFailedState = false
        root.loginGrantedState = false
        root.errorText = ""
        root.statusLabel = "VERIFYING"
        sddm.login(username.trim(), password, root.selectedSessionIndex)
    }

    // =========================================================================
    // LEFT ~66% : MACHINED DARK TELEMETRY BAY
    // =========================================================================
    TelemetryCanvas {
        id: telemetryCanvas
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: authPanel.left
        anchors.rightMargin: root.railCoreWidth
        z: 1

        monoFont: root.monoFont
        colorBgDark: root.colorBgDark
        colorPlate: root.colorDarkPlate
        colorAccent: root.colorAccent
        colorAccentHighlight: root.colorAccentHighlight
        colorAccentShadow: root.colorAccentShadow
        colorInkLight: root.colorInkLight
        colorHairline: root.colorDarkHairline
        colorBevel: root.colorDarkBevel
        colorMuted: root.colorDarkMuted
        colorSecondary: root.colorDarkSecondary

        use24Hour: root.use24Hour
        showSeconds: root.showSeconds
        showSchematicFrame: root.showSchematicFrame
        showHostname: root.showHostname
        showKeyboardHints: root.showKeyboardHints
        hostLabel: root.hostLabel
        statusLabel: root.statusLabel
        isError: root.loginFailedState
        isVerifying: root.isAuthenticating
        isGranted: root.loginGrantedState

        selectedSessionName: root.selectedSessionName
        sessionMenuOpen: root.sessionMenuOpen
        uiReady: root.uiReady

        onToggleSessionMenu: {
            root.sessionMenuOpen = !root.sessionMenuOpen
            if (!root.sessionMenuOpen)
                authPanel.focusPassword()
        }

        onCanvasClicked: {
            if (root.sessionMenuOpen)
                root.sessionMenuOpen = false
            authPanel.focusPassword()
        }
    }

    // Session dropdown cartridge anchored cleanly below the top-bar ENV switch
    SessionMenu {
        id: sessionMenu
        x: Math.max(44, Math.min(telemetryCanvas.width - width - 38, telemetryCanvas.sessionAnchorX))
        anchors.top: parent.top
        anchors.topMargin: 86
        width: 320
        z: 30

        isOpen: root.sessionMenuOpen
        selectedIndex: root.selectedSessionIndex
        monoFont: root.monoFont
        colorBgDark: root.colorBgDark
        colorPlate: root.colorDarkPlate
        colorAccent: root.colorAccent
        colorAccentHighlight: root.colorAccentHighlight
        colorAccentShadow: root.colorAccentShadow
        colorInkLight: root.colorInkLight
        colorHairline: root.colorDarkHairline
        colorBevel: root.colorDarkBevel
        colorMuted: root.colorDarkMuted

        onSessionSelected: function(idx, name) {
            root.selectedSessionIndex = idx
            root.selectedSessionName = name
            root.sessionMenuOpen = false
            authPanel.focusPassword()
        }

        onInitialSessionResolved: function(idx, name) {
            root.selectedSessionIndex = idx
            root.selectedSessionName = name
        }
    }

    // =========================================================================
    // RIGHT ~30% : MILLED STARK-WHITE AUTHENTICATION FACEPLATE
    // =========================================================================
    AuthPanel {
        id: authPanel
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: parent.right
        width: root.authPanelWidth
        z: 5

        monoFont: root.monoFont
        colorBgLight: root.colorBgLight
        colorRecess: root.colorLightRecess
        colorSeam: root.colorLightSeam
        colorBorder: root.colorLightBorder
        colorMuted: root.colorLightMuted
        colorInkDark: root.colorInkDark
        colorInkLight: root.colorInkLight
        colorAccent: root.colorAccent
        colorAccentHighlight: root.colorAccentHighlight
        colorAccentShadow: root.colorAccentShadow

        capsLockOn: root.capsLockOn
        isAuthenticating: root.isAuthenticating
        loginFailedState: root.loginFailedState
        loginGrantedState: root.loginGrantedState
        errorText: root.errorText
        showKeyboardHints: root.showKeyboardHints
        uiReady: root.uiReady

        onSubmitRequested: function(username, password) {
            root.attemptLogin(username, password)
        }

        onCycleSessionRequested: function(delta) {
            root.cycleSession(delta)
        }

        onEscapePressed: {
            if (root.sessionMenuOpen)
                root.sessionMenuOpen = false
        }
    }

    // =========================================================================
    // CENTER-RIGHT SEAM : 3D SCULPTED SIGNAL-RED STRUCTURAL BULKHEAD
    // Overhangs the dark bay on the left and casts physical shadow onto the white plate
    // =========================================================================
    StructuralRail {
        id: structuralRail
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.right: authPanel.left
        width: root.railCoreWidth + root.railOverhang
        coreWidth: root.railCoreWidth
        overhangWidth: root.railOverhang
        z: 15

        monoFont: root.monoFont
        colorAccent: root.colorAccent
        colorAccentHighlight: root.colorAccentHighlight
        colorAccentWarmBevel: root.colorAccentWarmBevel
        colorAccentShadow: root.colorAccentShadow
        colorInkLight: root.colorInkLight
        isAuthenticating: root.isAuthenticating
        loginFailedState: root.loginFailedState
        loginGrantedState: root.loginGrantedState
        capsLockOn: root.capsLockOn
        selectedUserIndex: authPanel.selectedUserIndex
        userCount: authPanel.userCount
    }
}
