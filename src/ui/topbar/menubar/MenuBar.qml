import QtQuick
import QtQuick.Layouts
import QtQuick.Effects
import qs.ui.topbar.menubar.activewindows
import qs.ui.topbar.menubar.globalmenu
import qs.ui.topbar.menubar.workspaces
import qs.services

RowLayout {
    id: menuBarRoot
    spacing: 16
    signal appleClicked()
    property bool appleActive: false

    Image {
        id: appleBtn
        source: Qt.resolvedUrl("../../../assets/icons/arch-logo.svg")
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        Layout.preferredHeight: 17
        Layout.preferredWidth: 17
        Layout.alignment: Qt.AlignVCenter
        opacity: appleActive ? 0.7 : 1.0
        layer.enabled: true
        layer.effect: MultiEffect {
            brightness: 1.0
        }

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: menuBarRoot.appleClicked()
        }
    }

    Workspaces {
        Layout.alignment: Qt.AlignVCenter
        visible: ShellConfig.options.topbar.showWorkspaces
    }

    ActiveWindow {
        Layout.alignment: Qt.AlignVCenter
    }

    GlobalMenuBar {
        Layout.alignment: Qt.AlignVCenter
    }
}
