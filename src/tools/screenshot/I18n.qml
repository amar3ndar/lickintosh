pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    readonly property string lang: Quickshell.env("LS_LANG") || "en"
    property var strings: JSON.parse(file.text())

    function t(key) { return (strings[lang] || strings.en)[key] || key }

    FileView { id: file; path: Quickshell.shellPath("strings.json"); blockLoading: true }
}
