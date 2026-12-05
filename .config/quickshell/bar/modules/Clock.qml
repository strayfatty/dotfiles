pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.services

HoverItem {
    id: root

    implicitWidth: label.implicitWidth + 30

    Pill {
        anchors.fill: parent
    }

    HoverText {
        id: label

        anchors.centerIn: parent
        text: `${Qt.formatDateTime(ClockService.date, "HH:mm")}`
    }
}
