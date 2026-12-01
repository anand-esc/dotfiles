import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Controls
import "Lines.js" as Lines

// The mascots' world: one transparent full-screen layer above windows. Only the girls, their
// bubbles and the chat box catch the mouse; everything else clicks through.
// Shared here: window platforms, the ground, meetings, the night cuddle, chat, and controls.
PanelWindow {
    id: stage
    screen: Quickshell.screens[0]
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "qs-mascot"
    WlrLayershell.keyboardFocus: chat.open ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    visible: shown && !fullscreen

    readonly property string home: Quickshell.env("HOME")
    readonly property string setsDir: home + "/.local/share/mascot/sets"
    readonly property string user: { const u = Quickshell.env("USER") || "friend"; return u.charAt(0).toUpperCase() + u.slice(1) }
    readonly property color themeText: Theme.text
    readonly property color themeSurface: Theme.surface
    function chuteColour(n) { return n === "Cirno" ? "#5aa9ff" : n === "Marisa" ? "#f2c14e" : Theme.primary }

    // ---- saved settings ----
    property var names: ["Miku"]
    property bool shown: true
    property real spriteScale: 1.0
    property bool fullscreen: false
    FileView {
        id: stateFile
        path: stage.home + "/.local/state/mascot/state.json"
        printErrors: false
        onLoaded: {
            try {
                const d = JSON.parse(text())
                if (d.characters && d.characters.length) stage.names = d.characters
                else if (d.character) stage.names = [d.character]
                if (d.shown !== undefined) stage.shown = d.shown
                if (d.scale) stage.spriteScale = d.scale
            } catch (e) {}
        }
    }
    function saveState() {
        Quickshell.execDetached(["mkdir", "-p", home + "/.local/state/mascot"])
        stateFile.setText(JSON.stringify({ characters: names, shown: shown, scale: spriteScale }, null, 2))
    }

    // ---- the girls ----
    property var girls: []
    readonly property var world: stage            // (inside a Character, `stage` means its own property)
    Repeater {
        id: rep
        model: stage.names
        Character {
            required property string modelData
            required property int index
            stage: world
            name: modelData
            // spread out across the screen; they arrive by parachute, one after another
            startX: world.width * (0.25 + 0.25 * index)
            Component.onCompleted: { py = -size - index * 500; startFall(0) }
        }
        onItemAdded: (i, item) => stage.girls = stage.girls.concat([item])
        onItemRemoved: (i, item) => stage.girls = stage.girls.filter(g => g !== item)
    }
    function girl(n) { for (const g of girls) if (g.name === n) return g; return null }

    mask: Region { regions: { let r = []; for (const g of stage.girls) r = r.concat(g.regions); if (chat.open) r.push(chatRegion); return r } }
    Region { id: chatRegion; item: chat }

    Timer { interval: 40; repeat: true; running: stage.visible; onTriggered: { for (const g of stage.girls) g.tick() } }

    // ---- ground + platforms (tops of windows on the current workspace) ----
    readonly property real ground: height - 6
    property var platforms: []
    function platformById(id) { for (const p of platforms) if (p.id === id) return p; return null }
    function landing(x, y0, y1) {
        let best = null
        for (const p of platforms)
            if (x >= p.x1 && x <= p.x2 && p.y >= y0 - 1 && p.y <= y1 && (!best || p.y < best.y)) best = p
        return best
    }
    function dropBelow(x, y) {
        let best = ground
        for (const p of platforms) if (x >= p.x1 && x <= p.x2 && p.y >= y && p.y < best) best = p.y
        return best - y
    }
    Process {
        id: clientsProc
        command: ["sh", "-c", "hyprctl activeworkspace -j; echo '@@@'; hyprctl clients -j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parts = text.split("@@@")
                    const ws = JSON.parse(parts[0])
                    stage.fullscreen = !!ws.hasfullscreen
                    const list = []
                    for (const c of JSON.parse(parts[1])) {
                        if (!c.mapped || c.hidden || c.workspace.id !== ws.id || c.fullscreen) continue
                        const y = c.at[1]
                        if (y < 128 * stage.spriteScale * 0.8 || y > stage.ground - 20) continue
                        list.push({ id: c.address, x1: c.at[0], x2: c.at[0] + c.size[0], y: y })
                    }
                    stage.platforms = list
                } catch (e) {}
            }
        }
    }
    Timer { interval: 500; running: true; repeat: true; triggeredOnStart: true; onTriggered: if (!clientsProc.running) clientsProc.running = true }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["openwindow", "closewindow", "movewindow", "movewindowv2", "changefloatingmode", "workspace",
                 "activewindow", "fullscreen", "resizewindow", "focusedmon"].indexOf(event.name) >= 0 && !clientsProc.running)
                clientsProc.running = true
        }
    }

    // ---- meetings: two girls bump into each other, stop and chat ----
    property var lastMeet: ({})
    Timer {
        interval: 400; repeat: true; running: stage.visible && !stage.bedtime
        onTriggered: {
            const gs = stage.girls
            for (let i = 0; i < gs.length; i++) for (let j = i + 1; j < gs.length; j++) {
                const a = gs[i], b = gs[j]
                if (a.mode !== "ground" || b.mode !== "ground" || a.onPlat !== b.onPlat || a.happy || b.happy) continue
                if (Math.abs(a.px - b.px) > a.size * 0.65) continue
                const key = a.name + b.name
                if (Date.now() - (stage.lastMeet[key] || 0) < 120000) continue
                const lm = Object.assign({}, stage.lastMeet); lm[key] = Date.now(); stage.lastMeet = lm
                a.facingRight = b.px > a.px; b.facingRight = a.px > b.px
                a.pause(110); b.pause(110)
                const m = Lines.meeting(a.name, b.name)
                const first = m.first === a.name ? a : b, second = first === a ? b : a
                first.say(m.lines[0], 2600)
                replyTimer.who = second; replyTimer.text = m.lines[1]; replyTimer.restart()
            }
        }
    }
    Timer { id: replyTimer; interval: 2750; property var who; property string text; onTriggered: if (who) who.say(text, 3200) }

    // ---- night: after midnight, once you've been idle a few minutes, they cuddle up and sleep ----
    readonly property bool night: { const h = clock.date.getHours(); return h < 5 }
    SystemClock { id: clock; precision: SystemClock.Minutes }
    IdleMonitor { id: idle; timeout: 240; respectInhibitors: true }
    property bool forceBedtime: false
    readonly property bool bedtime: forceBedtime || (night && idle.isIdle)
    property real bedCenter: width * 0.5
    function bedX(n) {                       // side by side, slightly overlapping (cuddling)
        const i = names.indexOf(n), k = names.length
        return bedCenter + (i - (k - 1) / 2) * 128 * spriteScale * 0.62
    }
    onBedtimeChanged: {
        if (bedtime) {
            // gather where the middle girl is, kept away from the screen edges
            let sum = 0; for (const g of girls) sum += g.px
            bedCenter = Math.max(width * 0.2, Math.min(width * 0.8, girls.length ? sum / girls.length : width / 2))
            for (const g of girls) { if (Math.random() < 0.5) g.say(Lines.line(g.name, "sleepy"), 3000); if (g.mode !== "fall" && g.mode !== "drag") g.goToBed() }
        } else for (const g of girls) g.wake()
    }

    // ---- chat: double-click a girl; answered by the local Ollama model in her personality ----
    property var chatWith: null
    function openChat(g) { chatWith = g; chat.open = true; chatField.forceActiveFocus(); g.say("What's up? ✨", 4000) }
    Rectangle {
        id: chat
        property bool open: false
        visible: open && stage.chatWith
        width: 340; height: 46; radius: 23
        x: stage.chatWith ? Math.max(8, Math.min(stage.width - width - 8, stage.chatWith.px - width / 2)) : 0
        y: stage.chatWith ? stage.chatWith.py - stage.chatWith.size - height - 70 : 0
        color: Qt.alpha(Theme.surfaceHigh, 0.97)
        border { width: 1; color: Theme.primary }
        TextField {
            id: chatField
            anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
            background: null
            color: Theme.text
            placeholderText: "Say something to " + (stage.chatWith ? stage.chatWith.name : "her") + "…"
            placeholderTextColor: Theme.subtext
            font { family: Theme.sans; pixelSize: 15 }
            Keys.onEscapePressed: chat.open = false
            onAccepted: { const t = text.trim(); text = ""; chat.open = false; if (t && stage.chatWith) stage.ask(stage.chatWith, t) }
        }
    }
    Process {
        id: llm
        property var who: null
        stdout: StdioCollector {
            onStreamFinished: {
                const g = llm.who; if (!g) return
                try {
                    let r = JSON.parse(text).message.content || ""
                    r = r.replace(/<think>[\s\S]*?<\/think>/g, "").trim()
                    g.history = g.history.concat([{ role: "assistant", content: r }]).slice(-8)
                    g.say(r || "...?", 0)
                } catch (e) { g.say("Hmm, my brain (Ollama) isn't answering... 😵", 5000) }
            }
        }
    }
    function ask(g, question) {
        g.history = g.history.concat([{ role: "user", content: question }]).slice(-8)
        g.say("…", 60000)
        const sys = Lines.person(g.name).prompt + " You live on " + user + "'s Arch Linux laptop (Hyprland desktop) with "
            + names.filter(n => n !== g.name).join(" and ") + ". Reply in 1-2 short, playful sentences, at most one emoji. Never use markdown."
        const body = JSON.stringify({ model: "qwen3:8b", stream: false, think: false,
            options: { num_predict: 90, temperature: 0.8 },
            messages: [{ role: "system", content: sys }].concat(g.history) })
        llm.who = g
        llm.command = ["curl", "-s", "--max-time", "90", "http://127.0.0.1:11434/api/chat", "-d", body]
        llm.running = true
    }

    // ---- things they react to (a random girl speaks) ----
    function anyone() { const awake = girls.filter(g => g.mode !== "sleep"); return awake.length ? awake[Math.floor(Math.random() * awake.length)] : null }
    function someoneSays(t, ms) { const g = anyone(); if (g) g.say(t, ms) }
    function someoneSaysLine(cat, arg) { const g = anyone(); if (g) g.say(Lines.line(g.name, cat, arg)) }
    Timer { interval: 6500; running: true; onTriggered: { const g = stage.girl(stage.names[0]); if (g) g.say(Lines.greeting(g.name, stage.user, new Date().getHours()), 6000) } }
    Timer {
        interval: 300000; running: true; repeat: true
        onTriggered: {
            interval = 300000 + Math.random() * 300000
            const g = stage.anyone(); if (!g || g.bubbleText !== "" || chat.open || stage.bedtime) return
            g.say(Lines.line(g.name, "idle"))
        }
    }
    property double lastNightNag: 0
    Timer {
        interval: 600000; running: true; repeat: true
        property int sessionMin: 0
        onTriggered: {
            sessionMin += 10
            if (stage.night && !stage.bedtime && Date.now() - stage.lastNightNag > 45 * 60000) {
                stage.lastNightNag = Date.now(); stage.someoneSaysLine("lateNight", Qt.formatTime(new Date(), "h:mm AP"))
            } else if (sessionMin % 120 === 0) stage.someoneSaysLine("stretch")
        }
    }
    // ---- battery reminders: 20% gentle, 10% worried (she runs to the middle), 5% urgent every 2 min ----
    property string batState: ""
    property int batLevel: 100
    property int warnedAt: 101            // lowest threshold already warned about since last charge
    property double lastCritical: 0
    readonly property bool batCharging: batState === "Charging" || batState === "Full" || batState === "Not charging"
    Process {
        id: batProc
        command: ["sh", "-c", "for b in /sys/class/power_supply/BAT*; do [ -e $b/capacity ] && echo $(cat $b/capacity) $(cat $b/status) && break; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(/\s+/); if (f.length < 2) return
                const p = Number(f[0]), st = f.slice(1).join(" ")
                const wasCharging = stage.batCharging
                stage.batLevel = p; stage.batState = st
                if (stage.batState !== "" && stage.batCharging && !wasCharging) {
                    stage.warnedAt = 101
                    stage.batteryAlert("charging", p)
                    return
                }
                if (stage.batCharging) return
                if (p <= 5 && (stage.warnedAt > 5 || Date.now() - stage.lastCritical > 120000)) {
                    stage.warnedAt = 5; stage.lastCritical = Date.now(); stage.batteryAlert("batteryCritical", p)
                } else if (p <= 10 && stage.warnedAt > 10) {
                    stage.warnedAt = 10; stage.batteryAlert("batteryVeryLow", p)
                } else if (p <= 20 && stage.warnedAt > 20) {
                    stage.warnedAt = 20; stage.batteryAlert("battery", p)
                }
            }
        }
    }
    function batteryAlert(kind, p) {
        const g = girl(names[0]) || anyone()
        const text = g ? Lines.line(g.name, kind, p) : ""
        if (g && stage.visible) {
            // urgent ones stay up until you plug in (or the next check replaces them)
            g.say(text, kind === "batteryCritical" ? 125000 : kind === "batteryVeryLow" ? 15000 : 0)
            if (kind === "batteryVeryLow" || kind === "batteryCritical") g.comeToCentre()
        }
        // hidden (Super+Shift+P or a fullscreen video)? 10% and 5% also as a normal notification
        if (!stage.visible && (kind === "batteryVeryLow" || kind === "batteryCritical"))
            Quickshell.execDetached(["notify-send", "-a", "Miku", "-u", kind === "batteryCritical" ? "critical" : "normal",
                                     "-i", "battery-caution", "Battery " + p + "%", text || "Plug in your charger!"])
    }
    onBatChargingChanged: if (batCharging) for (const g of girls) if (g.urgent) { g.urgent = false; g.bubbleText = "" }
    Timer { interval: 30000; running: true; repeat: true; triggeredOnStart: true; onTriggered: batProc.running = true }
    property string lastTrack: ""
    property double lastMusicTalk: 0
    readonly property var playing: Mpris.players.values.find(p => p.isPlaying) ?? null
    readonly property string track: playing ? (playing.trackTitle || "") : ""
    onTrackChanged: {
        if (track && track !== lastTrack && Date.now() - lastMusicTalk > 120000) { lastMusicTalk = Date.now(); someoneSaysLine("music", track) }
        if (track) lastTrack = track
    }

    IpcHandler {
        target: "mascot"
        function toggle(): void { stage.shown = !stage.shown; stage.saveState() }
        function say(text: string): void { stage.someoneSays(text, 0) }
        function ask(question: string): void { const g = stage.anyone(); if (g) stage.ask(g, question) }
        function characters(list: string): string {
            const want = list.split(/[ ,]+/).filter(n => n)
            stage.names = want; stage.saveState(); return JSON.stringify(want)
        }
        function scale(s: real): void { stage.spriteScale = Math.max(0.5, Math.min(2.5, s)); stage.saveState() }
        function bedtime(on: bool): void { stage.forceBedtime = on }
        function battery(kind: string, level: int): void { stage.batteryAlert(kind, level) }
        function drop(name: string, x: real, y: real): void { const g = stage.girl(name); if (g) { g.px = x; g.py = y; g.startFall(0) } }
        function pet(name: string): void { const g = stage.girl(name); if (g) { g.happy = true; g.say(Lines.line(g.name, "petted"), 2500); for (let i = 0; i < 4; i++) g.heart(); unpet.who = g; unpet.restart() } }
        function status(): string {
            return JSON.stringify({ bedtime: stage.bedtime, night: stage.night, idle: idle.isIdle, platforms: stage.platforms.length,
                girls: stage.girls.map(g => ({ name: g.name, mode: g.mode, behaviour: g.behaviour, x: Math.round(g.px), y: Math.round(g.py), onWindow: g.onPlat !== "" })) })
        }
    }
    Timer { id: unpet; interval: 2500; property var who; onTriggered: if (who) who.happy = false }
}
