import Quickshell
import QtQuick
import "Anims.js" as Anims
import "Lines.js" as Lines

// One mascot: physics, animation, parachute, speech bubble, petting hearts and sleep Zzz.
// Lives inside Stage (a full-screen layer); `stage` gives the shared world (platforms, ground…).
Item {
    id: me
    required property var stage
    required property string name
    property real startX: 400

    anchors.fill: parent
    readonly property real size: 128 * stage.spriteScale
    readonly property real sc: stage.spriteScale
    readonly property var regions: bubble.visible ? [spriteRegion, bubbleRegion] : [spriteRegion]
    Region { id: spriteRegion; item: sprite }
    Region { id: bubbleRegion; item: bubble }

    // ---- body ----
    property real px: startX
    property real py: 0
    property bool facingRight: false
    property string mode: "fall"            // ground | wall | fall | drag | sleep
    property var frames: Anims.A.falling
    property int fi: 0
    property int ft: 0
    property int img: 4
    property int remaining: 60
    property string behaviour: "fall"
    property real vx: 0
    property real vy: 0
    property string onPlat: ""
    property bool happy: false             // being petted
    property real targetX: -1              // walking to a spot (sleep gathering)
    property var history: []

    function play(n) {
        if (frames === Anims.A[n]) return
        frames = Anims.A[n]; fi = 0; ft = 0; img = frames[0][0]
    }
    function stepFrame() {
        const f = frames[fi]
        ft++
        if (ft >= f[3]) { ft = 0; fi = (fi + 1) % frames.length }
        img = frames[fi][0]
        return [f[1] * (facingRight ? -1 : 1) * sc, f[2] * sc]
    }
    function rnd(a, b) { return a + Math.random() * (b - a) }

    function chooseBehaviour() {
        if (stage.bedtime) { goToBed(); return }
        const w = [["walk", 30], ["run", 4], ["stand", 12], ["sit", 14], ["lookUp", 6], ["spinHead", 6],
                   ["sprawl", stage.night ? 24 : 5], ["creep", 4], ["trip", 2]]
        const plat = onPlat !== "" ? stage.platformById(onPlat) : null
        if (plat && Math.min(px - plat.x1, plat.x2 - px) < 160) w.push(["dangle", 30])
        let total = 0; for (const x of w) total += x[1]
        let r = Math.random() * total, n = "stand"
        for (const x of w) { r -= x[1]; if (r <= 0) { n = x[0]; break } }
        behaviour = n
        if (n === "walk" || n === "run" || n === "creep") {
            if (Math.random() < 0.5) facingRight = !facingRight
            remaining = Math.round(rnd(150, 800))
        } else if (n === "trip") remaining = 30
        else if (n === "stand") remaining = Math.round(rnd(40, 150))
        else if (n === "sprawl") remaining = Math.round(rnd(200, 700))
        else if (n === "spinHead") remaining = 40
        else if (n === "dangle") {
            facingRight = px - plat.x1 > plat.x2 - px
            px = facingRight ? plat.x2 - size * 0.18 : plat.x1 + size * 0.18
            remaining = Math.round(rnd(250, 700))
        } else remaining = Math.round(rnd(100, 400))
        play(n)
    }
    function pause(ticks) { behaviour = "stand"; remaining = ticks; play("stand") }
    // run to the middle of the screen (to get your attention)
    function comeToCentre() {
        if (mode === "sleep") wake()
        if (mode !== "ground") return
        targetX = -1
        if (onPlat !== "") { startFall(px < stage.width / 2 ? 3 : -3); return }
        const goal = stage.width / 2
        if (Math.abs(goal - px) < 40) { pause(250); return }      // already here: stand up, alert
        facingRight = goal > px
        behaviour = "run"; play("run")
        remaining = Math.abs(goal - px)
    }

    // ---- night: walk to the bed spot and sleep ----
    function goToBed() {
        if (onPlat !== "") {                        // get off the window first: walk to its nearer edge
            const plat = stage.platformById(onPlat)
            if (plat) { facingRight = (plat.x2 - px) < (px - plat.x1); behaviour = "walk"; remaining = 99999; play("walk"); targetX = -1; return }
        }
        targetX = stage.bedX(name)
        if (Math.abs(px - targetX) < 6) { fallAsleep(); return }
        facingRight = targetX > px
        behaviour = "walk"; remaining = 99999; play("walk")
    }
    function fallAsleep() {
        mode = "sleep"; behaviour = "sleep"; targetX = -1
        // snuggle towards the middle of the group
        facingRight = px < stage.bedCenter
        frames = Anims.A.sprawl; img = 21
    }
    function wake() {
        if (mode !== "sleep") return
        mode = "ground"
        say(Lines.line(me.name, "wakeUp"), 3500)
        pause(Math.round(rnd(30, 90)))
    }

    // ---- falling / parachute ----
    property real fallStartY: 0
    property bool chuteOpen: false
    property int chuteAge: 0
    readonly property real sway: chuteOpen ? Math.sin(chuteAge * 0.07) * 9 : 0
    function startFall(push) {
        mode = "fall"; play("falling"); onPlat = ""
        vx = push * sc; vy = 0
        fallStartY = py; chuteOpen = false
    }

    function tick() {
        const half = size / 2, W = stage.width
        if (mode === "drag" || mode === "sleep") return
        if (mode === "fall") {
            if (!chuteOpen && vy > 3 && py - fallStartY > 90 * sc && stage.dropBelow(px, py) > 220 * sc) {
                chuteOpen = true; chuteAge = 0
                if (Math.random() < 0.3) say(Lines.line(me.name, "chute"), 2500)
            }
            if (chuteOpen) {
                chuteAge++; img = 22
                vy = vy * 0.86 + 4.0 * sc * 0.14
                vx = vx * 0.92 + Math.cos(chuteAge * 0.07) * 0.9 * sc * 0.3
            } else { vy += 0.9 * sc; vx *= 0.98 }
            const y0 = py
            px += vx; py += vy
            if (px < half) { px = half; vx = -vx * 0.4 }
            if (px > W - half) { px = W - half; vx = -vx * 0.4 }
            const plat = vy > 0 ? stage.landing(px, y0, py) : null
            if (plat || py >= stage.ground) {
                const hard = vy > 18
                chuteOpen = false
                if (plat) { py = plat.y; onPlat = plat.id } else { py = stage.ground; onPlat = "" }
                vx = 0; vy = 0; mode = "ground"
                if (hard) { behaviour = "bounce"; remaining = 8; play("bounce"); if (Math.random() < 0.6) say(Lines.line(me.name, "landed"), 2500) }
                else chooseBehaviour()
            }
            return
        }
        if (mode === "wall") {
            const d = stepFrame()
            py += d[1]; remaining -= Math.abs(d[1])
            if (remaining <= 0 || py < size + 40) { facingRight = px < W / 2; startFall(px < W / 2 ? 4 : -4) }
            return
        }
        // on the ground or a window
        let plat = null
        if (onPlat !== "") {
            plat = stage.platformById(onPlat)
            if (!plat) { startFall(0); return }
            py = plat.y
        }
        if (happy) { img = 22; return }
        const d = stepFrame()
        if (d[0] !== 0) {
            px += d[0]
            const moving = behaviour === "walk" || behaviour === "run" || behaviour === "creep"
            if (moving) remaining -= Math.abs(d[0])
            if (targetX >= 0 && Math.abs(px - targetX) < 4 * sc + 1) { px = targetX; fallAsleep(); return }
            if (plat && (px < plat.x1 || px > plat.x2)) {
                if (stage.bedtime || Math.random() < 0.7) { startFall(d[0] > 0 ? 2 : -2); return }
                px = Math.max(plat.x1, Math.min(plat.x2, px)); facingRight = !facingRight
            }
            if (px <= half || px >= W - half) {
                px = Math.max(half, Math.min(W - half, px))
                if (!plat && targetX < 0 && (behaviour === "walk" || behaviour === "run") && Math.random() < 0.35) {
                    mode = "wall"; behaviour = "climb"; play("climbWall")
                    facingRight = px > W / 2
                    remaining = Math.round(rnd(200, stage.height * 0.7))
                    return
                }
                facingRight = !facingRight
            }
        } else remaining--
        if (remaining <= 0) chooseBehaviour()
    }

    // ---- sprite ----
    Image {
        id: sprite
        width: me.size; height: me.size
        x: me.px - width / 2
        y: me.py - height
        source: "file://" + me.stage.setsDir + "/" + me.name + "/shime" + me.img + ".png"
        mirror: me.facingRight
        rotation: me.sway
        transformOrigin: Item.Top
        smooth: true; mipmap: true; cache: true

        MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: me.mode === "drag" ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property real grabDX
            property real grabDY
            property real lastX
            property real velX: 0
            property real velY: 0
            property real moved: 0
            property double lastT: 0
            onEntered: petTimer.restart()
            onExited: { petTimer.stop(); me.happy = false }
            onPressed: m => {
                petTimer.stop(); me.happy = false
                const g = mapToItem(me, m.x, m.y)
                grabDX = g.x - me.px; grabDY = g.y - me.py; lastX = g.x; moved = 0; velX = 0; velY = 0
                lastT = Date.now()
            }
            onPositionChanged: m => {
                if (!pressed) return
                const g = mapToItem(me, m.x, m.y)
                moved += Math.abs(g.x - lastX)
                if (me.mode !== "drag" && moved < 6) return
                if (me.mode !== "drag") {
                    if (me.mode === "sleep") me.say("Huh?! Where are you taking me?!", 2000)
                    me.mode = "drag"; me.onPlat = ""; me.chuteOpen = false; me.targetX = -1
                    if (Math.random() < 0.5) me.say(Lines.line(me.name, "picked"), 2000)
                }
                const nx = g.x - grabDX, ny = g.y - grabDY
                const now = Date.now(), dt = Math.max(1, now - lastT) / 40
                velX = 0.6 * velX + 0.4 * (nx - me.px) / dt
                velY = 0.6 * velY + 0.4 * (ny - me.py) / dt
                lastT = now; lastX = g.x
                me.px = nx; me.py = Math.min(me.stage.ground, ny)
                const v = velX
                me.img = v < -6 ? 9 : v < -3 ? 7 : v < -1 ? 5 : v > 6 ? 10 : v > 3 ? 8 : v > 1 ? 6 : 1
                me.facingRight = false
            }
            onReleased: {
                if (me.mode === "drag") {
                    me.startFall(0)
                    me.vx = Math.max(-40, Math.min(40, velX)); me.vy = Math.max(-30, Math.min(20, velY))
                } else if (me.mode === "sleep") me.say("Zzz... mm?", 1800)
                else if (!me.important) me.say(Lines.line(me.name, "clicked"), 2500)
            }
            onDoubleClicked: me.stage.openChat(me)
        }
    }

    // ---- petting: hover for a moment ----
    Timer {
        id: petTimer
        interval: 1400
        repeat: true
        onTriggered: {
            if (me.mode === "drag" || me.mode === "fall") return
            if (me.mode === "sleep") { me.heart(); return }       // purrs in her sleep
            if (!me.happy) { me.happy = true; if (!me.important) me.say(Lines.line(me.name, "petted"), 2500) }
            me.heart(); me.heart()
        }
    }
    Component {
        id: heartComp
        Text {
            id: h
            property real dx: 0
            text: "♥"
            color: Math.random() < 0.5 ? "#ff6fa5" : "#ff9ec4"
            font.pixelSize: 18 + Math.random() * 12
            opacity: 1
            ParallelAnimation {
                running: true
                NumberAnimation { target: h; property: "y"; to: h.y - 90; duration: 1400; easing.type: Easing.OutQuad }
                NumberAnimation { target: h; property: "x"; to: h.x + h.dx; duration: 1400 }
                NumberAnimation { target: h; property: "opacity"; to: 0; duration: 1400; easing.type: Easing.InQuad }
                onFinished: h.destroy()
            }
        }
    }
    function heart() {
        heartComp.createObject(me, { x: px - 10 + rnd(-size * 0.3, size * 0.3), y: py - size * 0.8, dx: rnd(-30, 30) })
    }

    // ---- sleeping: floating Zzz ----
    Component {
        id: zComp
        Text {
            id: z
            text: "z"
            color: me.stage.themeText
            font { family: "Rubik"; pixelSize: 16 + Math.random() * 10; weight: Font.Bold }
            ParallelAnimation {
                running: true
                NumberAnimation { target: z; property: "y"; to: z.y - 70; duration: 2200 }
                NumberAnimation { target: z; property: "x"; to: z.x + 25; duration: 2200 }
                NumberAnimation { target: z; property: "opacity"; from: 0.9; to: 0; duration: 2200 }
                onFinished: z.destroy()
            }
        }
    }
    Timer {
        interval: 900; repeat: true
        running: me.mode === "sleep"
        onTriggered: zComp.createObject(me, { x: me.px + (me.facingRight ? 10 : -30), y: me.py - me.size * 0.55 })
    }

    // ---- parachute ----
    Canvas {
        id: chute
        width: me.size * 1.7; height: me.size * 1.25
        x: me.px - width / 2
        y: sprite.y + me.size * 0.32 - height
        opacity: me.chuteOpen ? 1 : 0
        scale: me.chuteOpen ? 1 : 0.2
        transformOrigin: Item.Bottom
        rotation: me.sway
        visible: opacity > 0
        Behavior on opacity { NumberAnimation { duration: 260 } }
        Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack } }
        readonly property color c1: me.stage.chuteColour(me.name)
        readonly property color c2: "#f2f4f5"
        onC1Changed: requestPaint()
        onWidthChanged: requestPaint()
        onPaint: {
            const g = getContext("2d"), w = width, h = height
            g.reset()
            const rim = h * 0.42, cx = w / 2
            g.strokeStyle = Qt.alpha(c2, 0.75); g.lineWidth = Math.max(1, w / 160)
            const hands = [[cx - w * 0.07, h], [cx + w * 0.07, h]]
            for (const [rx, side] of [[w * 0.06, 0], [w * 0.33, 0], [w * 0.67, 1], [w * 0.94, 1]]) {
                g.beginPath(); g.moveTo(rx, rim); g.lineTo(hands[side][0], hands[side][1]); g.stroke()
            }
            g.save()
            g.beginPath()
            g.moveTo(w * 0.04, rim)
            g.bezierCurveTo(w * 0.04, -h * 0.1, w * 0.96, -h * 0.1, w * 0.96, rim)
            const n = 6
            for (let i = n; i > 0; i--) {
                const x0 = w * (0.04 + 0.92 * i / n), x1 = w * (0.04 + 0.92 * (i - 1) / n)
                g.quadraticCurveTo((x0 + x1) / 2, rim - h * 0.07, x1, rim)
            }
            g.closePath(); g.clip()
            for (let i = 0; i < n; i++) {
                g.fillStyle = i % 2 === 0 ? c1 : c2
                g.fillRect(w * (0.04 + 0.92 * i / n), 0, w * 0.92 / n + 1, rim + 2)
            }
            g.restore()
            g.strokeStyle = Qt.darker(c1, 1.6); g.lineWidth = Math.max(1.2, w / 120)
            g.beginPath(); g.moveTo(w * 0.04, rim)
            g.bezierCurveTo(w * 0.04, -h * 0.1, w * 0.96, -h * 0.1, w * 0.96, rim)
            g.stroke()
        }
    }

    // ---- speech bubble ----
    property string bubbleText: ""
    Timer { id: bubbleTimer; onTriggered: { me.bubbleText = ""; me.important = false; me.urgent = false } }
    property bool urgent: false                // a battery warning that stays until you plug in
    property bool important: false             // a warning that petting/clicks mustn't replace
    function say(text, ms) {
        urgent = (ms || 0) > 60000
        important = (ms || 0) >= 15000
        bubbleText = text
        bubbleTimer.interval = ms || Math.max(3500, Math.min(12000, text.length * 90))
        bubbleTimer.restart()
    }
    Rectangle {
        id: bubble
        visible: me.bubbleText !== ""
        width: Math.min(340, label.implicitWidth + 28)
        height: label.implicitHeight + 20
        radius: 16
        x: Math.max(8, Math.min(me.stage.width - width - 8, me.px - width / 2))
        y: (me.chuteOpen ? chute.y : sprite.y) - height - 10
        color: Qt.alpha(me.stage.themeSurface, 0.94)
        border { width: 1; color: Qt.alpha(me.stage.chuteColour(me.name), 0.7) }
        Text {
            id: label
            anchors.centerIn: parent
            width: Math.min(312, implicitWidth)
            text: me.bubbleText
            wrapMode: Text.Wrap
            color: me.stage.themeText
            font { family: "Rubik"; pixelSize: 15 }
        }
        Rectangle {
            width: 12; height: 12; rotation: 45
            color: parent.color
            x: Math.max(12, Math.min(parent.width - 24, me.px - parent.x - 6))
            y: parent.height - 7
            border { width: 1; color: parent.border.color }
            z: -1
        }
        MouseArea { anchors.fill: parent; onClicked: me.bubbleText = "" }
    }
}
