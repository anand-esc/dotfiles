import qs
import Quickshell
import QtQuick

Card {
    implicitWidth: 380
    implicitHeight: 176
    SystemClock { id: clock; precision: SystemClock.Seconds }

    Column {
        anchors.centerIn: parent
        spacing: 2
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(clock.date, "HH:mm")
            color: Theme.text
            font { family: Theme.sans; pixelSize: 88; weight: Font.Light }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatDate(clock.date, "dddd, d MMMM")
            color: Theme.primary
            font { family: Theme.sans; pixelSize: 20 }
        }
    }
}
