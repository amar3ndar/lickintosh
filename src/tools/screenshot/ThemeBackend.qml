pragma Singleton
import QtQuick
import Quickshell

Singleton {
    readonly property string fontFamily: "SF Pro Display"
    readonly property string iconFont: icons.name
    readonly property int borderRadius: 14

    readonly property color base: "#0e0e13"
    readonly property color crust: "#131318"
    readonly property color surface0: "#201f25"
    readonly property color surface1: "#2a292f"
    readonly property color surface2: "#35343a"
    readonly property color text: "#e5e1e9"
    readonly property color subtext0: "#c8c5d0"
    readonly property color blue: "#c4c0ff"
    readonly property color mauve: "#c4c0ff"
    readonly property color green: "#30d158"
    readonly property color red: "#ff6961"

    FontLoader { id: icons; source: Qt.resolvedUrl("icons.ttf") }
}
