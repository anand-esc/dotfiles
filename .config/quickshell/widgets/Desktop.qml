import Quickshell
import Quickshell.Wayland
import QtQuick

// One transparent full-screen layer behind all windows, holding every widget that's on.
// Only the widgets catch the mouse (input mask); clicks anywhere else pass through.
// Dragging moves a widget inside this layer, so it can go anywhere on the screen.
PanelWindow {
    id: desk
    screen: Quickshell.screens[0]
    WlrLayershell.layer: WlrLayer.Bottom
    WlrLayershell.namespace: "qs-widgets"
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"

    property var regionList: []
    Component { id: regionComp; Region {} }
    mask: Region { regions: desk.regionList }

    Repeater {
        model: WidgetState.enabled
        WidgetItem {
            id: wi
            property var region: null
            bounds: desk.contentItem
            Component.onCompleted: {
                region = regionComp.createObject(desk, { item: wi })
                desk.regionList = desk.regionList.concat([region])
            }
            Component.onDestruction: {
                desk.regionList = desk.regionList.filter(r => r !== region)
                if (region) region.destroy()
            }
        }
    }
}
