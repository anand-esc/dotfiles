pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Caelestia.Config
import qs.components
import qs.services
import qs.utils

// Bar pin pill (local addition, re-applied by a pacman hook).
//   Click : pin the bar (always visible) <-> auto-hide (slides out at the left edge)
//   Same as Super+Shift+B. Flips bar.persistent via ~/.local/bin/caelestia-bar-pin.
StyledRect {
    id: root

    readonly property bool pinned: Config.bar.persistent

    implicitWidth: Tokens.sizes.bar.innerWidth
    implicitHeight: icon.implicitHeight + Tokens.padding.medium * 2

    // pinned: soft accent background; auto-hide: the normal pill colour
    color: pinned ? Qt.alpha(Colours.palette.m3primary, 0.22) : Colours.tPalette.m3surfaceContainer
    radius: Tokens.rounding.full

    Behavior on color {
        CAnim {}
    }

    MaterialIcon {
        id: icon

        anchors.centerIn: parent
        text: "push_pin"
        rotation: root.pinned ? 0 : 45
        color: root.pinned ? Colours.palette.m3primary : Colours.palette.m3onSurfaceVariant
        fill: root.pinned ? 1 : 0

        Behavior on rotation {
            Anim {}
        }
        Behavior on color {
            CAnim {}
        }
    }

    StateLayer {
        radius: Tokens.rounding.full

        onClicked: Quickshell.execDetached([`${Quickshell.env("HOME")}/.local/bin/caelestia-bar-pin`, "toggle"])
    }
}
