import QtQuick
import Quickshell.Hyprland
import qs.services

Row {
    id: root
    spacing: 2

    readonly property int activeId: Hyprland.focusedWorkspace ? Hyprland.focusedWorkspace.id : 1
    // Special workspaces have negative ids: they never match a button.
    readonly property var usedIds: Hyprland.workspaces.values.map(w => w.id)
    // At least 4 desktops, more when higher ones are in use (Super+1..0 reaches 10).
    readonly property int count: Math.min(10, Math.max(4, activeId, ...usedIds))

    function go(id) {
        if (id >= 1 && id <= count && id !== activeId)
            Hyprland.dispatch('hl.dsp.focus({ workspace = "' + id + '" })')
    }

    Repeater {
        model: root.count

        Rectangle {
            id: button
            required property int index
            readonly property int desktopId: index + 1
            readonly property bool active: desktopId === root.activeId
            readonly property bool used: root.usedIds.indexOf(desktopId) !== -1

            width: active ? 28 : 20
            height: 18
            radius: height / 2
            color: active ? "#FFFFFF" : Qt.rgba(1, 1, 1, mouse.containsMouse ? 0.22 : 0)
            Behavior on width { NumberAnimation { duration: ShellMotion.effects(); easing.type: Easing.BezierSpline; easing.bezierCurve: ShellMotion.effectsCurve } }

            Text {
                anchors.centerIn: parent
                text: button.desktopId
                color: button.active ? "#1A1A1A" : "#FFFFFF"
                opacity: button.active || button.used ? 1 : 0.5
                font.family: "SF Pro Text"
                font.pixelSize: 12
                font.weight: Font.Bold
                renderType: Text.NativeRendering
            }

            MouseArea {
                id: mouse
                // Full bar height, so the button is easy to hit
                anchors.fill: parent
                anchors.topMargin: -7
                anchors.bottomMargin: -7
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.go(button.desktopId)

                property real wheelSum: 0
                onWheel: (wheel) => {
                    // One desktop per wheel notch; touchpads send many small steps
                    wheelSum += wheel.angleDelta.y
                    if (Math.abs(wheelSum) < 120) return
                    root.go(root.activeId + (wheelSum > 0 ? -1 : 1))
                    wheelSum = 0
                }
            }
        }
    }
}
