pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property bool checked: false

    signal toggled(bool checked)

    color: root.checked ? Theme.foreground : Theme.inactive
    implicitHeight: 24
    implicitWidth: 44
    opacity: root.enabled ? 1 : 0.45
    radius: height / 2

    Behavior on color {
        ColorAnimation {
            duration: Theme.animationDuration
        }
    }

    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        color: root.checked ? Theme.background : Theme.muted
        height: parent.height - 6
        radius: height / 2
        width: height
        x: root.checked ? parent.width - width - 3 : 3

        Behavior on x {
            NumberAnimation {
                duration: Theme.animationDuration
                easing.type: Easing.OutCubic
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        enabled: root.enabled

        onClicked: root.toggled(!root.checked)
    }
}
