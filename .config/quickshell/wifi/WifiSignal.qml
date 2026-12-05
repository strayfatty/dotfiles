pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Text {
    property int iconSize: 28
    property var signalStrength: null

    color: signalStrength !== null && signalStrength !== undefined ? Theme.foreground : Theme.muted
    font.family: Theme.fontFamily
    font.pixelSize: iconSize
    text: {
        if (signalStrength === null || signalStrength === undefined)
            return "󰖪";
        if (signalStrength < 0.25)
            return "󰤟";
        if (signalStrength < 0.5)
            return "󰤢";
        if (signalStrength < 0.75)
            return "󰤥";
        return "󰤨";
    }
}
