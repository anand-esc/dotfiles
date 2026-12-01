pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Which widgets are on the desktop and where, in ~/.local/state/quickshell-widgets/state.json
Singleton {
    id: s
    readonly property string dir: Quickshell.env("HOME") + "/.local/state/quickshell-widgets"
    property var enabled: []
    property var pos: ({})

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", s.dir])

    FileView {
        id: file
        path: s.dir + "/state.json"
        printErrors: false
        onLoaded: {
            try {
                const d = JSON.parse(text())
                s.pos = d.pos || {}
                s.enabled = (d.enabled || []).filter(id => Registry.byId(id) !== null)
            } catch (e) {}
        }
    }

    function save() { file.setText(JSON.stringify({ enabled: s.enabled, pos: s.pos }, null, 2)) }
    function isOn(id) { return s.enabled.indexOf(id) >= 0 }
    function toggle(id) {
        const e = s.enabled.slice()
        const i = e.indexOf(id)
        if (i >= 0) e.splice(i, 1); else e.push(id)
        s.enabled = e
        save()
    }
    function position(id) {
        const p = s.pos[id], w = Registry.byId(id)
        return p ? p : { x: w ? w.x : 100, y: w ? w.y : 100 }
    }
    function setPosition(id, x, y) {
        const p = Object.assign({}, s.pos)
        p[id] = { x: Math.round(x), y: Math.round(y) }
        s.pos = p
        save()
    }
}
