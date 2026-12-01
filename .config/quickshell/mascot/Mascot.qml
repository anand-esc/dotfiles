import Quickshell
import Quickshell.Wayland
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Services.Mpris
import QtQuick
import QtQuick.Controls
import "Anims.js" as Anims
import "Lines.js" as Lines

// Full-screen transparent layer above windows. Only the mascot, her speech bubble and the
// chat box take the mouse (input mask); everything else clicks through.
PanelWindow {
    id: win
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

    // ---- saved settings ----
    property string character: "Miku"
    property bool shown: true
    property real spriteScale: 1.0
    property bool fullscreen: false
    FileView {
        id: stateFile
        path: win.home + "/.local/state/mascot/state.json"
        printErrors: false
        onLoaded: {
            try {
                const d = JSON.parse(text())
                if (d.character) win.character = d.character
                if (d.shown !== undefined) win.shown = d.shown
                if (d.scale) win.spriteScale = d.scale
            } catch (e) {}
        }
    }
    function saveState() {
        Quickshell.execDetached(["mkdir", "-p", home + "/.local/state/mascot"])
        stateFile.setText(JSON.stringify({ character: character, shown: shown, scale: spriteScale }, null, 2))
    }

    mask: Region { regions: chat.open ? [spriteRegion, bubbleRegion, chatRegion] : bubble.visible ? [spriteRegion, bubbleRegion] : [spriteRegion] }
    Region { id: spriteRegion; item: sprite }
    Region { id: bubbleRegion; item: bubble }
    Region { id: chatRegion; item: chat }

    // ---- body / physics state ----
    readonly property real size: 128 * spriteScale
    readonly property real ground: height - 6             // just above the bottom frame
    property real px: width * 0.6                          // bottom-centre of the sprite
    property real py: ground
    property bool facingRight: false
    property string mode: "ground"                         // ground | wall | fall | drag
    property var frames: Anims.A.stand
    property int fi: 0                                     // frame index
    property int ft: 0                                     // ticks spent in this frame
    property int img: 1
    property int remaining: 60                             // ticks (or px for walks) left in this behaviour
    property string behaviour: "stand"
    property real vx: 0
    property real vy: 0
    property int idleTicks: 0

    function play(name) {
        if (frames === Anims.A[name]) return
        frames = Anims.A[name]; fi = 0; ft = 0; img = frames[0][0]
    }
    function stepFrame() {                                 // advance animation, return this tick's [dx, dy]
        const f = frames[fi]
        ft++
        if (ft >= f[3]) { ft = 0; fi = (fi + 1) % frames.length }
        img = frames[fi][0]
        const fwd = facingRight ? -1 : 1
        return [f[1] * fwd * spriteScale, f[2] * spriteScale]
    }

    function rnd(a, b) { return a + Math.random() * (b - a) }
    function night() { const h = new Date().getHours(); return h < 5 }
    function chooseBehaviour() {
        const w = [["walk", 30], ["run", 4], ["stand", 12], ["sit", 14], ["lookUp", 6], ["spinHead", 6],
                   ["sprawl", night() ? 24 : 5], ["creep", 4], ["trip", 2]]
        const plat = onPlat !== "" ? platformById(onPlat) : null
        if (plat && Math.min(px - plat.x1, plat.x2 - px) < 160) w.push(["dangle", 30])
        let total = 0; for (const x of w) total += x[1]
        let r = Math.random() * total, pickName = "stand"
        for (const x of w) { r -= x[1]; if (r <= 0) { pickName = x[0]; break } }
        behaviour = pickName
        if (pickName === "walk" || pickName === "run" || pickName === "creep") {
            if (Math.random() < 0.5) facingRight = !facingRight
            remaining = Math.round(rnd(150, 800))
        } else if (pickName === "trip") remaining = 30
        else if (pickName === "stand") remaining = Math.round(rnd(40, 150))
        else if (pickName === "sprawl") remaining = Math.round(rnd(200, 700))
        else if (pickName === "spinHead") remaining = 40
        else if (pickName === "dangle") {
            // sit right on the edge, facing out, legs over the side
            facingRight = px - plat.x1 > plat.x2 - px
            px = facingRight ? plat.x2 - size * 0.18 : plat.x1 + size * 0.18
            remaining = Math.round(rnd(250, 700))
        }
        else remaining = Math.round(rnd(100, 400))
        play(pickName)
    }

    Timer {
        interval: 40; repeat: true
        running: win.visible
        onTriggered: win.tick()
    }

    // ---- platforms: the top edges of windows on the current workspace ----
    property var platforms: []          // [{ id, x1, x2, y }]
    property string onPlat: ""          // window she's standing on ("" = bottom of the screen)
    function platformById(id) { for (const p of platforms) if (p.id === id) return p; return null }
    Process {
        id: clientsProc
        command: ["sh", "-c", "hyprctl activeworkspace -j; echo '@@@'; hyprctl clients -j"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    const parts = text.split("@@@")
                    const ws = JSON.parse(parts[0]).id
                    const list = []
                    for (const c of JSON.parse(parts[1])) {
                        if (!c.mapped || c.hidden || c.workspace.id !== ws || c.fullscreen) continue
                        const y = c.at[1]
                        if (y < win.size * 0.8 || y > win.ground - 20) continue    // no room above it
                        list.push({ id: c.address, x1: c.at[0], x2: c.at[0] + c.size[0], y: y })
                    }
                    win.platforms = list
                } catch (e) {}
            }
        }
    }
    Timer { interval: 500; running: win.visible; repeat: true; triggeredOnStart: true; onTriggered: if (!clientsProc.running) clientsProc.running = true }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (["openwindow", "closewindow", "movewindow", "movewindowv2", "changefloatingmode", "workspace",
                 "activewindow", "fullscreen", "resizewindow"].indexOf(event.name) >= 0 && !clientsProc.running)
                clientsProc.running = true
        }
    }
    // where a fall from y0 to y1 at x lands: the highest window top crossed, else the screen bottom
    function landing(x, y0, y1) {
        let best = null
        for (const p of platforms)
            if (x >= p.x1 && x <= p.x2 && p.y >= y0 - 1 && p.y <= y1 && (!best || p.y < best.y)) best = p
        return best
    }
    function startFall(push) {
        mode = "fall"; play("falling"); onPlat = ""
        vx = push * spriteScale; vy = 0
        fallStartY = py; chuteOpen = false
    }
    // ---- parachute: opens on longer falls, then she floats down swaying ----
    property real fallStartY: 0
    property bool chuteOpen: false
    property int chuteAge: 0
    readonly property real sway: chuteOpen ? Math.sin(chuteAge * 0.07) * 9 : 0
    function dropBelow(x, y) {                  // how far she'd still fall from here
        let best = ground
        for (const p of platforms) if (x >= p.x1 && x <= p.x2 && p.y >= y && p.y < best) best = p.y
        return best - y
    }

    function tick() {
        const half = size / 2
        if (mode === "drag") { return }
        if (mode === "fall") {
            if (!chuteOpen && vy > 3 && py - fallStartY > 90 * spriteScale && dropBelow(px, py) > 220 * spriteScale) {
                chuteOpen = true; chuteAge = 0
                if (Math.random() < 0.35) say(Lines.pick(Lines.chute), 2500)
            }
            if (chuteOpen) {
                chuteAge++
                img = 22
                vy = vy * 0.86 + 2.6 * spriteScale * 0.14          // gentle terminal speed
                vx = vx * 0.92 + Math.cos(chuteAge * 0.07) * 0.9 * spriteScale * 0.3
            } else { vy += 0.9 * spriteScale; vx *= 0.98 }
            const y0 = py
            px += vx; py += vy
            if (px < half) { px = half; vx = -vx * 0.4 }
            if (px > width - half) { px = width - half; vx = -vx * 0.4 }
            const plat = vy > 0 ? landing(px, y0, py) : null
            if (plat || py >= ground) {
                const hard = vy > 18
                chuteOpen = false
                if (plat) { py = plat.y; onPlat = plat.id } else { py = ground; onPlat = "" }
                vx = 0; vy = 0; mode = "ground"
                if (hard) { behaviour = "bounce"; remaining = 8; play("bounce"); if (Math.random() < 0.6) say(Lines.pick(Lines.landed), 2500) }
                else chooseBehaviour()
            }
            return
        }
        if (mode === "wall") {
            const d = stepFrame()
            py += d[1]
            remaining -= Math.abs(d[1])
            if (remaining <= 0 || py < size + 40) {          // let go
                facingRight = px < width / 2
                startFall(px < width / 2 ? 4 : -4)
            }
            return
        }
        // standing on a window: follow it, fall if it's gone
        let plat = null
        if (onPlat !== "") {
            plat = platformById(onPlat)
            if (!plat) { startFall(0); return }
            py = plat.y
        }
        const d = stepFrame()
        if (d[0] !== 0) {
            px += d[0]
            const moving = behaviour === "walk" || behaviour === "run" || behaviour === "creep"
            if (moving) remaining -= Math.abs(d[0])
            // walked off the window's edge: usually drop, sometimes turn back
            if (plat && (px < plat.x1 || px > plat.x2)) {
                if (Math.random() < 0.7) { startFall(d[0] > 0 ? 2 : -2); return }
                px = Math.max(plat.x1, Math.min(plat.x2, px)); facingRight = !facingRight
            }
            if (px <= half || px >= width - half) {
                px = Math.max(half, Math.min(width - half, px))
                if (!plat && (behaviour === "walk" || behaviour === "run") && Math.random() < 0.35) {
                    // climb the screen edge
                    mode = "wall"; behaviour = "climb"; play("climbWall")
                    facingRight = px > width / 2
                    remaining = Math.round(rnd(200, height * 0.7))
                    return
                }
                facingRight = !facingRight
            }
        } else remaining--
        if (remaining <= 0) chooseBehaviour()
    }

    // ---- the sprite ----
    Image {
        id: sprite
        width: win.size; height: win.size
        x: win.px - width / 2
        y: win.py - height
        source: "file://" + win.setsDir + "/" + win.character + "/shime" + win.img + ".png"
        mirror: win.facingRight
        rotation: win.sway
        transformOrigin: Item.Top
        smooth: true
        mipmap: true
        cache: true

        MouseArea {
            anchors.fill: parent
            cursorShape: win.mode === "drag" ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property real lastX
            property real grabDX
            property real grabDY
            property real velX: 0
            property real velY: 0
            property real moved: 0
            property double lastT: 0
            onPressed: m => {
                const g = mapToItem(win.contentItem, m.x, m.y)
                grabDX = g.x - win.px; grabDY = g.y - win.py; lastX = g.x; moved = 0; velX = 0; velY = 0
                lastT = Date.now()
            }
            onPositionChanged: m => {
                const g = mapToItem(win.contentItem, m.x, m.y)
                moved += Math.abs(g.x - lastX)
                if (win.mode !== "drag" && moved < 6) return
                if (win.mode !== "drag") { win.mode = "drag"; win.onPlat = ""; win.chuteOpen = false; if (Math.random() < 0.5) win.say(Lines.pick(Lines.picked), 2000) }
                const nx = g.x - grabDX, ny = g.y - grabDY
                const now = Date.now(), dt = Math.max(1, now - lastT) / 40
                velX = 0.6 * velX + 0.4 * (nx - win.px) / dt
                velY = 0.6 * velY + 0.4 * (ny - win.py) / dt
                lastT = now; lastX = g.x
                win.px = nx; win.py = Math.min(win.ground, ny)
                // swing frames by horizontal speed
                const v = velX
                win.img = v < -6 ? 9 : v < -3 ? 7 : v < -1 ? 5 : v > 6 ? 10 : v > 3 ? 8 : v > 1 ? 6 : 1
                win.facingRight = false
            }
            onReleased: {
                if (win.mode === "drag") {
                    win.mode = "fall"; win.play("falling")
                    win.vx = Math.max(-40, Math.min(40, velX)); win.vy = Math.max(-30, Math.min(20, velY))
                } else win.say(Lines.pick(Lines.clicked), 2500)
            }
            onDoubleClicked: { chat.open = true; chatField.forceActiveFocus(); win.say("What's up? ✨", 4000) }
        }
    }

    // ---- the parachute canopy + strings, hanging from her hands ----
    Canvas {
        id: chute
        width: win.size * 1.7; height: win.size * 1.25
        x: win.px - width / 2
        y: sprite.y + win.size * 0.32 - height
        opacity: win.chuteOpen ? 1 : 0
        scale: win.chuteOpen ? 1 : 0.2
        transformOrigin: Item.Bottom
        rotation: win.sway
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 260 } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        readonly property color c1: Theme.primary
        readonly property color c2: Theme.text
        onC1Changed: requestPaint()
        onWidthChanged: requestPaint()
        onPaint: {
            const g = getContext("2d"), w = width, h = height
            g.reset()
            const rim = h * 0.42, cx = w / 2
            // strings from the canopy rim to her hands
            g.strokeStyle = Qt.alpha(c2, 0.75); g.lineWidth = Math.max(1, w / 160)
            const hands = [[cx - w * 0.07, h], [cx + w * 0.07, h]]
            for (const [rx, side] of [[w * 0.06, 0], [w * 0.33, 0], [w * 0.67, 1], [w * 0.94, 1]]) {
                g.beginPath(); g.moveTo(rx, rim); g.lineTo(hands[side][0], hands[side][1]); g.stroke()
            }
            // dome with a scalloped hem, in alternating theme-colour panels
            g.save()
            g.beginPath()
            g.moveTo(w * 0.04, rim)
            g.bezierCurveTo(w * 0.04, -h * 0.1, w * 0.96, -h * 0.1, w * 0.96, rim)
            const n = 6
            for (let i = n; i > 0; i--) {
                const x0 = w * (0.04 + 0.92 * i / n), x1 = w * (0.04 + 0.92 * (i - 1) / n)
                g.quadraticCurveTo((x0 + x1) / 2, rim - h * 0.07, x1, rim)
            }
            g.closePath()
            g.clip()
            for (let i = 0; i < n; i++) {
                g.fillStyle = i % 2 === 0 ? c1 : c2
                g.fillRect(w * (0.04 + 0.92 * i / n), 0, w * 0.92 / n + 1, rim + 2)
            }
            g.restore()
            // outline
            g.strokeStyle = Qt.darker(c1, 1.6); g.lineWidth = Math.max(1.2, w / 120)
            g.beginPath(); g.moveTo(w * 0.04, rim)
            g.bezierCurveTo(w * 0.04, -h * 0.1, w * 0.96, -h * 0.1, w * 0.96, rim)
            g.stroke()
        }
    }

    // ---- speech bubble ----
    property string bubbleText: ""
    Timer { id: bubbleTimer; onTriggered: win.bubbleText = "" }
    function say(text, ms) {
        bubbleText = text
        bubbleTimer.interval = ms || Math.max(3500, Math.min(12000, text.length * 90))
        bubbleTimer.restart()
    }
    Rectangle {
        id: bubble
        visible: win.bubbleText !== ""
        width: Math.min(340, label.implicitWidth + 28)
        height: label.implicitHeight + 20
        radius: 16
        x: Math.max(8, Math.min(win.width - width - 8, win.px - width / 2))
        y: (win.chuteOpen ? chute.y : sprite.y) - height - 10
        color: Qt.alpha(Theme.surface, 0.94)
        border { width: 1; color: Qt.alpha(Theme.primary, 0.6) }
        Text {
            id: label
            anchors.centerIn: parent
            width: Math.min(312, implicitWidth)
            text: win.bubbleText
            wrapMode: Text.Wrap
            color: Theme.text
            font { family: Theme.sans; pixelSize: 15 }
        }
        Rectangle {   // tail
            width: 12; height: 12; rotation: 45
            color: parent.color
            x: Math.max(12, Math.min(parent.width - 24, win.px - parent.x - 6))
            y: parent.height - 7
            border { width: 1; color: Qt.alpha(Theme.primary, 0.6) }
            z: -1
        }
        MouseArea { anchors.fill: parent; onClicked: win.bubbleText = "" }
    }

    // ---- chat (double-click her): answered by the local Ollama model ----
    property var history: []
    Rectangle {
        id: chat
        property bool open: false
        visible: open
        width: 340; height: 46; radius: 23
        x: Math.max(8, Math.min(win.width - width - 8, win.px - width / 2))
        y: bubble.visible ? bubble.y - height - 8 : sprite.y - height - 10
        color: Qt.alpha(Theme.surfaceHigh, 0.97)
        border { width: 1; color: Theme.primary }
        TextField {
            id: chatField
            anchors { fill: parent; leftMargin: 16; rightMargin: 16 }
            background: null
            color: Theme.text
            placeholderText: "Say something to " + win.character + "…"
            placeholderTextColor: Theme.subtext
            font { family: Theme.sans; pixelSize: 15 }
            Keys.onEscapePressed: chat.open = false
            onAccepted: { const t = text.trim(); text = ""; if (t) win.ask(t); chat.open = false }
        }
    }
    Process {
        id: llm
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    let r = JSON.parse(text).message.content || ""
                    r = r.replace(/<think>[\s\S]*?<\/think>/g, "").trim()
                    win.history = win.history.concat([{ role: "assistant", content: r }]).slice(-8)
                    win.say(r || "...?", 0)
                } catch (e) { win.say("Hmm, my brain (Ollama) isn't answering... 😵", 5000) }
            }
        }
    }
    function ask(question) {
        history = history.concat([{ role: "user", content: question }]).slice(-8)
        say("…", 60000)
        const sys = "You are " + character + ", a cheerful chibi anime desktop mascot who lives on " + user
            + "'s Arch Linux laptop (Hyprland desktop). Reply in 1-2 short, playful sentences, kawaii tone, "
            + "at most one emoji. Never use markdown."
        const body = JSON.stringify({ model: "qwen3:8b", stream: false, think: false,
            options: { num_predict: 90, temperature: 0.8 },
            messages: [{ role: "system", content: sys }].concat(history) })
        llm.command = ["curl", "-s", "--max-time", "90", "http://127.0.0.1:11434/api/chat", "-d", body]
        llm.running = true
    }

    // ---- things she reacts to ----
    Timer { interval: 3000; running: true; onTriggered: win.say(Lines.greeting(win.user, new Date().getHours()), 6000) }
    Timer {   // random chatter every 5-10 minutes
        id: chatter
        interval: 300000; running: true; repeat: true
        onTriggered: { interval = 300000 + Math.random() * 300000; if (win.bubbleText === "" && !chat.open) win.say(Lines.pick(Lines.random)) }
    }
    property double lastNightNag: 0
    Timer {   // late night + stretch reminders, checked every 10 min
        interval: 600000; running: true; repeat: true
        property int sessionMin: 0
        onTriggered: {
            sessionMin += 10
            const now = new Date()
            if (win.night() && Date.now() - win.lastNightNag > 45 * 60000) {
                win.lastNightNag = Date.now()
                win.say(Lines.lateNight(Qt.formatTime(now, "h:mm AP")))
            } else if (sessionMin % 120 === 0) win.say(Lines.pick(Lines.stretch))
        }
    }
    // battery
    property int battery: -1
    property string batState: ""
    property bool warnedLow: false
    Process {
        id: batProc
        command: ["sh", "-c", "for b in /sys/class/power_supply/BAT*; do [ -e $b/capacity ] && echo $(cat $b/capacity) $(cat $b/status) && break; done"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(/\s+/); if (f.length < 2) return
                const p = Number(f[0]), st = f[1]
                if (win.batState !== "" && st === "Charging" && win.batState !== "Charging") win.say(Lines.pick(Lines.charging))
                if (st !== "Charging" && p <= 20 && !win.warnedLow) { win.warnedLow = true; win.say(Lines.batteryLow(p)) }
                if (p > 25 || st === "Charging") win.warnedLow = false
                win.battery = p; win.batState = st
            }
        }
    }
    Timer { interval: 60000; running: true; repeat: true; triggeredOnStart: true; onTriggered: batProc.running = true }
    // music
    property string lastTrack: ""
    property double lastMusicTalk: 0
    readonly property var playing: Mpris.players.values.find(p => p.isPlaying) ?? null
    readonly property string track: playing ? (playing.trackTitle || "") : ""
    onTrackChanged: {
        if (track && track !== lastTrack && Date.now() - lastMusicTalk > 120000) {
            lastMusicTalk = Date.now()
            say(Lines.music(track))
        }
        if (track) lastTrack = track
    }
    // hide while something is fullscreen (videos, games)
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "fullscreen") win.fullscreen = event.data === "1"
            else if (event.name === "workspace" || event.name === "focusedmon") fsProc.running = true
        }
    }
    Process {
        id: fsProc
        command: ["hyprctl", "activeworkspace", "-j"]
        stdout: StdioCollector { onStreamFinished: { try { win.fullscreen = !!JSON.parse(text).hasfullscreen } catch (e) {} } }
    }

    IpcHandler {
        target: "mascot"
        function toggle(): void { win.shown = !win.shown; win.saveState() }
        function say(text: string): void { win.say(text, 0) }
        function ask(question: string): void { win.shown = true; win.ask(question) }
        function drop(x: real, y: real): void { win.px = x; win.py = y; win.startFall(0) }
        function openChat(): void { win.shown = true; chat.open = true; chatField.forceActiveFocus() }
        function character(name: string): string {
            win.character = name; win.saveState(); return name
        }
        function scale(s: real): void { win.spriteScale = Math.max(0.5, Math.min(2.5, s)); win.saveState() }
        function status(): string { return JSON.stringify({ character: win.character, mode: win.mode, behaviour: win.behaviour, x: Math.round(win.px), y: Math.round(win.py), onWindow: win.onPlat, platforms: win.platforms.length, shown: win.shown }) }
    }
}
