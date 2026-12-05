pragma ComponentBehavior: Bound

import QtQuick
import qs.config

Rectangle {
    id: root

    property color backgroundColor: Theme.inactive
    property int fontPixelSize: 12
    property int fontWeight: Font.DemiBold
    property int horizontalPadding: 10
    property color hoverBackgroundColor: Theme.hovered
    property color hoverTextColor: Theme.background
    readonly property alias hovered: mouseArea.containsMouse
    property string text: ""
    property color textColor: Theme.foreground
    property int verticalPadding: 6

    signal clicked

    color: root.enabled && mouseArea.containsMouse ? root.hoverBackgroundColor : root.backgroundColor
    implicitHeight: label.implicitHeight + root.verticalPadding * 2
    implicitWidth: label.implicitWidth + root.horizontalPadding * 2
    opacity: root.enabled ? 1 : 0.45
    radius: 8

    Behavior on color {
        ColorAnimation {
            duration: Theme.animationDuration
        }
    }

    Text {
        id: label

        anchors.centerIn: parent
        color: root.enabled && mouseArea.containsMouse ? root.hoverTextColor : root.textColor
        font.family: Theme.fontFamily
        font.pixelSize: root.fontPixelSize
        font.weight: root.fontWeight
        text: root.text
    }

    MouseArea {
        id: mouseArea

        anchors.fill: parent
        cursorShape: root.enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
        enabled: root.enabled
        hoverEnabled: root.enabled

        onClicked: root.clicked()
    }
}
