import qs
import Quickshell
import Quickshell.Io
import QtQuick

Card {
    id: mon
    implicitWidth: 310
    implicitHeight: 238
    property real cpu: 0
    property real mem: 0
    property real temp: 0
    property real bat: -1
    property string batState: ""
    property var last: null

    Process {
        id: proc
        command: ["sh", "-c", "head -1 /proc/stat; grep -E '^(MemTotal|MemAvailable):' /proc/meminfo; "
            + "for z in /sys/class/thermal/thermal_zone*; do [ \"$(cat $z/type)\" = x86_pkg_temp ] && echo TEMP $(cat $z/temp); done; "
            + "for b in /sys/class/power_supply/BAT*; do [ -e \"$b/capacity\" ] && echo BAT $(cat $b/capacity) $(cat $b/status) && break; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                let total = 0, avail = 0
                for (const line of text.split("\n")) {
                    const f = line.trim().split(/\s+/)
                    if (f[0] === "cpu") {
                        const v = f.slice(1).map(Number)
                        const idle = v[3] + (v[4] || 0), sum = v.reduce((a, b) => a + b, 0)
                        if (mon.last) {
                            const dt = sum - mon.last.sum, di = idle - mon.last.idle
                            if (dt > 0) mon.cpu = Math.max(0, Math.min(1, 1 - di / dt))
                        }
                        mon.last = { sum: sum, idle: idle }
                    } else if (f[0] === "MemTotal:") total = Number(f[1])
                    else if (f[0] === "MemAvailable:") avail = Number(f[1])
                    else if (f[0] === "TEMP") mon.temp = Number(f[1]) / 1000
                    else if (f[0] === "BAT") { mon.bat = Number(f[1]) / 100; mon.batState = f.slice(2).join(" ") }
                }
                if (total > 0) mon.mem = 1 - avail / total
            }
        }
    }
    Timer { interval: 2000; running: true; repeat: true; triggeredOnStart: true; onTriggered: proc.running = true }

    component Stat: Column {
        property string icon
        property string label
        property string value
        property real fraction
        property color accent: Theme.primary
        width: parent.width
        spacing: 6
        Row {
            width: parent.width
            spacing: 8
            Text { text: icon; color: accent; font { family: Theme.icons; pixelSize: 20 } }
            Text { text: label; color: Theme.text; width: parent.width - 120; font { family: Theme.sans; pixelSize: 15 } }
            Text { text: value; color: Theme.subtext; horizontalAlignment: Text.AlignRight; width: 84; font { family: Theme.sans; pixelSize: 15 } }
        }
        Rectangle {
            width: parent.width; height: 6; radius: 3
            color: Qt.alpha(Theme.surfaceHigh, 0.9)
            Rectangle {
                width: parent.width * Math.max(0, Math.min(1, fraction)); height: parent.height; radius: 3
                color: accent
                Behavior on width { NumberAnimation { duration: 600; easing.type: Easing.OutCubic } }
            }
        }
    }

    Column {
        anchors { fill: parent; margins: 20 }
        spacing: 14
        Stat { icon: "memory"; label: "CPU"; value: Math.round(mon.cpu * 100) + "%"; fraction: mon.cpu }
        Stat { icon: "memory_alt"; label: "Memory"; value: Math.round(mon.mem * 100) + "%"; fraction: mon.mem; accent: Theme.secondary }
        Stat { icon: "device_thermostat"; label: "Temperature"; value: Math.round(mon.temp) + "°C"; fraction: mon.temp / 100
               accent: mon.temp > 85 ? Theme.error : Theme.tertiary }
        Stat { visible: mon.bat >= 0; icon: mon.batState === "Charging" ? "battery_charging_full" : "battery_full"
               label: "Battery"; value: Math.round(mon.bat * 100) + "%"; fraction: mon.bat
               accent: mon.bat < 0.15 && mon.batState !== "Charging" ? Theme.error : Theme.primary }
    }
}
