pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

// Screen recording started by tools/screenshot/screenshot.sh. The script calls
// "qs ipc call recording refresh" when it starts or stops one: no polling when idle.
Singleton {
    id: root

    readonly property bool isRecording: startEpoch > 0
    readonly property string elapsed: Math.floor(seconds / 60) + ":" + String(seconds % 60).padStart(2, "0")
    property int startEpoch: 0
    property int seconds: 0

    readonly property string _script: Quickshell.shellPath("tools/screenshot/screenshot.sh")

    function screenshot(...options) { Quickshell.execDetached(["bash", root._script, ...options]) }
    function stop() { root.screenshot("--stop") }

    function _tick() { root.seconds = Math.max(0, Math.floor(Date.now() / 1000) - root.startEpoch) }

    IpcHandler {
        target: "recording"
        function refresh(): void { _check.running = true }
    }

    // Prints the start time of the recording, or nothing when there is none
    Process {
        id: _check
        running: true
        command: ["sh", "-c", "{ read -r pid; read -r start; } < \"$XDG_RUNTIME_DIR/lickintosh-screenshot/recording\" && kill -0 \"$pid\" && echo \"$start\""]
        stdout: StdioCollector {
            onStreamFinished: {
                root.startEpoch = parseInt(text) || 0
                root._tick()
            }
        }
    }

    Timer {
        interval: 1000
        running: root.isRecording
        repeat: true
        onTriggered: {
            root._tick()
            // The recorder may die on its own (full disk...)
            if (root.seconds % 10 === 0) _check.running = true
        }
    }
}
