import QtQuick

// A widget on the desktop. Drag it by its background (presses the widget doesn't use).
Item {
    id: w
    required property var modelData            // widget id
    property Item bounds
    readonly property var info: Registry.byId(modelData)

    width: loader.item ? loader.item.implicitWidth : 0
    height: loader.item ? loader.item.implicitHeight : 0
    Component.onCompleted: {
        const p = WidgetState.position(modelData)
        x = p.x; y = p.y
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: drag.active ? Qt.ClosedHandCursor : Qt.ArrowCursor
        drag.target: w
        drag.threshold: 2
        drag.minimumX: 0
        drag.minimumY: 0
        drag.maximumX: w.bounds ? w.bounds.width - w.width : 0
        drag.maximumY: w.bounds ? w.bounds.height - w.height : 0
        onReleased: WidgetState.setPosition(w.modelData, w.x, w.y)
    }

    Loader {
        id: loader
        source: w.info ? w.info.file : ""
        opacity: status === Loader.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 400 } }
    }
}
