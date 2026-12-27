import QtQuick

Row {
    id: powerBar
    spacing: 10

    property string monoFont: "Monospace"
    property color colorAccent: "#D51F1C"
    property color colorAccentHighlight: "#F45B3E"
    property color colorAccentShadow: "#7A0E0C"
    property color colorInkLight: "#FCFBFA"
    property color colorMuted: "#72727D"
    property color colorSecondary: "#B4B4BE"

    MachinedSwitch {
        label: "SLEEP"
        visible: typeof sddm !== "undefined" && sddm && sddm.canSuspend
        monoFont: powerBar.monoFont
        colorAccent: powerBar.colorAccent
        colorAccentHighlight: powerBar.colorAccentHighlight
        colorAccentShadow: powerBar.colorAccentShadow
        colorInkLight: powerBar.colorInkLight
        colorMuted: powerBar.colorMuted
        colorSecondary: powerBar.colorSecondary
        onClicked: sddm.suspend()
    }

    MachinedSwitch {
        label: "REBOOT"
        visible: typeof sddm !== "undefined" && sddm && sddm.canReboot
        monoFont: powerBar.monoFont
        colorAccent: powerBar.colorAccent
        colorAccentHighlight: powerBar.colorAccentHighlight
        colorAccentShadow: powerBar.colorAccentShadow
        colorInkLight: powerBar.colorInkLight
        colorMuted: powerBar.colorMuted
        colorSecondary: powerBar.colorSecondary
        onClicked: sddm.reboot()
    }

    MachinedSwitch {
        label: "POWEROFF"
        destructive: true
        visible: typeof sddm !== "undefined" && sddm && sddm.canPowerOff
        monoFont: powerBar.monoFont
        colorAccent: powerBar.colorAccent
        colorAccentHighlight: powerBar.colorAccentHighlight
        colorAccentShadow: powerBar.colorAccentShadow
        colorInkLight: powerBar.colorInkLight
        colorMuted: powerBar.colorMuted
        colorSecondary: powerBar.colorSecondary
        onClicked: sddm.powerOff()
    }
}
