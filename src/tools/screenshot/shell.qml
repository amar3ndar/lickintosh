//@ pragma UseQApplication
// Screenshot and screen recording overlay, started by screenshot.sh.
// Adapted from Serpantinum (https://github.com/ilyamiro/serpantinum), AGPL-3.0:
// this folder keeps that license, see THIRD_PARTY_LICENSES/Serpantinum-AGPL-3.0.md.
// It runs as its own short-lived process: nothing stays in memory between two captures.
import QtQuick
import Quickshell

ShellRoot {
    ScreenshotOverlay {
        id: overlay
        onIsActiveChanged: if (!isActive) quitTimer.start()
        Component.onCompleted: {
            const e = n => Quickshell.env("LS_" + n) || ""
            activate(e("FREEZE"), e("EDIT"), e("AUDIO"), e("GEOM"), e("GEOM_VIDEO"), e("VIDEO"), e("BACKEND"), e("MONITOR"))
        }
    }

    // Leaves time for the capture command, which waits for the overlay to be gone
    Timer { id: quitTimer; interval: 400; onTriggered: Qt.quit() }
}
