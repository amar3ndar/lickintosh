import QtQuick
import QtQuick.Layouts
import Quickshell.Services.UPower
import qs.services

RowLayout {
    id: root
    spacing: 4
    visible: ShellConfig.options.topbar.batteryVisible

    signal toggleBattery(int xPos)


    readonly property bool onBattery:     UPower.onBattery
    readonly property real batPercentage: UPower.displayDevice.isLaptopBattery ? UPower.displayDevice.percentage : 1
    readonly property bool charging:      onBattery ? (UPower.displayDevice.state === 1) : true
    readonly property bool low: !charging && batPercentage <= 0.2

    Item {
        id: _batBtn
        implicitWidth:  31
        implicitHeight: 16
        Layout.alignment: Qt.AlignVCenter
        visible: ShellConfig.options.topbar.batteryIconVisible

        Rectangle {
            id: _pill
            width: 28
            height: 15
            radius: 4.5
            color: Qt.rgba(1, 1, 1, 0.5)
            anchors.verticalCenter: parent.verticalCenter

            Item {
                width: parent.width * root.batPercentage
                height: parent.height
                clip: true
                Rectangle {
                    width: _pill.width
                    height: _pill.height
                    radius: _pill.radius
                    color: root.low ? "#FF453A" : "#FFFFFF"
                }
            }

            Row {
                anchors.centerIn: parent
                spacing: 0
                Text {
                    visible: ShellConfig.options.topbar.batteryTextVisible
                    text: Math.round(root.batPercentage * 100)
                    color: "#1C1C1E"
                    font.family: "SF Pro Text"
                    font.pixelSize: root.charging && text.length > 2 ? 9 : 11
                    font.weight: Font.Bold
                    renderType: Text.NativeRendering
                }
                Text {
                    visible: root.charging
                    text: "\u26A1\uFE0E"
                    color: "#1C1C1E"
                    font.pixelSize: 9
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }

        Rectangle {
            anchors.left: _pill.right
            anchors.leftMargin: 1
            anchors.verticalCenter: _pill.verticalCenter
            width: 2
            height: 5
            radius: 1
            color: Qt.rgba(1, 1, 1, 0.5)
        }

        MouseArea {
            anchors.fill:    parent
            anchors.margins: -4
            cursorShape:     Qt.PointingHandCursor
            onClicked:       root.toggleBattery(_batBtn.mapToItem(null, _batBtn.width / 2, 0).x)
        }
    }

    Text {
        id: _pctText
        text:           Math.round(root.batPercentage * 100) + "%"
        color:          "#FFFFFF"
        font.family:    "SF Pro Text"
        font.pixelSize: 13
        renderType:     Text.NativeRendering
        Layout.alignment: Qt.AlignVCenter
        visible: ShellConfig.options.topbar.batteryTextVisible && !ShellConfig.options.topbar.batteryIconVisible
    }
}
