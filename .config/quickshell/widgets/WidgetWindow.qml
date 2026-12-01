import Quickshell
import Quickshell.Wayland
import QtQuick

// A widget on the desktop: behind windows, above the wallpaper. Drag it to move it.
PanelWindow {
    id: w
    required property var modelData            // widget id
    readonly property var info: Registry.byId(modelData)
    readonly property var startPos: WidgetState.position(modelData)
    property real px: startPos.x
    property real py: startPos.y

    screen: Quickshell.screens[0]
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "qs-widget"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; left: true }
    margins { left: Math.round(px); top: Math.round(py) }
    implicitWidth: loader.item ? loader.item.implicitWidth : 10
    implicitHeight: loader.item ? loader.item.implicitHeight : 10
    color: "transparent"

    // Underneath the content: presses the widget itself doesn't use start a drag.
    MouseArea {
        anchors.fill: parent
        cursorShape: pressed ? Qt.ClosedHandCursor : Qt.ArrowCursor
        property real sx
        property real sy
        onPressed: m => { sx = m.x; sy = m.y }
        onPositionChanged: m => {
            const sw = w.screen ? w.screen.width : 4000, sh = w.screen ? w.screen.height : 4000
            w.px = Math.max(0, Math.min(sw - w.width, w.px + m.x - sx))
            w.py = Math.max(0, Math.min(sh - w.height, w.py + m.y - sy))
        }
        onReleased: WidgetState.setPosition(w.modelData, w.px, w.py)
    }

    Loader {
        id: loader
        source: w.info ? w.info.file : ""
        opacity: status === Loader.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 400 } }
    }
}
