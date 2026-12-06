pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import qs.components
import qs.config

Item {
    id: root

    required property string actionId
    property bool confirming: false
    property bool danger: false
    required property string icon
    required property string label
    property bool requiresConfirmation: false
    required property string shortcutKey

    signal cancelRequested
    signal confirmRequested
    signal triggered

    implicitHeight: 38

    HoverHandler {
        id: rowHover
    }

    Rectangle {
        anchors.fill: parent
        border.color: {
            if (root.confirming)
                return Theme.danger;
            if (rowHover.hovered)
                return root.danger ? Theme.danger : Theme.inactive;
            return "transparent";
        }
        border.width: 1
        color: {
            if (root.confirming)
                return Qt.rgba(Theme.danger.r, Theme.danger.g, Theme.danger.b, 0.12);
            if (rowHover.hovered)
                return Qt.rgba(Theme.inactive.r, Theme.inactive.g, Theme.inactive.b, 0.45);
            return "transparent";
        }
        radius: 10

        Behavior on border.color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }
        Behavior on color {
            ColorAnimation {
                duration: Theme.animationDuration
            }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.PointingHandCursor
        enabled: !root.confirming

        onClicked: {
            if (root.requiresConfirmation)
                root.confirmRequested();
            else
                root.triggered();
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 10
        spacing: 10
        visible: !root.confirming

        Text {
            Layout.preferredWidth: 18
            color: root.danger ? Theme.danger : Theme.foreground
            font.family: Theme.fontFamily
            font.pixelSize: 16
            horizontalAlignment: Text.AlignHCenter
            text: root.icon
        }

        Text {
            Layout.fillWidth: true
            color: root.danger ? Theme.danger : Theme.foreground
            elide: Text.ElideRight
            font.family: Theme.fontFamily
            font.pixelSize: 13
            font.weight: Font.DemiBold
            text: root.label
        }

        Rectangle {
            color: Theme.inactive
            implicitHeight: 20
            implicitWidth: 20
            radius: 5

            Text {
                anchors.centerIn: parent
                color: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: 10
                font.weight: Font.DemiBold
                text: root.shortcutKey
            }
        }
    }

    RowLayout {
        anchors.fill: parent
        anchors.leftMargin: 10
        anchors.rightMargin: 8
        spacing: 6
        visible: root.confirming

        Text {
            Layout.preferredWidth: 16
            color: Theme.danger
            font.family: Theme.fontFamily
            font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter
            text: root.icon
        }

        Text {
            Layout.fillWidth: true
            color: Theme.danger
            elide: Text.ElideRight
            font.family: Theme.fontFamily
            font.pixelSize: 12
            font.weight: Font.DemiBold
            text: `${root.label}?`
        }

        Button {
            fontPixelSize: 11
            horizontalPadding: 8
            radius: 6
            text: "No"
            verticalPadding: 4

            onClicked: root.cancelRequested()
        }

        Button {
            backgroundColor: Theme.danger
            fontPixelSize: 11
            horizontalPadding: 8
            hoverBackgroundColor: Theme.hovered
            hoverTextColor: Theme.background
            radius: 6
            text: "Yes"
            textColor: Theme.background
            verticalPadding: 4

            onClicked: root.triggered()
        }
    }
}
