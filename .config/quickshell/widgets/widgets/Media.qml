import qs
import Quickshell
import Quickshell.Services.Mpris
import QtQuick

Card {
    id: media
    implicitWidth: 420
    implicitHeight: 150
    // the player that's playing, else the first one
    readonly property var players: Mpris.players.values
    readonly property var player: players.find(p => p.isPlaying) ?? players[0] ?? null

    Timer {   // MPRIS position doesn't update by itself
        interval: 1000; running: media.player && media.player.isPlaying; repeat: true
        onTriggered: media.player.positionChanged()
    }

    Text {
        visible: !media.player
        anchors.centerIn: parent
        text: "Nothing playing"
        color: Theme.subtext
        font { family: Theme.sans; pixelSize: 17 }
    }

    Row {
        visible: !!media.player
        anchors { fill: parent; margins: 16 }
        spacing: 16
        Rectangle {
            width: 118; height: 118; radius: 16
            color: Theme.surfaceHigh
            clip: true
            Image {
                anchors.fill: parent
                source: media.player ? media.player.trackArtUrl : ""
                fillMode: Image.PreserveAspectCrop
                asynchronous: true
                visible: status === Image.Ready
            }
            Text {
                anchors.centerIn: parent
                visible: !media.player || !media.player.trackArtUrl
                text: "music_note"; color: Theme.subtext
                font { family: Theme.icons; pixelSize: 44 }
            }
        }
        Column {
            width: parent.width - 134
            spacing: 4
            Text {
                width: parent.width; elide: Text.ElideRight
                text: media.player ? (media.player.trackTitle || "Unknown title") : ""
                color: Theme.text
                font { family: Theme.sans; pixelSize: 18; weight: Font.Medium }
            }
            Text {
                width: parent.width; elide: Text.ElideRight
                text: media.player ? (media.player.trackArtist || media.player.identity || "") : ""
                color: Theme.subtext
                font { family: Theme.sans; pixelSize: 14 }
            }
            Item { width: 1; height: 8 }
            Rectangle {
                width: parent.width; height: 5; radius: 3
                color: Qt.alpha(Theme.surfaceHigh, 0.9)
                Rectangle {
                    height: parent.height; radius: 3; color: Theme.primary
                    width: media.player && media.player.length > 0
                        ? parent.width * Math.min(1, media.player.position / media.player.length) : 0
                }
            }
            Item { width: 1; height: 4 }
            Row {
                spacing: 18
                component Btn: Text {
                    property var action
                    color: Theme.text
                    font { family: Theme.icons; pixelSize: 30 }
                    MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: parent.action() }
                }
                Btn { text: "skip_previous"; action: () => media.player.previous(); opacity: media.player && media.player.canGoPrevious ? 1 : 0.35 }
                Btn { text: media.player && media.player.isPlaying ? "pause" : "play_arrow"; color: Theme.primary
                      action: () => media.player.togglePlaying() }
                Btn { text: "skip_next"; action: () => media.player.next(); opacity: media.player && media.player.canGoNext ? 1 : 0.35 }
            }
        }
    }
}
