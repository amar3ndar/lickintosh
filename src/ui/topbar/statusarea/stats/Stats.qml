import QtQuick
import qs.services

Row {
    id: root
    spacing: 14

    function speed(bps) {
        if (bps >= 1e6) return (bps / 1e6).toFixed(bps >= 1e8 ? 0 : 1) + " MB/s"
        return Math.round(bps / 1e3) + " KB/s"
    }

    component Label: Text {
        color: "#FFFFFF"
        font.family: "SF Pro Text"
        font.features: ({ "tnum": 1 })
        renderType: Text.NativeRendering
    }

    component Stat: Item {
        id: stat
        property string label
        property string value
        // Fixed width so the bar does not shift as the numbers change.
        width: Math.max(32, _col.implicitWidth)
        height: _col.implicitHeight
        anchors.verticalCenter: parent.verticalCenter

        Column {
            id: _col
            spacing: -3
            Label { text: stat.label; font.pixelSize: 9; font.weight: Font.DemiBold }
            Label { text: stat.value; font.pixelSize: 14; font.weight: Font.Bold }
        }
    }

    component Speed: Row {
        id: speed
        property color dot
        property real bps
        spacing: 6
        Rectangle { width: 6; height: 6; radius: 3; color: speed.dot; anchors.verticalCenter: parent.verticalCenter }
        Label {
            width: 58
            horizontalAlignment: Text.AlignRight
            text: root.speed(speed.bps)
            font.pixelSize: 11
            font.weight: Font.DemiBold
        }
    }

    Stat {
        label: "Sensor"
        value: ResourcesState.batteryWatts > 0 ? Math.round(ResourcesState.batteryWatts) + "W" : "AC"
    }
    Stat {
        visible: ResourcesState.gpuAvailable
        label: "GPU"
        value: Math.round(ResourcesState.gpuPercent) + "%"
    }
    Stat { label: "CPU"; value: Math.round(ResourcesState.cpuPercent) + "%" }
    Stat { label: "RAM"; value: Math.round(ResourcesState.memoryPercent) + "%" }

    Column {
        anchors.verticalCenter: parent.verticalCenter
        spacing: -1
        Speed { dot: "#FF453A"; bps: ResourcesState.netUpBps }
        Speed { dot: "#0A84FF"; bps: ResourcesState.netDownBps }
    }
}
