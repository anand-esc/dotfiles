pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Caelestia.Config
import qs.components
import qs.services
import qs.utils

// Desktop mascot show/hide pill (local addition, re-applied by a pacman hook).
//   Click : show / hide the mascots (same as Super+Shift+P); starts them if not running
// State comes from the mascots' own settings (~/.local/state/mascot/state.json).
StyledRect {
    id: root

    property bool shown: true

    implicitWidth: Tokens.sizes.bar.innerWidth
    implicitHeight: icon.implicitHeight + Tokens.padding.medium * 2

    // shown: soft accent background; hidden: the normal pill colour
    color: shown ? Qt.alpha(Colours.palette.m3primary, 0.22) : Colours.tPalette.m3surfaceContainer
    radius: Tokens.rounding.full

    Behavior on color {
        CAnim {}
    }

    FileView {
        path: `${Quickshell.env("HOME")}/.local/state/mascot/state.json`
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const s = JSON.parse(text());
                root.shown = s.shown !== false;
            } catch (e) {}
        }
    }

    Process {
        id: toggleProc

        command: ["sh", "-c", "qs -c mascot ipc call mascot toggle 2>/dev/null || setsid -f qs -c mascot -n -d >/dev/null 2>&1"]
    }

    MaterialIcon {
        id: icon

        anchors.centerIn: parent
        text: "pets"
        color: root.shown ? Colours.palette.m3primary : Qt.alpha(Colours.palette.m3onSurfaceVariant, 0.4)
        fill: 1

        Behavior on color {
            CAnim {}
        }
    }

    StateLayer {
        radius: Tokens.rounding.full

        onClicked: {
            root.shown = !root.shown;   // instant feedback; the state file confirms it
            toggleProc.running = true;
        }
    }
}
