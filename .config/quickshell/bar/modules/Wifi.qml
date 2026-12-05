pragma ComponentBehavior: Bound

import QtQuick
import qs.components
import qs.config
import qs.services
import qs.wifi

HoverItem {
    id: root

    implicitWidth: signal.implicitWidth + 24

    Pill {
        anchors.fill: parent
        color: root.hovered ? Theme.inactive : Theme.background

        Behavior on color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }
    }

    WifiSignal {
        id: signal

        anchors.centerIn: parent
        signalStrength: WifiService.activeNetwork?.signalStrength ?? null
    }
}
