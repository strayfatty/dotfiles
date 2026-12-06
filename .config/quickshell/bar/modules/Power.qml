pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.config

HoverItem {
    id: root

    property bool active: false

    implicitWidth: icon.implicitWidth + 24

    Pill {
        anchors.fill: parent
        color: root.active || root.hovered ? Theme.inactive : Theme.background

        Behavior on color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }
    }

    Text {
        id: icon

        anchors.centerIn: parent
        color: Theme.foreground
        font.family: Theme.fontFamily
        font.pixelSize: 18
        text: "󰐥"
    }
}
