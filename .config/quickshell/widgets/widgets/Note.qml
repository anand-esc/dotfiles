import qs
import Quickshell
import Quickshell.Io
import QtQuick
import QtQuick.Controls

Card {
    id: note
    implicitWidth: 310
    implicitHeight: 230
    property bool loaded: false

    FileView {
        id: file
        path: WidgetState.dir + "/note.txt"
        printErrors: false
        onLoaded: { area.text = text(); note.loaded = true }
        onLoadFailed: note.loaded = true
    }
    Timer { id: saveTimer; interval: 700; onTriggered: file.setText(area.text) }

    Text {
        id: title
        anchors { left: parent.left; top: parent.top; margins: 18 }
        text: "sticky_note_2"; color: Theme.primary
        font { family: Theme.icons; pixelSize: 22 }
    }
    ScrollView {
        anchors { fill: parent; topMargin: 48; leftMargin: 14; rightMargin: 14; bottomMargin: 14 }
        TextArea {
            id: area
            wrapMode: TextArea.Wrap
            placeholderText: "Write something…"
            placeholderTextColor: Theme.subtext
            color: Theme.text
            selectionColor: Theme.primary
            selectedTextColor: Theme.onPrimary
            font { family: Theme.sans; pixelSize: 16 }
            background: null
            onTextChanged: if (note.loaded) saveTimer.restart()
        }
    }
}
