import qs
import Quickshell
import QtQuick

Card {
    id: cal
    implicitWidth: 310
    implicitHeight: 316
    SystemClock { id: clock; precision: SystemClock.Hours }
    readonly property date today: clock.date
    readonly property int year: today.getFullYear()
    readonly property int month: today.getMonth()
    // Monday-first offset of the 1st, and days in the month
    readonly property int offset: (new Date(year, month, 1).getDay() + 6) % 7
    readonly property int days: new Date(year, month + 1, 0).getDate()

    Column {
        anchors { fill: parent; margins: 18 }
        spacing: 10
        Text {
            text: Qt.formatDate(cal.today, "MMMM yyyy")
            color: Theme.text
            font { family: Theme.sans; pixelSize: 20; weight: Font.Medium }
        }
        Grid {
            columns: 7
            columnSpacing: 4
            rowSpacing: 4
            Repeater {
                model: ["M", "T", "W", "T", "F", "S", "S"]
                Text {
                    required property string modelData
                    width: 36; height: 22
                    horizontalAlignment: Text.AlignHCenter
                    text: modelData
                    color: Theme.subtext
                    font { family: Theme.sans; pixelSize: 13 }
                }
            }
            Repeater {
                model: 42
                Rectangle {
                    required property int index
                    readonly property int day: index - cal.offset + 1
                    readonly property bool valid: day >= 1 && day <= cal.days
                    readonly property bool isToday: valid && day === cal.today.getDate()
                    width: 36; height: 32; radius: 16
                    color: isToday ? Theme.primary : "transparent"
                    visible: index < Math.ceil((cal.offset + cal.days) / 7) * 7
                    Text {
                        anchors.centerIn: parent
                        text: parent.valid ? parent.day : ""
                        color: parent.isToday ? Theme.onPrimary : Theme.text
                        font { family: Theme.sans; pixelSize: 15; weight: parent.isToday ? Font.Bold : Font.Normal }
                    }
                }
            }
        }
    }
}
