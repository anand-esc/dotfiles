import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import QtQuick

// Super+Shift+D: browse widgets with live previews, click to add/remove them.
Scope {
    id: root
    property bool open: false
    function toggle() { root.open = !root.open }

    // opened by Super+Shift+D (hypr-user.lua -> qs -c widgets ipc call widgets toggle)
    IpcHandler {
        target: "widgets"
        function toggle(): void { root.toggle() }
        function list(): string { return JSON.stringify(WidgetState.enabled) }
        function add(id: string): void { if (!WidgetState.isOn(id) && Registry.byId(id)) WidgetState.toggle(id) }
        function remove(id: string): void { if (WidgetState.isOn(id)) WidgetState.toggle(id) }
    }

    PanelWindow {
        visible: root.open
        screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "qs-widget-gallery"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        exclusionMode: ExclusionMode.Ignore
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            color: Qt.rgba(0, 0, 0, 0.45)
            MouseArea { anchors.fill: parent; onClicked: root.open = false }
        }

        Rectangle {
            id: panel
            anchors.centerIn: parent
            width: 3 * 360 + 4 * 22
            height: header.height + grid.height + 80
            radius: 28
            color: Qt.alpha(Theme.surface, 0.92)
            border { width: 1; color: Qt.alpha(Theme.outline, 0.7) }
            focus: root.open
            Keys.onEscapePressed: root.open = false
            MouseArea { anchors.fill: parent }   // clicks on the panel don't close it

            Column {
                id: header
                anchors { top: parent.top; left: parent.left; right: parent.right; margins: 28 }
                spacing: 4
                Text { text: "Widgets"; color: Theme.text; font { family: Theme.sans; pixelSize: 30; weight: Font.Medium } }
                Text {
                    text: "Click a widget to add it to your desktop or remove it  ·  drag widgets on the desktop to move them  ·  Esc closes"
                    color: Theme.subtext; font { family: Theme.sans; pixelSize: 14 }
                }
            }

            Grid {
                id: grid
                anchors { top: header.bottom; topMargin: 24; horizontalCenter: parent.horizontalCenter }
                columns: 3
                spacing: 22
                Repeater {
                    model: Registry.all
                    Rectangle {
                        id: card
                        required property var modelData
                        readonly property bool on: WidgetState.enabled.indexOf(modelData.id) >= 0
                        width: 360; height: 300; radius: 22
                        color: hover.containsMouse ? Qt.alpha(Theme.surfaceHigh, 0.95) : Qt.alpha(Theme.surfaceHigh, 0.6)
                        border { width: on ? 2 : 1; color: on ? Theme.primary : Qt.alpha(Theme.outline, 0.6) }
                        Behavior on color { ColorAnimation { duration: 120 } }

                        // live preview, scaled to fit
                        Item {
                            id: stage
                            anchors { top: parent.top; left: parent.left; right: parent.right; margins: 14 }
                            height: 190
                            clip: true
                            Loader {
                                id: preview
                                source: card.modelData.file
                                enabled: false            // preview only, no typing/clicking
                                anchors.centerIn: parent
                                readonly property real natW: item ? item.implicitWidth : 1
                                readonly property real natH: item ? item.implicitHeight : 1
                                width: natW; height: natH
                                scale: Math.min(1, stage.width / natW, stage.height / natH)
                            }
                        }
                        Column {
                            anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 16 }
                            spacing: 3
                            Row {
                                width: parent.width
                                Text { text: card.modelData.name; width: parent.width - badge.width; color: Theme.text
                                       font { family: Theme.sans; pixelSize: 18; weight: Font.Medium } }
                                Rectangle {
                                    id: badge
                                    width: badgeText.implicitWidth + 22; height: 28; radius: 14
                                    color: card.on ? Theme.primary : "transparent"
                                    border { width: 1; color: card.on ? Theme.primary : Theme.outline }
                                    Text { id: badgeText; anchors.centerIn: parent
                                           text: card.on ? "On desktop" : "Add"
                                           color: card.on ? Theme.onPrimary : Theme.text
                                           font { family: Theme.sans; pixelSize: 13; weight: Font.Medium } }
                                }
                            }
                            Text { text: card.modelData.desc; color: Theme.subtext; width: parent.width; elide: Text.ElideRight
                                   font { family: Theme.sans; pixelSize: 13 } }
                        }
                        MouseArea {
                            id: hover
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: WidgetState.toggle(card.modelData.id)
                        }
                    }
                }
            }
        }
    }
}
