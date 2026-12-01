pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Caelestia's live colour scheme (changes with the wallpaper), plus fonts.
Singleton {
    id: t
    property var c: ({})
    function col(k, fallback) { return c && c[k] ? "#" + c[k] : fallback }

    readonly property color surface: col("surfaceContainer", "#131b1c")
    readonly property color surfaceHigh: col("surfaceContainerHighest", "#1e2729")
    readonly property color text: col("onSurface", "#dde7ea")
    readonly property color subtext: col("onSurfaceVariant", "#a3adaf")
    readonly property color primary: col("primary", "#9dcfd9")
    readonly property color onPrimary: col("onPrimary", "#0f4750")
    readonly property color secondary: col("secondary", "#b1cbd1")
    readonly property color tertiary: col("tertiary", "#d0e4ff")
    readonly property color outline: col("outlineVariant", "#404a4c")
    readonly property color error: col("error", "#fa746f")
    readonly property real cardOpacity: 0.72

    readonly property string sans: "Rubik"
    readonly property string mono: "CaskaydiaCove NF"
    readonly property string icons: "Material Symbols Rounded"

    FileView {
        path: Quickshell.env("HOME") + "/.local/state/caelestia/scheme.json"
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: { try { t.c = JSON.parse(text()).colours } catch (e) {} }
    }
}
