pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    readonly property PwNode defaultSink: Pipewire.defaultAudioSink
    readonly property PwNode defaultSource: Pipewire.defaultAudioSource
    readonly property var inputs: Pipewire.nodes.values.filter(n => n.audio && !n.isSink && !n.isStream)

    function getNodeName(n) { return n.nickname || n.description || n.name }
    function getNodeSubDesc(n) { return n.description !== getNodeName(n) ? n.description : "" }

    PwObjectTracker { objects: [defaultSink, defaultSource, ...inputs] }
}
