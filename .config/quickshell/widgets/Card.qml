import QtQuick

// Translucent rounded card all widgets sit on.
Rectangle {
    radius: 24
    color: Qt.alpha(Theme.surface, Theme.cardOpacity)
    border.width: 1
    border.color: Qt.alpha(Theme.outline, 0.6)
}
