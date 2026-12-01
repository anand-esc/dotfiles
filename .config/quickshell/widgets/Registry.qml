pragma Singleton
import Quickshell
import QtQuick

// Every widget the gallery offers. x/y = where it first appears (logical pixels).
Singleton {
    readonly property var all: [
        { id: "clock",    name: "Clock",          desc: "Big time and today's date",                file: "widgets/Clock.qml",    x: 90,   y: 70 },
        { id: "calendar", name: "Calendar",       desc: "This month, today highlighted",            file: "widgets/Calendar.qml", x: 1950, y: 70 },
        { id: "sysmon",   name: "System monitor", desc: "CPU, memory, temperature and battery",     file: "widgets/SysMon.qml",   x: 1950, y: 420 },
        { id: "media",    name: "Now playing",    desc: "Music controls for Spotify, mpv, browsers", file: "widgets/Media.qml",    x: 90,   y: 1230 },
        { id: "note",     name: "Sticky note",    desc: "A note that saves as you type",            file: "widgets/Note.qml",     x: 1950, y: 690 }
    ]
    function byId(id) {
        for (const w of all) if (w.id === id) return w
        return null
    }
}
